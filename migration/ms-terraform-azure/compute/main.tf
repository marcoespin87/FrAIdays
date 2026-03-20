# ==============================================================================
# Compute: Network Interfaces + Linux Virtual Machines
# Equivalente CDK: lib/constructs/microservice.ts
#
# Mejoras respecto al CDK original:
#   - CDK: ec2.CfnInstance (nivel L1/CloudFormation directo)
#   - Terraform: azurerm_linux_virtual_machine (recurso nativo de nivel alto)
#   - CDK hardcodeaba DB_PASSWORD en user_data (texto plano expuesto)
#   - Terraform: templatefile() sin contraseñas en user_data
# ==============================================================================

locals {
  # Determinar host/port/username por tipo de BD de cada microservicio
  ms_db_config = {
    for ms in var.microservices :
    ms.name => {
      db_host     = ms.db_type == "mariadb" ? var.mariadb_host : var.postgresql_host
      db_port     = ms.db_type == "mariadb" ? var.mariadb_port : var.postgresql_port
      db_username = ms.db_type == "mariadb" ? var.mariadb_username : var.postgresql_username
    }
  }
}

# Network Interface por microservicio (requerido en Azure, a diferencia de AWS)
resource "azurerm_network_interface" "ms_nic" {
  count               = length(var.microservices)
  name                = "${var.microservices[count.index].name}-nic-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }

  tags = {
    Name        = "${var.microservices[count.index].name}-nic"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Linux Virtual Machine por microservicio
# Equivalente a ec2.CfnInstance en CDK (pero usando recurso nativo de Azure)
resource "azurerm_linux_virtual_machine" "ms_vm" {
  count               = length(var.microservices)
  name                = "${var.microservices[count.index].name}-vm-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  size                = var.vm_size

  admin_username = var.admin_username
  admin_password = var.admin_password

  # Deshabilitar autenticación con clave SSH para usar password (simplificado)
  disable_password_authentication = false

  network_interface_ids = [
    azurerm_network_interface.ms_nic[count.index].id,
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  # Equivalente al AMI ID de Ubuntu en AWS (ami-0fb653ca2d3203ac1)
  source_image_reference {
    publisher = "Canonical"
    offer     = "UbuntuServer"
    sku       = "18.04-LTS"
    version   = "latest"
  }

  # CORRECCIÓN 8: templatefile sin passwords (CDK exponía DB_PASSWORD en base64)
  custom_data = base64encode(templatefile("${path.module}/user_data.tpl", {
    service_name = var.microservices[count.index].name
    db_host      = local.ms_db_config[var.microservices[count.index].name].db_host
    db_port      = local.ms_db_config[var.microservices[count.index].name].db_port
    db_username  = local.ms_db_config[var.microservices[count.index].name].db_username
  }))

  tags = {
    Name        = "${var.microservices[count.index].name}-vm"
    Environment = var.environment
    Service     = var.microservices[count.index].name
    DbType      = var.microservices[count.index].db_type
    ManagedBy   = "Terraform"
  }
}
