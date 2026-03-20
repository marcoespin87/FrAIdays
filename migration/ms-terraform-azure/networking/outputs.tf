output "vnet_id" {
  description = "ID de la Virtual Network"
  value       = azurerm_virtual_network.ms_vnet.id
}

output "subnet_ids" {
  description = "Lista de IDs de subnets [subnet-1, subnet-2]"
  value       = [azurerm_subnet.ms_subnet_1.id, azurerm_subnet.ms_subnet_2.id]
}

output "nsg_id" {
  description = "ID del Network Security Group"
  value       = azurerm_network_security_group.ms_nsg.id
}
