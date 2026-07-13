###############################################################################
# Terraform State Backend — Azure Blob Storage
###############################################################################

terraform {
  backend "azurerm" {
    resource_group_name  = "v2v-tfstate-rg"
    storage_account_name = "v2vtfstate38bb"
    container_name       = "tfstate"
    key                  = "voice2voice/prod/terraform.tfstate"
  }
}
