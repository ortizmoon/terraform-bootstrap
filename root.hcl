locals {
  default_net = {
    cidr        = 24
    gateway     = "192.168.10.1"
    dns_servers = ["192.168.10.1"]
    domain      = "ebatra.com"
  }

  default_nics = {
    main = {
      bridge  = "vmbr0"
      model   = "virtio"
      ## vlan_id = 10
    }
  }

  secrets = read_terragrunt_config("${get_repo_root()}/infra/prod/secrets.hcl").locals
}

inputs = {
  net  = local.default_net
  nics = local.default_nics
}

remote_state {
  backend = "s3"

  config = {
    bucket   = local.secrets.r2_bucket
    key      = "${local.secrets.r2_prefix}/${path_relative_to_include()}/terraform.tfstate"
    region   = "auto"

    access_key = local.secrets.r2_access_key_id
    secret_key = local.secrets.r2_secret_access_key

    endpoints = {
      s3 = "https://${local.secrets.r2_account_id}.r2.cloudflarestorage.com"
    }

    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
    use_path_style              = true
  }
  
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
}

## Provider config
generate "provider_proxmox" {
  path      = "provider_proxmox.tf"
  if_exists = "overwrite_terragrunt"

  contents = <<EOF
terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.98.1"
    }
  }
}

provider "proxmox" {
  endpoint  = var.pm_endpoint
  api_token = var.pm_api_token
  insecure  = true

  ssh {
    agent    = true
    username = "root"

    node {
      name    = "pve"
      address = "192.168.10.10"
      port    = 22
    }
  }
}
EOF
}