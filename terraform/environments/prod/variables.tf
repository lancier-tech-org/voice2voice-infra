###############################################################################
# Variables — Production
###############################################################################

variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "centralindia"
}

variable "vnet_cidr" {
  description = "VNet address space"
  type        = string
  default     = "10.2.0.0/16"
}

variable "subnet_cidr" {
  description = "VM subnet CIDR"
  type        = string
  default     = "10.2.1.0/24"
}

variable "admin_ip_cidr" {
  description = "Admin IP for SSH/debug access. Use '*' to allow all (less secure)."
  type        = string
  default     = "*"
}

variable "vm_size" {
  description = "Azure VM size"
  type        = string
  default     = "Standard_NC4as_T4_v3"
}

variable "os_disk_size_gb" {
  description = "OS disk size in GB"
  type        = number
  default     = 128
}

variable "admin_username" {
  description = "VM admin username"
  type        = string
  default     = "v2vadmin"
}

variable "admin_ssh_public_key" {
  description = "SSH public key for VM admin access"
  type        = string
}

variable "auto_shutdown_time" {
  description = "Auto-shutdown time in HHMM format (24hr, IST)"
  type        = string
  default     = "2300"
}
