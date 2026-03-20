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
  description = "ID de la subnet donde se habilitará la VNet Rule"
  type        = string
}

variable "db_username" {
  description = "Usuario administrador de PostgreSQL"
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "Contraseña del administrador de PostgreSQL"
  type        = string
  sensitive   = true
}

variable "sku_name" {
  description = "SKU del servidor PostgreSQL"
  type        = string
  default     = "GP_Gen5_2"
}
