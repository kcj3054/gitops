output "resource_group" {
  value = azurerm_resource_group.this.name
}

output "vm_private_ip" {
  value = one(azurerm_network_interface.vm[*].private_ip_address)
}

output "vm_public_ip" {
  value = one(azurerm_public_ip.vm[*].ip_address)
}
