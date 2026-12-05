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
