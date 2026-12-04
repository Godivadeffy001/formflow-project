#!/usr/bin/env bash
set -euo pipefail

# Confirm Azure CLI is installed and authenticated
if ! command -v az >/dev/null 2>&1; then
  echo "ERROR: Azure CLI is not installed."
  exit 1
fi

if ! az account show >/dev/null 2>&1; then
  echo "ERROR: Please sign in first using: az login"
  exit 1
fi

echo "Azure account:"
az account show --query "{subscription:name, user:user.name}" -o table

# VM configuration
read -rp "Resource group [formflow-rg]: " RESOURCE_GROUP
RESOURCE_GROUP=${RESOURCE_GROUP:-formflow-rg}

read -rp "Azure region [eastasia]: " LOCATION
LOCATION=${LOCATION:-eastasia}

read -rp "VM name [formflow-vm]: " VM_NAME
VM_NAME=${VM_NAME:-formflow-vm}

ADMIN_USER="azureuser"

echo
if ! az group show --name "$RESOURCE_GROUP" >/dev/null 2>&1; then
  echo "Creating resource group..."
  az group create \
    --name "$RESOURCE_GROUP" \
    --location "$LOCATION" \
    --output table
else
  echo "Using existing resource group: $RESOURCE_GROUP"
fi

echo
echo "Creating Ubuntu 24.04 VM..."
az vm create \
  --resource-group "$RESOURCE_GROUP" \
  --name "$VM_NAME" \
  --location "$LOCATION" \
  --image Ubuntu2404 \
  --size Standard_D2as_v6 \
  --admin-username "$ADMIN_USER" \
  --generate-ssh-keys \
  --public-ip-sku Standard \
  --nsg-rule SSH \
  --output table

echo
echo "Opening HTTP port 80..."
az vm open-port \
  --resource-group "$RESOURCE_GROUP" \
  --name "$VM_NAME" \
  --port 80 \
  --priority 1001 \
  --output table

PUBLIC_IP=$(az vm show \
  --resource-group "$RESOURCE_GROUP" \
  --name "$VM_NAME" \
  --show-details \
  --query publicIps \
  --output tsv)

echo
echo "VM PROVISIONED"
echo "Resource group: $RESOURCE_GROUP"
echo "VM name: $VM_NAME"
echo "Admin username: $ADMIN_USER"
echo "Public IP: $PUBLIC_IP"
echo "HTTP URL: http://$PUBLIC_IP"
