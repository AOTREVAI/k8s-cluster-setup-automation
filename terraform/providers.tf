terraform {
  required_version = ">= 1.5"
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.125.1"
    }
  }
}

provider "proxmox" {
  endpoint  = var.pm_endpoint        
  api_token = var.pm_api_token
  insecure  = true                   

  ssh {
    agent    = false
    username = "root"
    private_key = file("~/.ssh/proxmox")
  }
}
