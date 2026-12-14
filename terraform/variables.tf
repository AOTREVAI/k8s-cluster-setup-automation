variable "pm_endpoint"   { type = string }
variable "pm_api_token" {
  type      = string
  sensitive = true
}
variable "node_name"     { type = string }
variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/proxmox.pub"
}
variable "default_gateway" {
  type = string
  default = "192.168.122.1"
}

variable "network_interface" {
  type = string
  default = "vmbr0"
}
variable "vms" {
  type = map(object({
    memory = number 
    vcpu = number
    ip = string
  }))
  default = {
    master = { memory = 4096, vcpu = 2, ip = "192.168.122.123/24"}
    worker1 = { memory = 4096, vcpu = 2, ip = "192.168.122.124/24"}
    worker2 = { memory = 4096, vcpu = 2, ip = "192.168.122.125/24"}
  }
}
