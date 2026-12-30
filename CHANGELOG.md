cookbook-nginx CHANGELOG
===============

## 4.2.0

  - Miguel Negrón
    - [40805bc] Merge pull request #63 from redBorder/improvement/#27279_harden_TLS_configuration_of_the_http2k_nginxvhost
  - Juan Soto
    - [3c090ad] Define a single TLS 1.2/1.3 policy in nginx.conf with only ECDHE AES-GCM and CHACHA20 ciphers
    - [60c527e] Restart nginx once at the end of the chef-client run instead of once per vhost action

## 4.1.6

  - Miguel Negrón
    - [03890bf] Merge pull request #72 from redBorder/improvement/#28026_cookbook_sbom_deps
  - manegron
    - [e21eceb] Add the cookbook dependencies and the installed packages to the SBOM

## 4.1.5

  - Miguel Negrón
    - [10d9a29] Merge pull request #71 from redBorder/improvement/#28023_actions_node24
  - manegron
    - [8b9b7bd] Update the pinned actions to their Node 24 versions

## 4.1.4

  - Miguel Negrón
    - [8a1b855] Merge pull request #66 from redBorder/improvement/#27985_pin_ci_tools
  - manegron
    - [283df5c] Pin the CI tools and restrict the workflow token

## 4.1.3

  - Miguel Negrón
    - [78677b9] Merge pull request #65 from redBorder/bugfix/#27912_reputation_empty_sensor_uuid
  - manegron
    - [78677b9] Never write an empty or cleaned sensor uuid in the rb-reputation map

## 4.1.2

  - Miguel Negrón
    - [47e3e93] Merge pull request #64 from redBorder/bugfix/#27893_reputation_known_gateways
  - manegron
    - [47e3e93] rb-reputation: answer only the registered mail gateways

## 4.1.1

  - Miguel Negrón
    - [78ecf90] Merge pull request #62 from redBorder/feature/sbom
  - manegron
    - [78ecf90] Generate the SBOM and the vulnerability report of each release

## 4.1.0

  - Miguel Negrón
    - [d6b2476] Merge pull request #61 from redBorder/feature/rb_reputation_server
  - manegron
    - [d6b2476] Merge pull request #61 from redBorder/feature/rb_reputation_server
    - [13299a4] Proxy rb-reputation for the mail gateways

## 4.0.2

  - Miguel Negrón
    - [0cc1622] Merge pull request #60 from redBorder/improvement/restart_on_failure
  - manegron
    - [0cc1622] Merge pull request #60 from redBorder/improvement/restart_on_failure
    - [7a9b3cb] Restart nginx when it dies

## 4.0.1

  - Miguel Negrón
    - [63d73ea] Merge pull request #59 from redBorder/bugfix/optional_data_bag_item_decrypt
    - [a92aa24] Merge pull request #58 from redBorder/improvement/optional_data_bag_items
  - manegron
    - [63d73ea] Merge pull request #59 from redBorder/bugfix/optional_data_bag_item_decrypt
    - [69ac942] Decrypt optional data bag items inside optional_data_bag_item
    - [a92aa24] Merge pull request #58 from redBorder/improvement/optional_data_bag_items
    - [997f788] Load optional data bag items without misleading errors

## 4.0.0

  - Miguel Negrón
    - [a6bf990] Merge pull request #57 from redBorder/improvement/#27292_remove_consul
  - manegron
    - [a6bf990] Merge pull request #57 from redBorder/improvement/#27292_remove_consul
    - [6f1039a] Merge branch 'development' into improvement/#27292_remove_consul
    - [d6bb5be] Remove consul dependencies

## 3.0.0

  - manegron
    - [20fb9c4] Move tmp directory to /var/cache/nginx instead of /tmp

## 2.0.0

  - Miguel Negrón
    - [ef4e686] Merge pull request #55 from redBorder/improvement/#27293_minio_to_seaweed
  - manegron
    - [ef4e686] Merge pull request #55 from redBorder/improvement/#27293_minio_to_seaweed
    - [88ccf84] Remove X-Forwarded-Proto https
    - [ea7c66b] Swap minio by seaweed

## 1.7.2

  - Vimesa
    - [39cbbd5] Feature/#26699 config grr ssl (#53)

## 1.7.1

  - manegron
    - [da76ca6] Upload cookbook only if opscode-erchef is active

