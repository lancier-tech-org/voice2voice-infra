# Voice2Voice — Operations Guide

## Day-to-Day Operations

### Starting the VM for an Exam Session

**Option 1: GitHub Actions (recommended)**
1. Go to GitHub repo → Actions → "VM Start/Stop"
2. Click "Run workflow" → Select "start" → Run
3. Wait ~3 minutes for VM to boot + Docker container to start
4. Verify: `https://v2v.lancieretech.com/health`

**Option 2: Azure CLI**
```bash
./scripts/vm-start.sh
```

**Option 3: Azure Portal**
1. Go to portal.azure.com → Virtual Machines → v2v-prod-vm
2. Click "Start"

### Stopping the VM After Exam (IMPORTANT — saves money)

```bash
./scripts/vm-stop.sh
```
Or use GitHub Actions → "VM Start/Stop" → "stop"

### Deploying Application Updates

```bash
# Via GitHub Actions (recommended)
# Actions → "Deploy Application" → Run workflow → enter branch name

# Via SSH (manual)
ssh v2vadmin@<VM_IP>
cd /home/v2vadmin/voice2voice
git pull origin main
docker compose -f docker/docker-compose.yml up -d --build
```

### Checking Application Health

```bash
# From anywhere
curl https://v2v.lancieretech.com/health

# Expected response:
# {
#   "status": "ok",
#   "backend": "RVC",
#   "device": "cuda",
#   "models_loaded": true,
#   "current_voice": null,
#   "training_active": false
# }
```

### Viewing Logs

```bash
ssh v2vadmin@<VM_IP>

# Application logs
docker logs v2v-app --tail=100 -f

# Nginx logs
sudo tail -f /var/log/nginx/access.log
sudo tail -f /var/log/nginx/error.log

# Cloud-init bootstrap log (first boot only)
cat /var/log/v2v-cloud-init.log
```

### GPU Status Check

```bash
ssh v2vadmin@<VM_IP>

# Check NVIDIA driver
nvidia-smi

# Check GPU usage inside container
docker exec v2v-app nvidia-smi
```

---

## TLS Certificate Renewal

Let's Encrypt certificates expire every 90 days. Certbot auto-renewal is configured, but verify:

```bash
ssh v2vadmin@<VM_IP>
sudo certbot renew --dry-run
```

---

## Troubleshooting

### VM won't start — "InsufficientCapacity"
GPU VMs have limited capacity. Try:
1. Wait 30 minutes and retry
2. If persistent, consider changing region in terraform.tfvars

### Docker container won't start
```bash
ssh v2vadmin@<VM_IP>
docker logs v2v-app --tail=50
# Common issues:
# - NVIDIA driver not loaded → reboot the VM
# - Out of disk space → check with: df -h
# - Model files missing → check volumes
```

### WebSocket connection drops
1. Check Nginx config: `sudo nginx -t`
2. Check proxy timeout settings in `/etc/nginx/sites-available/v2v.conf`
3. Verify WebSocket upgrade headers in browser dev tools

### DNS not resolving
1. Verify GoDaddy A record: `nslookup v2v.lancieretech.com`
2. DNS propagation can take up to 10 minutes (TTL 600)
3. Check GoDaddy hasn't reverted nameservers (known issue)

---

## Cost Management

| Action | Monthly Cost |
|---|---|
| VM running 24/7 | ~$385/mo |
| VM running 4hr/day | ~$78/mo |
| VM stopped (disk only) | ~$14/mo |

**Auto-shutdown** is configured at 11 PM IST daily as a safety net. Always manually stop the VM after exam sessions for maximum savings.

**Azure Credits:** $1,000 available, expiring Oct 2, 2026. At 4hr/day usage, credits last ~12 months.

---

## Infrastructure Changes

All infrastructure changes go through Terraform:

1. Edit files in `terraform/environments/prod/`
2. Create a PR → Terraform Plan runs automatically
3. Review the plan in PR comments
4. Merge PR
5. Go to Actions → "Terraform Apply" → type "apply" → Run workflow

**NEVER** make infrastructure changes directly in Azure Portal. If you do, Terraform will detect drift and may try to revert your changes.
