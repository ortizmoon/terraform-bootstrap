locals {
  gitlab_defaults = {
    pm_template_id  = 1001
    pm_datastore_id = "HDD_STOR"
    node_name       = "pve"
    disk_format     = "qcow2"
    disk_ssd        = true
  }
}
