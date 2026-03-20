variable "resource_group_name" {
  description = "Nombre del Resource Group"
  type        = string
}

variable "location" {
  description = "Región de Azure"
  type        = string
}

variable "prefix" {
  description = "Prefijo del proyecto"
  type        = string
}

variable "environment" {
  description = "Entorno de despliegue"
  type        = string
}

variable "subnet_id" {
  description = "ID de la subnet donde se despliegan las VMs"
  type        = string
}

variable "vm_size" {
  description = "Tamaño de las VMs"
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Usuario administrador de las VMs"
  type        = string
  sensitive   = true
}

variable "admin_password" {
  description = "Contraseña del administrador de las VMs"
  type        = string
  sensitive   = true
}

variable "microservices" {
  description = "Lista de microservicios (name, db_type)"
  type = list(object({
    name    = string
    db_type = string
  }))
}

variable "mariadb_host" {
  description = "FQDN del servidor MariaDB"
  type        = string
}

variable "mariadb_port" {
  description = "Puerto de MariaDB"
  type        = string
  default     = "3306"
}

variable "mariadb_username" {
  description = "Usuario de MariaDB"
  type        = string
  sensitive   = true
}

variable "postgresql_host" {
  description = "FQDN del servidor PostgreSQL"
  type        = string
}

variable "postgresql_port" {
  description = "Puerto de PostgreSQL"
  type        = string
  default     = "5432"
}

variable "postgresql_username" {
  description = "Usuario de PostgreSQL"
  type        = string
  sensitive   = true
}
