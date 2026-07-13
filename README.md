# Voice2Voice Azure Infrastructure

End-to-end infrastructure for the Voice2Voice (RVC-based) real-time voice conversion system on Azure.

## Architecture

```
                    ┌──────────────────────────────────────────────┐
                    │  Azure Resource Group: v2v-prod-centralindia │
                    │                                              │
  User Browser ──►  │  ┌─────────────────────────────────────┐     │
  (v2v.lancieretech │  │  GPU VM: Standard_NC4as_T4_v3       │     │
   .com)            │  │  ┌───────┐   ┌──────────────────┐   │     │
        │           │  │  │ Nginx │──►│ Docker Container  │   │     │
        │           │  │  │ :443  │   │ ┌──────────────┐  │   │     │
        ▼           │  │  │ :80   │   │ │ FastAPI :8000 │  │   │     │
  Public IP ───────►│  │  │ TLS   │   │ │ + RVC Engine  │  │   │     │
  (Static)          │  │  │ WSS   │   │ │ + T4 GPU      │  │   │     │
                    │  │  └───────┘   │ └──────────────┘  │   │     │
                    │  │              └──────────────────┘   │     │
                    │  │  OS: Ubuntu 22.04 + NVIDIA Driver   │     │
                    │  └─────────────────────────────────────┘     │
                    │                                              │
                    │  ┌─────────┐  ┌──────────────┐               │
                    │  │ VNet    │  │ NSG          │               │
                    │  │10.2.0.0 │  │ 22,80,443,   │               │
                    │  │ /16     │  │ 8000 allowed │               │
                    │  └─────────┘  └──────────────┘               │
                    └──────────────────────────────────────────────┘

DNS: GoDaddy → A record → Azure Public IP
TLS: Let's Encrypt (certbot on VM)
```

## Prerequisites

1. **Azure CLI** installed: `curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash`
2. **Terraform** >= 1.5: `https://developer.hashicorp.com/terraform/install`
3. **GitHub CLI** (optional): `https://cli.github.com/`
4. Azure Subscription: `38bb1787-704a-4783-831e-c77b75d7daba`

## Quick Start (Step-by-Step)

### Step 1: Azure Authentication

```bash
az login
az account set --subscription "38bb1787-704a-4783-831e-c77b75d7daba"
```

### Step 2: Create Service Principal for Terraform + GitHub Actions

```bash
az ad sp create-for-rbac \
  --name "voice2voice-terraform-sp" \
  --role Contributor \
  --scopes /subscriptions/38bb1787-704a-4783-831e-c77b75d7daba \
  --sdk-auth
```

Save the JSON output — you'll need these values:
- `clientId` → `ARM_CLIENT_ID`
- `clientSecret` → `ARM_CLIENT_SECRET`
- `tenantId` → `ARM_TENANT_ID`
- `subscriptionId` → `ARM_SUBSCRIPTION_ID`

### Step 3: Create Terraform State Backend

```bash
cd terraform/environments/prod
chmod +x ../../../scripts/create-state-backend.sh
../../../scripts/create-state-backend.sh
```

### Step 4: Initialize & Deploy Infrastructure

```bash
cd terraform/environments/prod
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

### Step 5: Configure GitHub Secrets

In your GitHub repo (`lancier-tech-org/voice2voice-infra`), add these secrets:

| Secret Name | Value |
|---|---|
| `ARM_CLIENT_ID` | From Step 2 |
| `ARM_CLIENT_SECRET` | From Step 2 |
| `ARM_TENANT_ID` | From Step 2 |
| `ARM_SUBSCRIPTION_ID` | `38bb1787-704a-4783-831e-c77b75d7daba` |
| `VM_ADMIN_SSH_PUBLIC_KEY` | Your SSH public key (`cat ~/.ssh/id_rsa.pub`) |
| `VM_PUBLIC_IP` | From Terraform output |
| `VM_ADMIN_USERNAME` | `v2vadmin` |

### Step 6: GoDaddy DNS Setup

After `terraform apply`, get the VM's public IP:

```bash
terraform output vm_public_ip
```

In GoDaddy DNS for `lancieretech.com`:
1. Go to DNS Management
2. Add **A Record**:
   - **Name:** `v2v`
   - **Value:** `<VM_PUBLIC_IP from terraform output>`
   - **TTL:** 600

### Step 7: SSH into VM & Deploy Application

```bash
# SSH into the VM
ssh v2vadmin@<VM_PUBLIC_IP>

# The cloud-init script auto-installs: NVIDIA drivers, Docker, nvidia-container-toolkit, Nginx, Certbot
# Wait for cloud-init to complete (check with):
cloud-init status --wait

# Setup TLS certificate
sudo certbot --nginx -d v2v.lancieretech.com --non-interactive --agree-tos -m subscription@lancieretechnologies.com

# Clone and deploy the application
git clone https://github.com/lancier-tech-org/voice2voice.git /home/v2vadmin/voice2voice
cd /home/v2vadmin/voice2voice

# Build and run
docker compose up -d --build

# Verify
curl https://v2v.lancieretech.com/health
```

## Repository Structure

```
voice2voice-infra/
├── README.md
├── terraform/
│   ├── modules/
│   │   ├── resource-group/      # Azure Resource Group
│   │   ├── network/             # VNet, Subnet, NSG, Public IP
│   │   ├── gpu-vm/              # NC4as_T4_v3 VM + cloud-init
│   │   └── state-backend/       # Blob Storage for TF state
│   └── environments/
│       └── prod/                # Production config
│           ├── main.tf
│           ├── variables.tf
│           ├── outputs.tf
│           ├── terraform.tfvars
│           └── backend.tf
├── docker/
│   ├── Dockerfile               # CUDA 12.1 + Python + RVC
│   └── docker-compose.yml       # GPU-enabled compose
├── nginx/
│   └── v2v.conf                 # Nginx reverse proxy + WebSocket
├── scripts/
│   ├── create-state-backend.sh  # One-time state backend setup
│   ├── cloud-init.sh            # VM bootstrap (NVIDIA + Docker)
│   ├── vm-start.sh              # Start VM (save costs)
│   └── vm-stop.sh               # Stop VM (save costs)
├── .github/
│   └── workflows/
│       ├── terraform-plan.yml   # Plan on PR
│       ├── terraform-apply.yml  # Apply on manual dispatch
│       ├── vm-start-stop.yml    # Start/Stop VM manually
│       └── deploy-app.yml       # Deploy app to VM
└── docs/
    └── OPERATIONS.md            # Day-to-day operations guide
```

## Cost Estimate

| Resource | Cost |
|---|---|
| Standard_NC4as_T4_v3 (running) | ~₹44/hr (~$0.53/hr) |
| Standard_NC4as_T4_v3 (stopped) | ₹0 (deallocated) |
| OS Disk (128GB SSD) | ~₹800/mo (~$10/mo) |
| Public IP (static) | ~₹300/mo (~$3.65/mo) |
| Storage Account (TF state) | ~₹10/mo |
| **Total (VM stopped, disk only)** | **~₹1,110/mo (~$13.65/mo)** |
| **Total (VM running 4hrs/day)** | **~₹6,390/mo (~$78/mo)** |

You have $1,000 Azure credits expiring Oct 2, 2026 — this covers ~12 months of moderate usage.

## VM Start/Stop (Cost Control)

```bash
# Stop VM (deallocate — no compute charges)
./scripts/vm-stop.sh

# Start VM
./scripts/vm-start.sh

# Or use GitHub Actions: Actions → "VM Start/Stop" → Run workflow
```
