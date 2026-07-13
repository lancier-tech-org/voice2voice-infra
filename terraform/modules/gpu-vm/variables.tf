variable "prefix" {
  description = "Resource name prefix"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for the VM NIC"
  type        = string
}

variable "public_ip_id" {
  description = "Public IP resource ID"
  type        = string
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
  description = "VM admin SSH username"
  type        = string
  default     = "v2vadmin"
}

variable "admin_ssh_public_key" {
  description = "SSH public key for admin access"
  type        = string
}

variable "auto_shutdown_time" {
  description = "Daily auto-shutdown time (HHMM format, 24hr)"
  type        = string
  default     = "2300"
}

variable "auto_shutdown_timezone" {
  description = "Timezone for auto-shutdown"
  type        = string
  default     = "India Standard Time"
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
