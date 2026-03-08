variable "name" {
  type = string
}

variable "node_name" {
  type = string
}

variable "pm_template_id" {
  type = number
}

variable "pm_datastore_id" {
  type = string
}

variable "pm_endpoint" {
  type = string
}

variable "pm_api_token" {
  type      = string
  sensitive = true
}

variable "cpu" {
  type = number
}

variable "memory" {
  type = number
}

variable "disk_size" {
  type = number
}

variable "disk_format" {
  type    = string
  default = "qcow2"
}

variable "disk_ssd" {
  type    = bool
  default = true
}

variable "nics" {
  type = map(object({
    bridge  = string
    model   = string
    # vlan_id = number
  }))
}

variable "net" {
  type = object({
    cidr        = number
    gateway     = string
    domain      = string
    dns_servers = list(string)
  })
}

variable "ip" {
  type = string
}

variable "ssh_keys" {
  type = list(string)
}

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