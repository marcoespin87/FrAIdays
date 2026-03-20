# ============================================================
# Módulo Compute — VMs para Microservicios
# Equivalente CDK: lib/constructs/microservice.ts  →  AWS::EC2::Instance
# ============================================================

locals {
  # Determina el host y puerto de BD según el tipo de microservicio
  db_config = {
    for ms in var.microservices : ms.name => {
      db_host     = ms.db_type == "mariadb" ? var.mariadb_host : var.postgresql_host
      db_port     = ms.db_type == "mariadb" ? var.mariadb_port : var.postgresql_port
      db_username = ms.db_type == "mariadb" ? var.mariadb_username : var.postgresql_username
    }
  }
}

# Network Interface — Azure requiere NIC explícita (diferencia con AWS)
resource "azurerm_network_interface" "ms_nic" {
  count               = length(var.microservices)
  name                = "${var.microservices[count.index].name}-nic"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }

  tags = {
    Environment = var.environment
    Project     = var.prefix
  }
}

# Linux Virtual Machine — equivalente a ec2.CfnInstance
resource "azurerm_linux_virtual_machine" "ms_vm" {
  count               = length(var.microservices)
  name                = "${var.microservices[count.index].name}-vm"
  location            = var.location
  resource_group_name = var.resource_group_name
  size                = var.vm_size

  admin_username = var.admin_username
  admin_password = var.admin_password

  # Deshabilitar autenticación SSH por clave para simplificar demo
  # En producción usar admin_ssh_key y disable_password_authentication = true
  disable_password_authentication = false

  network_interface_ids = [
    azurerm_network_interface.ms_nic[count.index].id
  ]

  # Imagen Ubuntu 18.04 LTS — equivalente a AMI en AWS
  source_image_reference {
    publisher = "Canonical"
    offer     = "UbuntuServer"
    sku       = "18.04-LTS"
    version   = "latest"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  # user_data / custom_data — equivalente a userData (base64) en CDK
  # Se usa templatefile() para inyectar variables de entorno de BD
  custom_data = base64encode(templatefile("${path.module}/user_data.tpl", {
    service_name = var.microservices[count.index].name
    db_host      = local.db_config[var.microservices[count.index].name].db_host
    db_port      = local.db_config[var.microservices[count.index].name].db_port
    db_username  = local.db_config[var.microservices[count.index].name].db_username
  }))

  tags = {
    Environment  = var.environment
    Project      = var.prefix
    Microservice = var.microservices[count.index].name
  }
}
