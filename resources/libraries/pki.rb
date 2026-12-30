module Nginx
  # Certificates of the manager: one CA and the server certificates it signs.
  # Only OpenSSL here, nothing of Chef.
  module Pki
    require 'openssl'
    require 'securerandom'

    DAY = 24 * 3600
    CA_DAYS = 20 * 365
    CERT_DAYS = 825 # the longest validity that all the clients accept
    RENEW_DAYS = 30
    CA_NAME = 'redborder CA'.freeze

    module_function

    def generate_ca(cdomain)
      key = OpenSSL::PKey::RSA.new(4096)
      # The random part tells apart the CAs of two clusters with the same domain
      name = OpenSSL::X509::Name.new([['CN', "#{CA_NAME} #{SecureRandom.hex(4)}"], ['O', cdomain]])
      crt = build(name, name, key, CA_DAYS)
      extensions = OpenSSL::X509::ExtensionFactory.new(crt, crt)
      crt.add_extension(extensions.create_extension('basicConstraints', 'CA:TRUE,pathlen:0', true))
      crt.add_extension(extensions.create_extension('keyUsage', 'keyCertSign,cRLSign', true))
      crt.add_extension(extensions.create_extension('subjectKeyIdentifier', 'hash', false))
      crt.sign(key, OpenSSL::Digest.new('SHA256'))
      { key: key, crt: crt }
    end

    # Signed by the CA, or self-signed when there is no CA yet
    def generate_cert(names, ca = nil)
      key = OpenSSL::PKey::RSA.new(4096)
      name = OpenSSL::X509::Name.new([['CN', names.first]])
      crt = build(name, ca ? ca[:crt].subject : name, key, CERT_DAYS)
      extensions = OpenSSL::X509::ExtensionFactory.new(ca ? ca[:crt] : crt, crt)
      crt.add_extension(extensions.create_extension('subjectAltName', names.map { |n| "DNS:#{n}" }.join(','), false))
      if ca
        crt.add_extension(extensions.create_extension('basicConstraints', 'CA:FALSE', true))
        crt.add_extension(extensions.create_extension('keyUsage', 'digitalSignature,keyEncipherment', true))
        crt.add_extension(extensions.create_extension('extendedKeyUsage', 'serverAuth', false))
        crt.add_extension(extensions.create_extension('authorityKeyIdentifier', 'keyid', false))
      end
      crt.sign(ca ? ca[:key] : key, OpenSSL::Digest.new('SHA256'))
      { key: key, crt: crt }
    end

    # The first one is the common name
    def server_names(app, cdomain)
      names = ["#{app}.#{cdomain}", "#{app}.service.#{cdomain}", "#{app}.service"]
      case app
      when 's3'
        %w(redborder rbookshelf malware).each { |bucket| names << "#{bucket}.s3.#{cdomain}" }
        names.push("malware.s3.service.#{cdomain}", 'malware.s3.service')
      when 'webui'
        names.push(cdomain, "data.#{cdomain}")
      end
      names
    end

    # Only the certificates that redborder created are replaced: the self-signed
    # ones of older versions, the ones of a previous CA, and the ones of the CA
    # that expire soon or do not have all the names. Any other certificate was installed by the user.
    def reissue?(pem, names, ca_crt)
      crt = OpenSSL::X509::Certificate.new(pem)
      return expires_soon?(crt) || !(names - dns_names(crt)).empty? if signed_by?(crt, ca_crt)

      generated_name?(crt, names.first) && (signed_by?(crt, crt) || issued_by_redborder?(crt))
    end

    def build(subject, issuer, key, days)
      crt = OpenSSL::X509::Certificate.new
      crt.version = 2
      crt.serial = SecureRandom.random_number(2**127) + 1
      # The clock of a sensor can be a bit behind
      crt.not_before = Time.now - DAY
      crt.not_after = Time.now + days * DAY
      crt.public_key = key.public_key
      crt.subject = subject
      crt.issuer = issuer
      crt
    end

    def signed_by?(crt, issuer)
      crt.issuer == issuer.subject && crt.verify(issuer.public_key)
    rescue OpenSSL::X509::CertificateError, OpenSSL::PKey::PKeyError
      false
    end

    def expires_soon?(crt)
      crt.not_after < Time.now + RENEW_DAYS * DAY
    end

    def dns_names(crt)
      san = crt.extensions.find { |e| e.oid == 'subjectAltName' }
      san ? san.value.scan(/DNS:([^,\s]+)/).flatten : []
    end

    def issued_by_redborder?(crt)
      crt.issuer.to_a.any? { |entry| entry[0] == 'CN' && entry[1].start_with?("#{CA_NAME} ") }
    end

    # The cookbook webui wrote the CN as "webui.<cdomain>/DC=redborder"
    def generated_name?(crt, name)
      cn = crt.subject.to_a.find { |entry| entry[0] == 'CN' }
      !cn.nil? && [name, "#{name}/DC=redborder"].include?(cn[1])
    end
  end
end
