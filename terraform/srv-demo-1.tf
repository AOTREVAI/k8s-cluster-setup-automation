resource "proxmox_vm_qemu" "srv_demo_1" {
  name = "srv-demo-1"
  desc = "server debian"
  vmid = "504"
  target_node = "proxmox"
  
  agent = 1 
  
  clone = "debian-cloud"
  cores = 2
  sockets = 1 
  cpu = "host"
  memory = 2048
  
  network {
    bridge = "vmbr0"
    model = "virtio"
  }
  
  disk {
    storage = "local-lvm"
    type = "scsi"
    size = "3G"
  }
  cloudinit_cdrom_storage = "local-lvm"  
  os_type = "cloud-init"
  ipconfig0 = "ip=192.168.122.105/24,gw=192.168.122.1"
  ciuser = "maintenance" 
  sshkeys = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIB/jfFFzMoUYw6Hob2fVosIsqVt+s0kk/Jg1r3XxfQ/L"
}
