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
    pm_template_id  = 1001
    pm_datastore_id = "HDD_STOR"
    node_name       = "pve"

    name = "proxy"
    ip   = "192.168.10.253"

    cpu       = 4
    memory    = 4000
    disk_size = 50
  }
)
