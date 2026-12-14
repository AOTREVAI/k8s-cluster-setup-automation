# resource "proxmox_virtual_environment_download_file" "debian_image" {
#   node_name    = var.node_name
#   datastore_id = "local"
#   content_type = "iso"
#   file_name    = "debian-13-generic-amd64.img"
#   url          = "https://cloud.debian.org/images/cloud/trixie/latest/debian-13-generic-amd64.qcow2"
# }

resource "proxmox_virtual_environment_file" "user_data" {
  for_each = var.vms 
  node_name    = var.node_name
  datastore_id = "local"
  content_type = "snippets"

  source_raw {
    file_name = "${each.key}-user-data.yaml"
    data      = <<-EOF
      #cloud-config
      hostname: ${each.key}
      package_update: false
      users:
        - default
        - name: debian
          groups: [sudo]
          shell: /bin/bash
          sudo: ALL=(ALL) NOPASSWD:ALL
          ssh_authorized_keys:
            - ${trimspace(file(var.ssh_public_key_path))}
    EOF
  }
}

resource "proxmox_virtual_environment_vm" "vm" {
  for_each = var.vms 
  
  name      = each.key
  node_name = var.node_name

  operating_system { type = "l26" }

  agent { enabled = false }

  cpu {
    cores = each.value.vcpu 
    type  = "x86-64-v2-AES"
  }

  memory { dedicated = each.value.memory }

  disk {
    datastore_id = "local-lvm"
    file_id = "local:iso/debian-13-generic-amd64.img"
    # file_id      = proxmox_virtual_environment_download_file.debian_image.id # per scaricare l'immagine ogni volta
    interface    = "scsi0"
    size         = 5
    discard      = "on"
    iothread     = true
  }

  network_device { bridge = var.network_interface }

  initialization {
    datastore_id      = "local-lvm"
    user_data_file_id = proxmox_virtual_environment_file.user_data[each.key].id

    ip_config {
      ipv4 {
        address = each.value.ip
        gateway = var.default_gateway
      }
    }
  }

  serial_device {}   # Debian cloud images expect a serial console
}

# output "master_ip" {
#   value = try(proxmox_virtual_environment_vm.vm["master"].ipv4_addresses[1][0], "pending (needs guest agent)")
# }
# output "worker1_ip" {
#   value = try(proxmox_virtual_environment_vm.vm["worker1"].ipv4_addresses[1][0], "pending (needs guest agent)")
# }
# output "worker2_ip" {
#   value = try(proxmox_virtual_environment_vm.vm["worker2"].ipv4_addresses[1][0], "pending (needs guest agent)")
# }
