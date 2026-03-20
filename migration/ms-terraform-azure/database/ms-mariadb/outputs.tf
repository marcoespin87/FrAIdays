output "server_fqdn" {
  description = "FQDN del servidor MariaDB"
  value       = azurerm_mariadb_server.ms_mariadb.fqdn
}

output "server_id" {
  description = "ID del recurso del servidor MariaDB"
  value       = azurerm_mariadb_server.ms_mariadb.id
}
