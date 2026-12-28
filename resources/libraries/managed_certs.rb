module Nginx
  # Server certificates signed by the CA of the manager, in the data bag certs.
  # The cookbook webui uses this module too.
  module ManagedCerts
    require 'base64'
    require 'fileutils'
    require 'json'
    require 'tempfile'

    CA_ITEM = 'redborder_ca'.freeze
    # Only the certificate of the CA. The sensors read it from here (cookbook rb-common)
    PUBLIC_BAG = 'rBglobal'.freeze
    PUBLIC_CA_ITEM = 'manager_ca'.freeze
    CERTS_PATH = '/var/chef/data/data_bag/certs'.freeze
    KNIFE_CONFIG = '/root/.chef/knife.rb'.freeze
    # Only the managers have this file, so the sensors cannot read the key of the CA
    SECRET_FILE = '/etc/chef/encrypted_data_bag_secret'.freeze

    # Returns the data bag item of the service, with a certificate signed by the
    # CA. It raises if the chef server fails: the caller must keep its files then.
    def managed_cert(app, cdomain)
      names = Pki.server_names(app, cdomain)
      stored = certs_item(app)
      current = stored || local_cert(app)
      ca = manager_ca(cdomain)

      if current && !(ca && Pki.reissue?(Base64.urlsafe_decode64(current["#{app}_crt"]), names, ca[:crt]))
        upload_cert(app) unless stored
        return current
      end

      issued = issue_cert(app, names, ca)
      write_local_cert(app, issued)
      # Without the upload the other managers would not have this certificate
      return current if !upload_cert(app) && current

      Chef::Log.info("Certificate of #{app} issued")
      issued
    end

    # { key:, crt: } or nil when it is not possible to have a CA yet, as in the
    # chef-solo runs of the installation
    def manager_ca(cdomain)
      return @manager_ca if @manager_ca
      return if chef_solo_run? || !File.exist?(SECRET_FILE) || !File.exist?(KNIFE_CONFIG)

      item = ca_item
      unless item
        create_ca_item(cdomain)
        # Another manager can have created it at the same time: the one in the server is the good one
        item = ca_item
      end
      return unless item

      @manager_ca = {
        key: OpenSSL::PKey::RSA.new(item['key']),
        crt: OpenSSL::X509::Certificate.new(item['crt']),
      }
    end

    def publish_ca(crt)
      return if (load_item(PUBLIC_BAG, PUBLIC_CA_ITEM) || {})['crt'] == crt.to_pem

      Tempfile.create([PUBLIC_CA_ITEM, '.json']) do |file|
        file.write({ 'id' => PUBLIC_CA_ITEM, 'crt' => crt.to_pem }.to_json)
        file.flush
        published = system('knife', 'data', 'bag', 'from', 'file', PUBLIC_BAG, file.path, '-c', KNIFE_CONFIG)
        Chef::Log.error('The CA of the manager could not be published for the sensors') unless published
      end
    rescue => e
      Chef::Log.error("The CA of the manager could not be published for the sensors: #{e.message}")
    end

    private

    def issue_cert(app, names, ca)
      cert = Pki.generate_cert(names, ca)
      # nginx has to send the CA too: some clients use this file as their CA file
      chain = [cert[:crt], ca && ca[:crt]].compact.map(&:to_pem).join
      {
        'id' => app,
        "#{app}_crt" => Base64.urlsafe_encode64(chain),
        "#{app}_key" => Base64.urlsafe_encode64(cert[:key].to_pem),
      }
    end

    def certs_item(id)
      load_item('certs', id)
    end

    # nil only if the item does not exist
    def load_item(bag, id)
      return if Chef::Config[:solo_legacy_mode]

      item = Chef::DataBagItem.load(bag, id) # rubocop:disable Chef/Modernize/DatabagHelpers
      item = item.raw_data if item.respond_to?(:raw_data)
      return item unless item.any? { |_, value| value.is_a?(Hash) && value.key?('encrypted_data') }

      Chef::EncryptedDataBagItem.new(item, data_bag_secret).to_hash
    rescue Net::HTTPClientException => e
      raise unless e.response&.code == '404'
    end

    def ca_item
      certs_item(CA_ITEM)
    end

    def data_bag_secret
      Chef::EncryptedDataBagItem.load_secret(SECRET_FILE)
    end

    # POST fails if the item exists, so a CA is never overwritten
    def create_ca_item(cdomain)
      ca = Pki.generate_ca(cdomain)
      item = { 'id' => CA_ITEM, 'crt' => ca[:crt].to_pem, 'key' => ca[:key].to_pem }
      encrypted = Chef::EncryptedDataBagItem.encrypt_data_bag_item(item, data_bag_secret)
      Tempfile.create(CA_ITEM) do |file|
        file.write(encrypted.to_json)
        file.flush
        created = system('knife', 'raw', '-c', KNIFE_CONFIG, '-m', 'POST', '-i', file.path, '/data/certs', out: File::NULL)
        Chef::Log.warn('The CA of the manager was not created, or another manager created it first') unless created
      end
    end

    def local_cert_path(app)
      "#{CERTS_PATH}/#{app}.json"
    end

    def local_cert(app)
      JSON.parse(File.read(local_cert_path(app))) if File.exist?(local_cert_path(app))
    end

    def write_local_cert(app, item)
      FileUtils.mkdir_p(CERTS_PATH)
      File.write(local_cert_path(app), item.to_json, perm: 0o600)
      File.chmod(0o600, local_cert_path(app))
    end

    def upload_cert(app)
      unless File.exist?(KNIFE_CONFIG)
        Chef::Log.warn('knife command not available, certs databag wont be uploaded')
        return false
      end
      return true if system('knife', 'data', 'bag', 'from', 'file', 'certs', local_cert_path(app), '-c', KNIFE_CONFIG)

      Chef::Log.error("The certificate of #{app} could not be uploaded to the data bag certs")
      false
    end

    def chef_solo_run?
      Chef::Config[:solo_legacy_mode] || Chef::Config[:local_mode] ? true : false
    end
  end
end
