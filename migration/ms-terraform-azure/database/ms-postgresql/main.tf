# ============================================================
# Módulo PostgreSQL — Azure Database for PostgreSQL
# Equivalente CDK: lib/constructs/postgresql.ts  →  AWS::RDS::DBInstance (PostgreSQL)
# ============================================================

resource "azurerm_postgresql_server" "ms_postgresql" {
  name                = "ms-postgresql"
  location            = var.location
  resource_group_name = var.resource_group_name

  administrator_login          = var.db_username
  administrator_login_password = var.db_password

  sku_name   = var.sku_name
  version    = "14"
  storage_mb = 20480

  ssl_enforcement_enabled          = true
  ssl_minimal_tls_version_enforced = "TLS1_2"
  public_network_access_enabled    = false
  backup_retention_days            = 7

  tags = {
    Environment = var.environment
    Project     = var.prefix
  }
}

# VNet Rule (equivalente a rds.SubnetGroup + Security Group en AWS)
resource "azurerm_postgresql_virtual_network_rule" "ms_postgresql_vnet_rule" {
  name                = "${var.prefix}-postgresql-vnet-rule"
  resource_group_name = var.resource_group_name
  server_name         = azurerm_postgresql_server.ms_postgresql.name
  subnet_id           = var.subnet_id
}

# Parámetro client_encoding (equivalente a rds.ParameterGroup)
resource "azurerm_postgresql_configuration" "client_encoding" {
  name                = "client_encoding"
  resource_group_name = var.resource_group_name
  server_name         = azurerm_postgresql_server.ms_postgresql.name
  value               = "UTF8"
}
