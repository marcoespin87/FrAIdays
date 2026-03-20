# ============================================================
# Módulo Networking — Virtual Network, Subnets y NSG
# Equivalente CDK: lib/constructs/networking.ts
# ============================================================

# Virtual Network (equivalente a ec2.Vpc)
resource "azurerm_virtual_network" "ms_vnet" {
  name                = "ms-vnet"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = [var.vnet_cidr]

  tags = {
    Environment = var.environment
    Project     = var.prefix
  }
}

# Subnet 1 — para microservicios MariaDB
resource "azurerm_subnet" "ms_subnet_1" {
  name                 = "ms-subnet-1"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.ms_vnet.name
  address_prefixes     = [cidrsubnet(var.vnet_cidr, 8, 1)]

  service_endpoints = ["Microsoft.Sql"]
}

# Subnet 2 — para microservicios PostgreSQL
resource "azurerm_subnet" "ms_subnet_2" {
  name                 = "ms-subnet-2"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.ms_vnet.name
  address_prefixes     = [cidrsubnet(var.vnet_cidr, 8, 2)]

  service_endpoints = ["Microsoft.Sql"]
}

# Network Security Group — Deny All Inbound por defecto
resource "azurerm_network_security_group" "ms_nsg" {
  name                = "${var.prefix}-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name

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
    Environment = var.environment
    Project     = var.prefix
  }
}
