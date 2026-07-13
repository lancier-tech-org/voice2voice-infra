###############################################################################
# Outputs — Production
###############################################################################

output "resource_group_name" {
  value = module.resource_group.name
}

output "vm_name" {
  value = module.gpu_vm.vm_name
}

output "vm_public_ip" {
  description = "Public IP — use this for GoDaddy A record"
  value       = module.network.public_ip_address
}

output "vm_private_ip" {
  value = module.gpu_vm.private_ip
}

output "admin_username" {
  value = module.gpu_vm.admin_username
}

output "ssh_command" {
  description = "SSH into the VM"
  value       = "ssh ${module.gpu_vm.admin_username}@${module.network.public_ip_address}"
}

output "godaddy_dns_instruction" {
  description = "Add this A record in GoDaddy DNS for lancieretech.com"
  value       = "A record: Name=v2v, Value=${module.network.public_ip_address}, TTL=600"
}
