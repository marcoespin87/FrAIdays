# ==============================================================================
# Database: MariaDB
# Equivalente CDK: lib/constructs/mariadb.ts
#
# Correcciones de seguridad aplicadas vs CDK original:
#   1. CDK: SecretValue.unsafePlainText("password123") → variables sensitive=true
#   2. CDK: sin SSL → ssl_enforcement_enabled = true
#   3. CDK: deleteAutomatedBackups: true → backup_retention_days = 7
#   4. CDK: publiclyAccessible: false (ok) → public_network_access_enabled = false
#   5. CDK: removalPolicy: DESTROY → documentado (no prevent_destroy en dev)
# ==============================================================================

# Servidor MariaDB (equivalente a rds.DatabaseInstance con engine mariaDb)
resource "azurerm_mariadb_server" "ms_mariadb" {
  name                = "ms-mariadb-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location

  administrator_login          = var.db_username
  administrator_login_password = var.db_password

  sku_name   = var.sku_name
  version    = "10.6"
  storage_mb = 20480

  # CORRECCIÓN 2: CDK no tenía cifrado en tránsito
  ssl_enforcement_enabled           = true
  ssl_minimal_tls_version_enforced  = "TLS1_2"

  # CORRECCIÓN 4: CDK tenía publiclyAccessible: false (ok, se mantiene)
  public_network_access_enabled = false

  # CORRECCIÓN 3: CDK tenía deleteAutomatedBackups: true (sin retención)
  backup_retention_days        = 7
  geo_redundant_backup_enabled = false

  # CORRECCIÓN 5: En dev no se usa prevent_destroy, pero se documenta
  # lifecycle { prevent_destroy = true } # Activar en producción

  tags = {
    Name        = "ms-mariadb"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Virtual Network Rule — acceso desde la subnet (equivalente a VPC subnet group en RDS)
resource "azurerm_mariadb_virtual_network_rule" "ms_mariadb_vnet_rule" {
  name                = "ms-mariadb-vnet-rule"
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mariadb_server.ms_mariadb.name
  subnet_id           = var.subnet_id
}

# Configuración: character_set_server = utf8 (equivalente a parameterGroup CDK)
resource "azurerm_mariadb_configuration" "character_set_server" {
  name                = "character_set_server"
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mariadb_server.ms_mariadb.name
  value               = "utf8"
}

# Configuración: character_set_client = utf8
resource "azurerm_mariadb_configuration" "character_set_client" {
  name                = "character_set_client"
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mariadb_server.ms_mariadb.name
  value               = "utf8"
}
