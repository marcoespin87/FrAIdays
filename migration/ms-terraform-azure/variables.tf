# ============================================================
# Variables Globales — ms-terraform-azure
# ============================================================

variable "prefix" {
  description = "Prefijo del proyecto para nomenclatura de recursos"
  type        = string
  default     = "ms"
}

variable "environment" {
  description = "Entorno de despliegue (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Región de Azure"
  type        = string
  default     = "East US 2"
}

variable "vnet_cidr" {
  description = "Bloque CIDR de la red virtual"
  type        = string
  default     = "10.0.0.0/16"
}

# --- Base de Datos: MariaDB ---

variable "mariadb_username" {
  description = "Usuario administrador de MariaDB"
  type        = string
  sensitive   = true
}

variable "mariadb_password" {
  description = "Contraseña del administrador de MariaDB"
  type        = string
  sensitive   = true
}

# --- Base de Datos: PostgreSQL ---

variable "postgresql_username" {
  description = "Usuario administrador de PostgreSQL"
  type        = string
  sensitive   = true
}

variable "postgresql_password" {
  description = "Contraseña del administrador de PostgreSQL"
  type        = string
  sensitive   = true
}

# --- SKU / Tamaños ---

variable "db_sku" {
  description = "SKU de las bases de datos gestionadas"
  type        = string
  default     = "GP_Gen5_2"
}

variable "vm_size" {
  description = "Tamaño de las máquinas virtuales"
  type        = string
  default     = "Standard_B1s"
}

# --- Cómputo: credenciales VM ---

variable "vm_admin_username" {
  description = "Usuario administrador de las VMs"
  type        = string
  sensitive   = true
}

variable "vm_admin_password" {
  description = "Contraseña del administrador de las VMs"
  type        = string
  sensitive   = true
}

# --- Microservicios ---

variable "microservices" {
  description = "Lista de microservicios con su tipo de base de datos"
  type = list(object({
    name    = string
    db_type = string
  }))
  default = [
    { name = "gestionComercios", db_type = "mariadb" },
    { name = "banco",            db_type = "mariadb" },
    { name = "procesaTransaccion", db_type = "postgresql" }
  ]
}
