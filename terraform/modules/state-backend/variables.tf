variable "resource_group_name" {
  description = "Resource group for state storage"
  type        = string
  default     = "v2v-tfstate-rg"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "centralindia"
}

variable "storage_account_name" {
  description = "Storage account name (must be globally unique, lowercase, no hyphens)"
  type        = string
  default     = "v2vtfstate38bb"
}

variable "container_name" {
  description = "Blob container name"
  type        = string
  default     = "tfstate"
}

variable "tags" {
  description = "Tags"
  type        = map(string)
  default     = {}
}
