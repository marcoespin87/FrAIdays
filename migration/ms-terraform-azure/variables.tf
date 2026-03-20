# ==============================================================================
# Variables globales del proyecto ms-terraform-azure
# Migración desde AWS CDK → Terraform Azure
# ==============================================================================

variable "prefix" {
  description = "Prefijo global del proyecto"
  type        = string
  default     = "ms"
}

variable "environment" {
  description = "Entorno de despliegue (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Región de Azure donde se despliegan los recursos"
  type        = string
  default     = "East US 2"
}

variable "vnet_cidr" {
  description = "Bloque CIDR para la Virtual Network"
  type        = string
  default     = "10.0.0.0/16"
}

# --- Base de Datos ---

variable "mariadb_username" {
  description = "Usuario administrador de MariaDB (sensible - no usar default)"
  type        = string
  sensitive   = true
}

variable "mariadb_password" {
  description = "Contraseña de MariaDB (sensible - no usar default)"
  type        = string
  sensitive   = true
}

variable "postgresql_username" {
  description = "Usuario administrador de PostgreSQL (sensible - no usar default)"
  type        = string
  sensitive   = true
}

variable "postgresql_password" {
  description = "Contraseña de PostgreSQL (sensible - no usar default)"
  type        = string
  sensitive   = true
}

variable "db_sku" {
  description = "SKU para las instancias de base de datos (General Purpose, Gen5, 2 vCores)"
  type        = string
  default     = "GP_Gen5_2"
}

# --- Cómputo ---

variable "vm_size" {
  description = "Tamaño de las VMs Azure (equivalente a t2.micro en AWS)"
  type        = string
  default     = "Standard_B1s"
}

variable "vm_admin_username" {
  description = "Usuario administrador de las VMs (sensible - no usar default)"
  type        = string
  sensitive   = true
}

variable "vm_admin_password" {
  description = "Contraseña administrador de las VMs (sensible - no usar default)"
  type        = string
  sensitive   = true
}

# --- Microservicios ---

variable "microservices" {
  description = "Lista de microservicios a desplegar con su tipo de base de datos"
  type = list(object({
    name    = string
    db_type = string
  }))
  default = [
    { name = "gestionComercios", db_type = "mariadb" },
    { name = "banco",            db_type = "mariadb" },
    { name = "procesaTransaccion", db_type = "postgresql" },
  ]
}
