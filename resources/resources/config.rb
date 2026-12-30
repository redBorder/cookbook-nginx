# Cookbook:: nginx
# Resource:: config

actions :add, :add_http2k, :add_s3, :add_erchef, :add_aioutliers, :add_hub, :add_grr, :add_rb_reputation, :configure_certs, :remove_http2k, :remove_aioutliers, :remove_hub, :remove_grr, :remove_rb_reputation, :remove
default_action :add

attribute :user, kind_of: String, default: 'nginx'
attribute :http2k_port, kind_of: Integer, default: 9000
attribute :http2k_hosts, kind_of: Array
attribute :s3_port, kind_of: Integer, default: 7980
attribute :s3_hosts, kind_of: Array, default: ['localhost:8333']
attribute :erchef_hosts, kind_of: Array
attribute :erchef_port, kind_of: Integer, default: 4443
attribute :aioutliers_hosts, kind_of: Array
attribute :aioutliers_port, kind_of: Integer, default: 39091
attribute :reputation_hosts, kind_of: Array, default: []
attribute :reputation_port, kind_of: Integer, default: 7777
# sensor_uuid of the mail gateways allowed to use rb-reputation
attribute :reputation_sensors, kind_of: Array, default: []
attribute :cdomain, kind_of: String, default: 'redborder.cluster'
attribute :service_name, kind_of: String
attribute :hub_port, kind_of: Integer, default: 8010
attribute :hub_hosts, kind_of: Array
attribute :hub_local_active, kind_of: [TrueClass, FalseClass], default: true
attribute :weight_local, kind_of: Integer, default: 6
attribute :max_fails_local, kind_of: Integer, default: 3
attribute :fail_timeout_local, kind_of: Integer, default: 5
attribute :weight, kind_of: Integer, default: 4
attribute :max_fails, kind_of: Integer, default: 3
attribute :fail_timeout, kind_of: Integer, default: 120
attribute :grr_port, kind_of: Integer, default: 8002
attribute :grr_adminui_hosts, kind_of: Array
attribute :grr_local_active, kind_of: [TrueClass, FalseClass], default: true
