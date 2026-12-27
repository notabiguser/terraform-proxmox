variable "proxmox_api_url" {
  type        = string
  description = "Proxmox API URL, e.g., https://proxmox.example.com:8006"
}

variable "node_name" {
  type        = string
  default     = "pve"
  description = "Name of the Proxmox node where VMs will be created"
}

variable "datastore_id" {
  type        = string
  default     = "local-zfs"
  description = "Name of the local ZFS storage pool where VMs will be created"
}

variable "gateway" {
  type        = string
  default     = "192.168.1.1"
  description = "Gateway IP address for the VM network"
}

variable "network_bridge" {
  type        = string
  default     = "vmbr0"
  description = "Name of the Proxmox network bridge used by the VMs"
}

variable "proxmox_api_token" {
  type        = string
  sensitive   = true
  description = "API token id in the format terraform@pve!provider=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
}

variable "debian_image_url" {
  type        = string
  default     = "https://cloud.debian.org/images/cloud/trixie/20261209-2687/debian-13-genericcloud-amd64-20261209-2687.qcow2"
  description = "URL to the Debian cloud image to be downloaded"
}

variable "debian_image_sha512" {
  type        = string
  default     = "5edd7292735159fc16780bd3a4316e35a3efd1cfd0bf4f8696ebb59142c764d793a4b274bbae704c7cf63b8de8dc8bff03ac8ec2c4f6e1d5e7bd0d13607afb9b"
  description = "Expected SHA-512 checksum of the file at debian_image_url"

  validation {
    condition     = can(regex("^[0-9a-f]{128}$", var.debian_image_sha512))
    error_message = "debian_image_sha512 must contain exactly 128 lowercase hexadecimal characters."
  }
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key for VM access"
}

variable "vms" {
  type = map(object({
    cores  = number
    memory = number
    disk   = number
    ip     = string
  }))
  default = {
    control-plane-01 = { cores = 4, memory = 4096, disk = 20, ip = "192.168.1.101/24" }
    control-plane-02 = { cores = 4, memory = 4096, disk = 20, ip = "192.168.1.102/24" }
    control-plane-03 = { cores = 4, memory = 4096, disk = 20, ip = "192.168.1.103/24" }
    worker-01        = { cores = 4, memory = 4096, disk = 20, ip = "192.168.1.104/24" }
    worker-02        = { cores = 4, memory = 4096, disk = 20, ip = "192.168.1.105/24" }
    worker-03        = { cores = 4, memory = 4096, disk = 20, ip = "192.168.1.106/24" }
  }
  description = "Map of virtual machines and their hardware and network configuration"
}
