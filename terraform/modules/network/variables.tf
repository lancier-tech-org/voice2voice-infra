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
  description = "Admin IP for SSH/debug access. Use '*' for any (less secure)."
  type        = string
  default     = "*"
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
