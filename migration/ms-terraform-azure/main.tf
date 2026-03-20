# ============================================================
# Orquestador Principal — ms-terraform-azure
# ============================================================

# Resource Group
resource "azurerm_resource_group" "ms_rg" {
  name     = "${var.prefix}-${var.environment}-rg"
  location = var.location

  tags = {
    Environment = var.environment
    Project     = var.prefix
  }
}

# Módulo Networking
module "networking" {
  source = "./networking"

  resource_group_name = azurerm_resource_group.ms_rg.name
  location            = var.location
  prefix              = var.prefix
  environment         = var.environment
  vnet_cidr           = var.vnet_cidr
}

# Módulo Base de Datos MariaDB
module "mariadb" {
  source = "./database/ms-mariadb"

  resource_group_name = azurerm_resource_group.ms_rg.name
  location            = var.location
  prefix              = var.prefix
  environment         = var.environment
  subnet_id           = module.networking.subnet_ids[0]
  db_username         = var.mariadb_username
  db_password         = var.mariadb_password
  sku_name            = var.db_sku
}

# Módulo Base de Datos PostgreSQL
module "postgresql" {
  source = "./database/ms-postgresql"

  resource_group_name = azurerm_resource_group.ms_rg.name
  location            = var.location
  prefix              = var.prefix
  environment         = var.environment
  subnet_id           = module.networking.subnet_ids[1]
  db_username         = var.postgresql_username
  db_password         = var.postgresql_password
  sku_name            = var.db_sku
}

# Módulo Cómputo (VMs para microservicios)
module "compute" {
  source = "./compute"

  resource_group_name = azurerm_resource_group.ms_rg.name
  location            = var.location
  prefix              = var.prefix
  environment         = var.environment
  subnet_id           = module.networking.subnet_ids[0]
  vm_size             = var.vm_size
  admin_username      = var.vm_admin_username
  admin_password      = var.vm_admin_password
  microservices       = var.microservices
  mariadb_host        = module.mariadb.server_fqdn
  mariadb_port        = "3306"
  mariadb_username    = var.mariadb_username
  postgresql_host     = module.postgresql.server_fqdn
  postgresql_port     = "5432"
  postgresql_username = var.postgresql_username
}
