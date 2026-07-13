#!/bin/bash
###############################################################################
# Create Azure Blob Storage Backend for Terraform State
# Run this ONCE before the first terraform init
###############################################################################

set -euo pipefail

RESOURCE_GROUP="v2v-tfstate-rg"
STORAGE_ACCOUNT="v2vtfstate38bb"
CONTAINER="tfstate"
LOCATION="centralindia"

echo "Creating Terraform state backend..."

# Create resource group
echo "[1/3] Creating resource group: ${RESOURCE_GROUP}..."
az group create \
  --name "$RESOURCE_GROUP" \
  --location "$LOCATION" \
  --tags Project=voice2voice ManagedBy=terraform

# Create storage account
echo "[2/3] Creating storage account: ${STORAGE_ACCOUNT}..."
az storage account create \
  --name "$STORAGE_ACCOUNT" \
  --resource-group "$RESOURCE_GROUP" \
  --location "$LOCATION" \
  --sku Standard_LRS \
  --kind StorageV2 \
  --min-tls-version TLS1_2 \
  --tags Project=voice2voice ManagedBy=terraform

# Create blob container
echo "[3/3] Creating container: ${CONTAINER}..."
az storage container create \
  --name "$CONTAINER" \
  --account-name "$STORAGE_ACCOUNT" \
  --auth-mode login

echo ""
echo "====================================="
echo "  State backend created successfully!"
echo "====================================="
echo "Resource Group:  ${RESOURCE_GROUP}"
echo "Storage Account: ${STORAGE_ACCOUNT}"
echo "Container:       ${CONTAINER}"
echo ""
echo "You can now run: terraform init"
