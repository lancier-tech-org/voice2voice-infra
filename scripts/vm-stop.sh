#!/bin/bash
###############################################################################
# Stop (Deallocate) Voice2Voice GPU VM — No compute charges when stopped
###############################################################################

set -euo pipefail

RESOURCE_GROUP="v2v-prod-centralindia"
VM_NAME="v2v-prod-vm"

echo "Stopping (deallocating) VM: ${VM_NAME}..."
az vm deallocate \
  --resource-group "$RESOURCE_GROUP" \
  --name "$VM_NAME"

echo ""
echo "VM deallocated. No compute charges while stopped."
echo "Disk charges (~$10/mo) still apply."
echo "Start again with: ./scripts/vm-start.sh"
