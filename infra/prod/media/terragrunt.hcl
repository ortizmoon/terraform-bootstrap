include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "common" {
  path   = "${get_repo_root()}/infra/prod/secrets.hcl"
  expose = true
}

terraform {
  source = "${get_repo_root()}/infra/modules/vm"
}

inputs = merge(
  include.root.inputs,
  include.common.inputs,
  {
    # VM template and datastore
    pm_template_id  = 1001
    pm_datastore_id = "SSD_STOR"

    # VM identity
    name      = "media"
    node_name = "pve"

    # Networking
    ip = "192.168.10.11"

  cpu        = 20
  memory     = 20000
  disk_size  = 133
  disk_format = "qcow2"
  disk_ssd   = true

  extra_disks = {
     data1 = {
       datastore_id = "HDD_STOR"
       size         = 1600
       file_format  = "raw"
     }
  #   data2 = {
  #     datastore_id = "SSD_STOR"
  #     size         = 50
  #   }
   }
})
