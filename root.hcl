locals {
  default_net = {
    cidr        = 24
    gateway     = "192.168.10.1"
    dns_servers = ["192.168.10.1"]
    domain      = "lan.arpa"
  }

  default_nics = {
    main = {
      bridge  = "vmbr0"
      model   = "virtio"
      ## vlan_id = 10
    }
  }
  
  # Читаем секреты из secrets.hcl
  secrets = read_terragrunt_config("${get_repo_root()}/infra/prod/secrets.hcl").locals
}

inputs = {
  net  = local.default_net
  nics = local.default_nics
}

remote_state {
  backend = "s3"
  
  config = {
    bucket   = local.secrets.gcs_bucket
    key      = "${local.secrets.gcs_prefix}/${path_relative_to_include()}/terraform.tfstate"
    region   = "us"
    
    # HMAC ключи для S3-совместимого доступа к GCS
    access_key = local.secrets.gcs_access_key
    secret_key = local.secrets.gcs_secret_key
    
    # Endpoint для Google Cloud Storage (S3-совместимый API)
    endpoint = "https://storage.googleapis.com"
    
    # Критически важно для GCS через S3 API
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
    force_path_style            = true  # Обязательно для GCS - использует path-style URLs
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
      version = "~> 0.83.2"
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