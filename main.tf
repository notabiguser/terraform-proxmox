resource "proxmox_download_file" "debian_image" {
  content_type        = "import"
  datastore_id        = "local"
  node_name           = var.node_name
  url                 = var.debian_image_url
  checksum_algorithm  = "sha512"
  checksum            = var.debian_image_sha512
  file_name           = "debian-13-genericcloud-amd64.qcow2"
  overwrite_unmanaged = true
}

resource "proxmox_virtual_environment_vm" "vm" {
  for_each  = var.vms
  name      = each.key
  node_name = var.node_name

  cpu {
    cores = each.value.cores
  }

  memory {
    dedicated = each.value.memory
  }

  disk {
    datastore_id = var.datastore_id
    interface    = "scsi0"
    import_from  = proxmox_download_file.debian_image.id
    size         = each.value.disk
  }

  network_device {
    bridge = var.network_bridge
  }

  initialization {
    datastore_id = var.datastore_id
    ip_config {
      ipv4 {
        address = each.value.ip
        gateway = var.gateway
      }
    }
    user_account {
      username = "debian"
      keys     = [var.ssh_public_key]
    }
  }

  operating_system {
    type = "l26"
  }

  lifecycle {
    prevent_destroy = true
  }
}
