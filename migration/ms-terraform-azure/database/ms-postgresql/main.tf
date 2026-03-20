# ==============================================================================
# Database: PostgreSQL
# Equivalente CDK: lib/constructs/postgresql.ts
#
# Correcciones de seguridad aplicadas vs CDK original:
#   1. CDK: SecretValue.unsafePlainText("password123") → variables sensitive=true
#   2. CDK: sin SSL → ssl_enforcement_enabled = true
#   3. CDK: deleteAutomatedBackups: true → backup_retention_days = 7
#   4. CDK: publiclyAccessible: false (ok) → public_network_access_enabled = false
#   5. CDK: removalPolicy: DESTROY → documentado (no prevent_destroy en dev)
# ==============================================================================

# Servidor PostgreSQL (equivalente a rds.DatabaseInstance con engine postgres)
resource "azurerm_postgresql_server" "ms_postgresql" {
  name                = "ms-postgresql-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location

  administrator_login          = var.db_username
  administrator_login_password = var.db_password

  sku_name   = var.sku_name
  version    = "14"
  storage_mb = 20480

  # CORRECCIÓN 2: CDK no tenía cifrado en tránsito
  ssl_enforcement_enabled          = true
  ssl_minimal_tls_version_enforced = "TLS1_2"

  # CORRECCIÓN 4: CDK tenía publiclyAccessible: false (ok, se mantiene)
  public_network_access_enabled = false

  # CORRECCIÓN 3: CDK tenía deleteAutomatedBackups: true (sin retención)
  backup_retention_days        = 7
  geo_redundant_backup_enabled = false

  # CORRECCIÓN 5: En dev no se usa prevent_destroy, pero se documenta
  # lifecycle { prevent_destroy = true } # Activar en producción

  tags = {
    Name        = "ms-postgresql"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Virtual Network Rule — acceso desde la subnet (equivalente a VPC subnet group en RDS)
resource "azurerm_postgresql_virtual_network_rule" "ms_postgresql_vnet_rule" {
  name                                 = "ms-postgresql-vnet-rule"
  resource_group_name                  = var.resource_group_name
  server_name                          = azurerm_postgresql_server.ms_postgresql.name
  subnet_id                            = var.subnet_id
  ignore_missing_vnet_service_endpoint = false
}

# Configuración: client_encoding = UTF8 (equivalente a parameterGroup CDK)
resource "azurerm_postgresql_configuration" "client_encoding" {
  name                = "client_encoding"
  resource_group_name = var.resource_group_name
  server_name         = azurerm_postgresql_server.ms_postgresql.name
  value               = "UTF8"
}
