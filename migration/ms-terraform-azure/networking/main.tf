# ==============================================================================
# Networking — Virtual Network, Subnets, NSG
# Equivalente CDK: lib/constructs/networking.ts
#
# Mejoras respecto al CDK:
#   - CDK: VPC PRIVATE_ISOLATED sin Security Groups
#   - Terraform: NSG con regla DenyAllInbound (corrección de seguridad)
# ==============================================================================

# Virtual Network (equivalente a ec2.Vpc)
resource "azurerm_virtual_network" "ms_vnet" {
  name                = "${var.prefix}-vnet-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  address_space       = [var.vnet_cidr]

  tags = {
    Name        = "${var.prefix}-vnet"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Subnet 1 — para gestionComercios y banco (MariaDB)
resource "azurerm_subnet" "ms_subnet_1" {
  name                 = "${var.prefix}-subnet-1"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.ms_vnet.name
  address_prefixes     = ["10.0.1.0/24"]

  service_endpoints = ["Microsoft.Sql"]
}

# Subnet 2 — para procesaTransaccion (PostgreSQL)
resource "azurerm_subnet" "ms_subnet_2" {
  name                 = "${var.prefix}-subnet-2"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.ms_vnet.name
  address_prefixes     = ["10.0.2.0/24"]

  service_endpoints = ["Microsoft.Sql"]
}

# Network Security Group — CORRECCIÓN: CDK no tenía SGs definidos
# Se agrega DenyAllInbound como postura de mínimo privilegio
resource "azurerm_network_security_group" "ms_nsg" {
  name                = "${var.prefix}-nsg-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location

  security_rule {
    name                       = "DenyAllInbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = {
    Name        = "${var.prefix}-nsg"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Asociar NSG a Subnet 1
resource "azurerm_subnet_network_security_group_association" "ms_nsg_subnet_1" {
  subnet_id                 = azurerm_subnet.ms_subnet_1.id
  network_security_group_id = azurerm_network_security_group.ms_nsg.id
}

# Asociar NSG a Subnet 2
resource "azurerm_subnet_network_security_group_association" "ms_nsg_subnet_2" {
  subnet_id                 = azurerm_subnet.ms_subnet_2.id
  network_security_group_id = azurerm_network_security_group.ms_nsg.id
}
