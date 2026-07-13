###############################################################################
# Production Values
###############################################################################

subscription_id = "38bb1787-704a-4783-831e-c77b75d7daba"
location        = "centralindia"

# Network
vnet_cidr     = "10.2.0.0/16"
subnet_cidr   = "10.2.1.0/24"
admin_ip_cidr = "*" # Restrict to your IP in production: "YOUR_IP/32"

# GPU VM
vm_size         = "Standard_NC4as_T4_v3"
os_disk_size_gb = 128
admin_username  = "v2vadmin"

# IMPORTANT: Replace with your actual SSH public key
# Generate one with: ssh-keygen -t rsa -b 4096 -f ~/.ssh/v2v-azure
admin_ssh_public_key = "REPLACE_WITH_YOUR_SSH_PUBLIC_KEY"

# Auto-shutdown at 11 PM IST daily (cost protection)
auto_shutdown_time = "2300"
