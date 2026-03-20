# ms-terraform-azure

Migración de infraestructura desde **AWS CDK (TypeScript)** a **Terraform (Azure)**.

## Descripción

Este proyecto contiene la infraestructura de microservicios migrada desde el stack AWS CDK `MicroservicesStack`. Incluye:
- Red virtual con subnets aisladas y NSG
- Bases de datos MariaDB y PostgreSQL en Azure Database for MariaDB/PostgreSQL
- 3 máquinas virtuales Linux (una por microservicio)

## Estructura

```
ms-terraform-azure/
├── providers.tf              ← Proveedor azurerm
├── backend.tf                ← Backend remoto (comentado)
├── main.tf                   ← Orquestador principal
├── variables.tf              ← Variables globales
├── outputs.tf                ← Outputs principales
├── terraform.tfvars          ← Valores no sensibles
├── networking/
│   ├── main.tf               ← VNet + Subnets + NSG
│   ├── variables.tf
│   └── outputs.tf
├── database/
│   ├── ms-mariadb/
│   │   ├── main.tf           ← Servidor MariaDB
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── ms-postgresql/
│       ├── main.tf           ← Servidor PostgreSQL
│       ├── variables.tf
│       └── outputs.tf
├── compute/
│   ├── main.tf               ← NICs + VMs por microservicio
│   ├── variables.tf
│   ├── outputs.tf
│   └── user_data.tpl         ← Script de inicialización
└── environments/
    └── dev/
        └── terraform.tfvars  ← Valores específicos de dev
```

## Uso

### 1. Configurar credenciales

```powershell
# Credenciales de Azure
az login

# Variables sensibles (PowerShell)
$env:TF_VAR_mariadb_username   = "admin"
$env:TF_VAR_mariadb_password   = "TuPasswordSeguro!123"
$env:TF_VAR_postgresql_username = "postgres"
$env:TF_VAR_postgresql_password = "TuPasswordSeguro!123"
$env:TF_VAR_vm_admin_username  = "azureuser"
$env:TF_VAR_vm_admin_password  = "TuPasswordSeguro!123"
```

### 2. Inicializar y desplegar

```bash
terraform init
terraform plan -var-file="environments/dev/terraform.tfvars"
terraform apply -var-file="environments/dev/terraform.tfvars"
```

### 3. Destruir

```bash
terraform destroy -var-file="environments/dev/terraform.tfvars"
```

## Seguridad

- **Contraseñas**: Nunca en código. Usar `TF_VAR_*` o Azure Key Vault.
- **SSL**: Forzado en MariaDB y PostgreSQL (`ssl_enforcement_enabled = true`).
- **Acceso público**: Deshabilitado en ambas BDs (`public_network_access_enabled = false`).
- **NSG**: DenyAllInbound por defecto (mejora respecto al CDK original que no tenía SGs).
- **Backups**: 7 días de retención (el CDK original tenía `deleteAutomatedBackups: true`).

## Microservicios

| Microservicio      | Base de Datos | VM Size       |
|--------------------|---------------|---------------|
| gestionComercios   | MariaDB       | Standard_B1s  |
| banco              | MariaDB       | Standard_B1s  |
| procesaTransaccion | PostgreSQL    | Standard_B1s  |
