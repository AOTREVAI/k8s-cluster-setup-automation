resource "proxmox_virtual_environment_download_file" "debian_image" {
  node_name    = var.node_name
  datastore_id = "local"
  content_type = "iso"
  file_name    = "debian-13-generic-amd64.img"
  url          = "https://cloud.debian.org/images/cloud/trixie/latest/debian-13-generic-amd64.qcow2"
}

resource "proxmox_virtual_environment_file" "user_data" {
  node_name    = var.node_name
  datastore_id = "local"
  content_type = "snippets"

  source_raw {
    file_name = "debian-user-data.yaml"
    data      = <<-EOF
      #cloud-config
      hostname: debian-vm
      package_update: true
      packages:
        - qemu-guest-agent
      users:
        - default
        - name: debian
          groups: [sudo]
          shell: /bin/bash
          sudo: ALL=(ALL) NOPASSWD:ALL
          ssh_authorized_keys:
            - ${trimspace(file(var.ssh_public_key_path))}
      runcmd:
        - systemctl enable --now qemu-guest-agent
    EOF
  }
}

resource "proxmox_virtual_environment_vm" "debian" {
  name      = "debian-vm"
  node_name = var.node_name

  operating_system { type = "l26" }

  agent { enabled = true }

  cpu {
    cores = 2
    type  = "x86-64-v2-AES"
  }

  memory { dedicated = 2048 }

  disk {
    datastore_id = "local-lvm"
    file_id      = proxmox_virtual_environment_download_file.debian_image.id
    interface    = "scsi0"
    size         = 20
    discard      = "on"
    iothread     = true
  }

  network_device { bridge = "vmbr0" }

  initialization {
    datastore_id      = "local-lvm"
    user_data_file_id = proxmox_virtual_environment_file.user_data.id

    ip_config {
      ipv4 { address = "dhcp" }
    }
  }

  serial_device {}   # Debian cloud images expect a serial console
}

output "vm_ip" {
  value = try(proxmox_virtual_environment_vm.debian.ipv4_addresses[1][0], "pending (needs guest agent)")
}
