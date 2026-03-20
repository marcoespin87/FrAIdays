output "resource_group_name" {
  description = "Nombre del Resource Group del proyecto"
  value       = azurerm_resource_group.ms_rg.name
}

output "vnet_id" {
  description = "ID de la Virtual Network"
  value       = module.networking.vnet_id
}

output "mariadb_fqdn" {
  description = "FQDN del servidor MariaDB"
  value       = module.mariadb.server_fqdn
}

output "postgresql_fqdn" {
  description = "FQDN del servidor PostgreSQL"
  value       = module.postgresql.server_fqdn
}

output "vm_ids" {
  description = "IDs de las máquinas virtuales de microservicios"
  value       = module.compute.vm_ids
}

output "vm_private_ips" {
  description = "IPs privadas de las VMs de microservicios"
  value       = module.compute.vm_private_ips
}
