###############################################################################
# Voice2Voice — Production Environment
# Azure: Central India | VM: Standard_NC4as_T4_v3 (T4 GPU)
###############################################################################

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

# ─── Locals ─────────────────────────────────────────────────────────────────
locals {
  prefix = "v2v-prod"
  tags = {
    Project     = "voice2voice"
    Environment = "production"
    ManagedBy   = "terraform"
    Owner       = "lanciere"
  }
}

# ─── Resource Group ─────────────────────────────────────────────────────────
module "resource_group" {
  source = "../../modules/resource-group"

  name     = "${local.prefix}-centralindia"
  location = var.location
  tags     = local.tags
}

# ─── Network ────────────────────────────────────────────────────────────────
module "network" {
  source = "../../modules/network"

  prefix              = local.prefix
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  vnet_cidr           = var.vnet_cidr
  subnet_cidr         = var.subnet_cidr
  admin_ip_cidr       = var.admin_ip_cidr
  tags                = local.tags
}

# ─── GPU VM ──────────────────────────────────────────────────────────────────
module "gpu_vm" {
  source = "../../modules/gpu-vm"

  prefix               = local.prefix
  location             = module.resource_group.location
  resource_group_name  = module.resource_group.name
  subnet_id            = module.network.subnet_id
  public_ip_id         = module.network.public_ip_id
  vm_size              = var.vm_size
  os_disk_size_gb      = var.os_disk_size_gb
  admin_username       = var.admin_username
  admin_ssh_public_key = var.admin_ssh_public_key
  auto_shutdown_time   = var.auto_shutdown_time
  tags                 = local.tags
}