## 1.7.0

  - Miguel Negrón
    - [ae35e11] Merge pull request #51 from redBorder/improvement/#26722_improve_webui_performance
  - manegron
    - [ae35e11] Merge pull request #51 from redBorder/improvement/#26722_improve_webui_performance
    - [e051d11] Optimize cache javascript of webui

## 1.6.0

  - Nils
    - [63f0733] fix bug if redborder-hub was down on 1 node

## 1.5.0

  - vimesa
    - [84d994e] Add a hub to the Nginx configuration

## 1.4.1

  - manegron
    - [8b44897] Handle knife access using acls instead of webui

## 1.4.0

  - Rafael Gomez
    - [94f815c] Use SHA512 to generate certs

## 1.3.8

  - manegron
    - [19a3126] Undo 97cd0c1a4514638b2ec99b6a54d5f701e8c72c02

## 1.3.7

  - nilsver
    - [1d8013c] restrict access to passwords databag

## 1.3.6

  - manegron
    - [2d32cca] Adapt helper.rb to create certificates

## 1.3.5

  - Pablo Pérez
    - [6febb87] add malware endpoint

## 1.3.4

  - jnavarrorb
    - [1458019] Remove executable permissions on non-executable files

## 1.3.3

  - nilsver
    - [06b08f6] remove flush cache

## 1.3.2

  - nilsver
    - [a84ef3a] get cdomain for first chef solo run
    - [e463207] fix bug upon installation with add_s3
    - [6458bb8] add erchef and s3 cdomain
    - [1cba240] add erchef.service.cdomain

## 1.3.1

  - Rafael Gomez
    - [6dc572d] Fix server_name configuration in http2k.conf.erb to correctly reference the domain

## 1.2.3

  - Pablo Torres
    - [a05ef5b] Bugfix #18588: Only redirect to webui if it is a proxy or a ips
    - [000ccab] Bugfix #18588: Only redirect to webui if the command executed is Knife
    - [4b140b3] Bugfix #18588: Change nginx to redirect to webui

## 1.2.2

  - Miguel Negrón
    - [0fcac9d] Merge pull request #19 from redBorder/feature/18969_ip_identifier
  - Miguel Alvarez
    - [dda2601] Allow all requests on outliers api

## 1.2.1

  - nilsver
    - [42b410b] add user in relevant action blocks

## 1.2.0

  - Miguel Negrón
    - [4435c11] Merge pull request #15 from redBorder/bugfix/#19144_missing_nginx_confd_files
  - David Vanhoucke
    - [524bf9d] remove files if service disabled
  - Miguel Negron
    - [fcbbde2] erchef_hosts
    - [26ab787] Add balancing

## 1.0.2

  - Miguel Negrón
    - [76275bf] Add pre and postun to clean the cookbook

## 1.0.1

  - Miguel Alvarez
    - [dfbf9d0] generate random 128 bit serial

## 1.0.0

  - malvads
    - [e5b2a9b] Fix lint
    - [dd1b692] Update config.rb
    - [ded1a47] Update s3.conf.erb
    - [08dbca5] Add back s3
    - [6880cbd] Remove add s3 from configure solo
    - [95d5155] Configure Minio Load Balancer
    - [dd1b692] Update config.rb
    - [ded1a47] Update s3.conf.erb

## 0.0.8
  - Miguel Negrón
    - [717936a] lint avoid use constants for OpenSSL
    - [7d575d6] lint file.write instead of file.open
    - [fc2b48b] lint resources 2
    - [1862ff6] lint solo
    - [4311a8a] lint providers 2
    - [7720b9b] lint helper
    - [b4fdc17] lint providers
    - [b0618e1] lint resources
    - [2b065d7] lint recipes
    - [b12293f] lint attributes
    - [42a9d18] Update metadata.rb

This file is used to list changes made in each version of the nginx cookbook.

0.0.7
-----
- [malvarez]
  - Configure rb-aioutliers service 


0.0.1
-----
- [cjmateos]
  - fc33df3 Fix in ADD action fo config resource

- [jjprieto]
  - 781cd56 check if webui service is regitered in consul
  - 5d35fa0 fix template missing from other cookbook
  - 9e9e552 improve remove action in providers
  - 85b63b5 add certificate from databag and improve spec
  - 03dbd77 skel creation
  - 9e8d179 Initial commit
