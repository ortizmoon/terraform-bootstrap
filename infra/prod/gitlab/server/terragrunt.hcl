include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "common" {
  path   = "${get_repo_root()}/infra/prod/secrets.hcl"
  expose = true
}

locals {
  gitlab = read_terragrunt_config(find_in_parent_folders("defaults.hcl"))
}

terraform {
  source = "${get_repo_root()}/infra/modules/vm"
}

inputs = merge(
  include.root.inputs,
  include.common.inputs,
  local.gitlab.locals.gitlab_defaults,
  {
    name      = "gitlab"
    ip        = "192.168.10.6"
    cpu       = 4
    memory    = 8000
    disk_size = 50

    extra_disks = {
      data1 = {
        datastore_id = "HDD_STOR"
        size         = 100
        file_format  = "raw"
      }
    }
  }
)
