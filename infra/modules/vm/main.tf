locals {
  ## For deterministic NIC
  nics_by_index = { for idx, nic in var.nics : idx => nic }
}

resource "proxmox_virtual_environment_vm" "this" {
  name      = "${var.name}.${var.net.domain}"
  node_name = var.node_name

  clone {
    vm_id = var.pm_template_id
  }

  agent {
    enabled = true
    timeout = "1m"
  }

  cpu {
    sockets = 1
    cores   = var.cpu
    type    = "host"
  }

  memory {
    dedicated = var.memory
  }

  # MAIN DISK
  disk {
    datastore_id = var.pm_datastore_id
    interface    = "scsi0"
    size         = var.disk_size
    ssd          = var.disk_ssd
    file_format  = var.disk_format
    discard      = var.disk_ssd ? "on" : "ignore"
  }

  # EXTRA DISKS
  dynamic "disk" {
    for_each = var.extra_disks
    content {
      datastore_id = disk.value.datastore_id
      interface    = coalesce(
        disk.value.interface,
        "scsi${index(keys(var.extra_disks), disk.key) + 1}"
      )
      size         = disk.value.size
      file_format  = coalesce(disk.value.file_format, "qcow2")
      discard      = coalesce(disk.value.discard, "on")
      ssd          = coalesce(disk.value.ssd, true)
      iothread     = coalesce(disk.value.iothread, false)
    }
  }

  dynamic "network_device" {
    for_each = local.nics_by_index
    content {
      bridge = network_device.value.bridge
      model  = network_device.value.model
    }
  }

  operating_system {
    type = "l26"
  }

  initialization {
    datastore_id      = var.pm_datastore_id

    dns {
      domain  = var.net.domain
      servers = var.net.dns_servers
    }

    ip_config {
      ipv4 {
        address = "${var.ip}/${var.net.cidr}"
        gateway = var.net.gateway
      }
    }

    user_account {
      username = "root"
      keys     = var.ssh_keys
    }
  }

  serial_device {}

  lifecycle {
    ignore_changes = [
      cpu[0].type,
      agent,
    ]
  }
}
