module "gitlab" {
  source = "../modules/vm"

  name            = "gitlab"
  node_name       = var.node_name

  # Core VM resources
  cpu        = var.cpu
  memory     = var.memory
  disk_size  = var.disk_size
  disk_ssd   = var.disk_ssd
  disk_format = var.disk_format

  # Network
  nics = var.nics
  net  = var.net
  ip   = var.ip

  # Proxmox
  pm_template_id  = var.pm_template_id
  pm_datastore_id = var.pm_datastore_id

  # Access
  ssh_keys = var.ssh_keys

  # Additional disks
  extra_disks = var.extra_disks
}