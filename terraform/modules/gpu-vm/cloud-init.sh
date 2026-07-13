#!/bin/bash
###############################################################################
# Cloud-Init Bootstrap Script for Voice2Voice GPU VM
# Installs: NVIDIA GPU Drivers, Docker, nvidia-container-toolkit, Nginx, Certbot
# OS: Ubuntu 22.04 LTS on Standard_NC4as_T4_v3
###############################################################################

set -euo pipefail
exec > >(tee /var/log/v2v-cloud-init.log) 2>&1

echo "============================================="
echo "  Voice2Voice VM Bootstrap — $(date)"
echo "============================================="

export DEBIAN_FRONTEND=noninteractive

# ─── System Update ──────────────────────────────────────────────────────────
echo "[1/7] System update..."
apt-get update -y
apt-get upgrade -y

# ─── Essential Packages ─────────────────────────────────────────────────────
echo "[2/7] Installing essentials..."
apt-get install -y \
  apt-transport-https \
  ca-certificates \
  curl \
  gnupg \
  lsb-release \
  software-properties-common \
  git \
  unzip \
  jq \
  htop \
  ffmpeg \
  build-essential \
  python3-pip \
  python3-venv

# ─── NVIDIA GPU Driver ──────────────────────────────────────────────────────
echo "[3/7] Installing NVIDIA GPU drivers..."
# Add NVIDIA package repository
curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | \
  gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg

# Install NVIDIA driver (535 — stable for T4)
apt-get install -y linux-headers-$(uname -r)
apt-get install -y nvidia-driver-535-server
echo "[3/7] NVIDIA driver installed. Will be active after reboot."

# ─── Docker Engine ───────────────────────────────────────────────────────────
echo "[4/7] Installing Docker..."
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] \
  https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  tee /etc/apt/sources.list.d/docker.list > /dev/null

apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Add admin user to docker group
usermod -aG docker v2vadmin

systemctl enable docker
systemctl start docker

# ─── NVIDIA Container Toolkit ───────────────────────────────────────────────
echo "[5/7] Installing NVIDIA Container Toolkit..."
curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | \
  gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg

curl -s -L https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list | \
  sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
  tee /etc/apt/sources.list.d/nvidia-container-toolkit.list

apt-get update -y
apt-get install -y nvidia-container-toolkit

# Configure Docker to use NVIDIA runtime
nvidia-ctk runtime configure --runtime=docker
systemctl restart docker

# ─── Nginx ──────────────────────────────────────────────────────────────────
echo "[6/7] Installing Nginx..."
apt-get install -y nginx

# Remove default site
rm -f /etc/nginx/sites-enabled/default

# Create Voice2Voice Nginx config (HTTP only — TLS added by certbot later)
cat > /etc/nginx/sites-available/v2v.conf << 'NGINX_EOF'
server {
    listen 80;
    server_name v2v.lancieretech.com;

    # Health check direct
    location /health {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    # WebSocket endpoint
    location /api/convert/ws {
        proxy_pass http://127.0.0.1:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_read_timeout 86400;
        proxy_send_timeout 86400;
        proxy_buffering off;
    }

    # All other API + frontend
    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        client_max_body_size 500M;
        proxy_read_timeout 600;
        proxy_connect_timeout 600;
    }
}
NGINX_EOF

ln -sf /etc/nginx/sites-available/v2v.conf /etc/nginx/sites-enabled/v2v.conf
nginx -t && systemctl enable nginx && systemctl restart nginx

# ─── Certbot (for Let's Encrypt TLS) ────────────────────────────────────────
echo "[7/7] Installing Certbot..."
apt-get install -y certbot python3-certbot-nginx

# ─── Create app directory ───────────────────────────────────────────────────
mkdir -p /home/v2vadmin/voice2voice
chown -R v2vadmin:v2vadmin /home/v2vadmin/voice2voice

# ─── Reboot to activate NVIDIA driver ──────────────────────────────────────
echo "============================================="
echo "  Bootstrap complete! Rebooting for NVIDIA..."
echo "============================================="
reboot
