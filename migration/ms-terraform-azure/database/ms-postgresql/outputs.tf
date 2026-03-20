output "server_fqdn" {
  description = "FQDN del servidor PostgreSQL"
  value       = azurerm_postgresql_server.ms_postgresql.fqdn
}

output "server_id" {
  description = "ID del recurso del servidor PostgreSQL"
  value       = azurerm_postgresql_server.ms_postgresql.id
}
