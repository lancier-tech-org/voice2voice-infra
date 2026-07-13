#!/bin/bash
###############################################################################
# Start Voice2Voice GPU VM
###############################################################################

set -euo pipefail

RESOURCE_GROUP="v2v-prod-centralindia"
VM_NAME="v2v-prod-vm"

echo "Starting VM: ${VM_NAME}..."
az vm start \
  --resource-group "$RESOURCE_GROUP" \
  --name "$VM_NAME"

# Get public IP
IP=$(az vm show \
  --resource-group "$RESOURCE_GROUP" \
  --name "$VM_NAME" \
  --show-details \
  --query publicIps \
  --output tsv)

echo ""
echo "VM started successfully!"
echo "Public IP: ${IP}"
echo "SSH: ssh v2vadmin@${IP}"
echo "App: https://v2v.lancieretech.com"
