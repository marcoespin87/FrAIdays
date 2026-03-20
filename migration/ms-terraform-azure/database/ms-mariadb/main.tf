# ============================================================
# Módulo MariaDB — Azure Database for MariaDB
# Equivalente CDK: lib/constructs/mariadb.ts  →  AWS::RDS::DBInstance (MariaDB)
# ============================================================

resource "azurerm_mariadb_server" "ms_mariadb" {
  name                = "ms-mariadb"
  location            = var.location
  resource_group_name = var.resource_group_name

  administrator_login          = var.db_username
  administrator_login_password = var.db_password

  sku_name   = var.sku_name
  version    = "10.6"
  storage_mb = 20480

  ssl_enforcement_enabled       = true
  public_network_access_enabled = false
  backup_retention_days         = 7

  tags = {
    Environment = var.environment
    Project     = var.prefix
  }
}

# VNet Rule (equivalente a rds.SubnetGroup + Security Group en AWS)
resource "azurerm_mariadb_virtual_network_rule" "ms_mariadb_vnet_rule" {
  name                = "${var.prefix}-mariadb-vnet-rule"
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mariadb_server.ms_mariadb.name
  subnet_id           = var.subnet_id
}

# Parámetro character_set_server (equivalente a rds.ParameterGroup)
resource "azurerm_mariadb_configuration" "charset_server" {
  name                = "character_set_server"
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mariadb_server.ms_mariadb.name
  value               = "utf8"
}

# Parámetro character_set_client
resource "azurerm_mariadb_configuration" "charset_client" {
  name                = "character_set_client"
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mariadb_server.ms_mariadb.name
  value               = "utf8"
}
