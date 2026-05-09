terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.101"
    }
  }
}

provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  api_token = "${var.proxmox_api_token_id}=${var.proxmox_api_token_secret}"
  insecure  = true
  ssh {
    agent    = true
    username = "root"
  }
}

resource "proxmox_virtual_environment_file" "user_data" {
  content_type = "snippets"
  datastore_id = "local"
  node_name    = "grid"

  source_raw {
    file_name = "nautobot-user-data.yaml"
    data = templatefile("${path.module}/user-data.yaml.tpl", {
      hostname = "nautobot"
      pubkey   = trimspace(file(pathexpand("~/.ssh/id_ed25519.pub")))
    })
  }
}

resource "proxmox_virtual_environment_vm" "nautobot" {
  name      = "nautobot"
  node_name = "grid"
  vm_id     = 252

  clone {
    vm_id = 9000
    full  = true
  }

  agent { enabled = true }

  cpu {
    cores = 2
    type  = "host"
  }

  memory {
    dedicated = 4096
  }

  disk {
    datastore_id = "local-lvm"
    interface    = "scsi0"
    size         = 32
  }

  network_device {
    bridge = "vmbr0"
  }

  initialization {
    datastore_id      = "local-lvm"
    user_data_file_id = proxmox_virtual_environment_file.user_data.id

    ip_config {
      ipv4 {
        address = "192.168.0.252/24"
        gateway = "192.168.0.1"
      }
    }
  }
}

output "nautobot_ip" {
  value = "192.168.0.252"
}
