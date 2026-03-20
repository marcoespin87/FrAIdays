variable "resource_group_name" {
  description = "Nombre del Resource Group donde se crearán los recursos de red"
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

variable "vnet_cidr" {
  description = "Bloque CIDR de la Virtual Network"
  type        = string
}
