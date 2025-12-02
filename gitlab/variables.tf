variable "pm_endpoint" {
  type = string
}

variable "pm_api_token" {
  type      = string
  sensitive = true
}

variable "pm_template_id" {
  type = number
}

variable "pm_datastore_id" {
  type = string
}

variable "node_name" {
  type    = string
  default = "pve"
}

variable "ssh_keys" {
  type = list(string)
}

variable "ip" {
  type = string
}

# NETWORKING

variable "net" {
  type = object({
    cidr        = number
    gateway     = string
    dns_servers = list(string)
    domain      = string
  })
}

variable "nics" {
  type = map(object({
    bridge  = string
    model   = string
    vlan_id = number
  }))
}


# RESOURCES (atomic, as module expects)

variable "cpu" {
  type    = number
  default = 2
}

variable "memory" {
  type    = number
  default = 1024
}

variable "disk_size" {
  type    = number
  default = 40
}

variable "disk_format" {
  type    = string
  default = "qcow2"
}

variable "disk_ssd" {
  type    = bool
  default = true
}

# EXTRA DISKS (map-based)
variable "extra_disks" {
  type = map(object({
    datastore_id = string
    size         = number
    interface    = optional(string)
    file_format  = optional(string)
    discard      = optional(string)
    ssd          = optional(bool)
    iothread     = optional(bool)
  }))
  default = {}
}