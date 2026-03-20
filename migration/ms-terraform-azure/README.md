# ms-terraform-azure

Proyecto Terraform para Microsoft Azure — migración desde AWS CDK (TypeScript).

## Descripción

Este proyecto provisiona la infraestructura necesaria para desplegar tres microservicios
(`gestionComercios`, `banco`, `procesaTransaccion`) en Azure, incluyendo red virtual,
bases de datos gestionadas (MariaDB y PostgreSQL) y máquinas virtuales Linux.

**Origen:** AWS CDK (TypeScript)  
**Destino:** Terraform (Azure)  
**Analista:** IaC Migration Reviewer

---

## Estructura del Proyecto

```
ms-terraform-azure/
├── providers.tf              # Configuración del provider azurerm
├── backend.tf                # Backend remoto (comentado por defecto)
├── main.tf                   # Orquestador principal de módulos
├── variables.tf              # Variables globales del proyecto
├── outputs.tf                # Outputs del proyecto
├── terraform.tfvars          # Valores no sensibles
├── .gitignore
├── networking/
│   ├── main.tf               # VNet, Subnets, NSG
│   ├── variables.tf
│   └── outputs.tf
├── database/
│   ├── ms-mariadb/
│   │   ├── main.tf           # Servidor MariaDB + VNet Rule + Configuraciones
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── ms-postgresql/
│       ├── main.tf           # Servidor PostgreSQL + VNet Rule + Configuraciones
│       ├── variables.tf
│       └── outputs.tf
├── compute/
│   ├── main.tf               # NICs + VMs Linux (count sobre microservices)
│   ├── variables.tf
│   ├── outputs.tf
│   └── user_data.tpl         # Script de inicialización (templatefile)
└── environments/
    └── dev/
        └── terraform.tfvars  # Valores específicos del entorno dev
```

---

## Prerrequisitos

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.5.0
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli)
- Cuenta de Azure con permisos para crear recursos

---

## Uso

### 1. Autenticarse en Azure

```bash
az login
az account set --subscription "<SUBSCRIPTION_ID>"
```

### 2. Configurar secretos (variables sensibles)

**PowerShell (Windows):**
```powershell
$env:TF_VAR_mariadb_username    = "msadmin"
$env:TF_VAR_mariadb_password    = "<secure-password>"
$env:TF_VAR_postgresql_username = "msadmin"
$env:TF_VAR_postgresql_password = "<secure-password>"
$env:TF_VAR_vm_admin_username   = "azureuser"
$env:TF_VAR_vm_admin_password   = "<secure-password>"
```

**Bash (Linux/macOS):**
```bash
export TF_VAR_mariadb_username="msadmin"
export TF_VAR_mariadb_password="<secure-password>"
export TF_VAR_postgresql_username="msadmin"
export TF_VAR_postgresql_password="<secure-password>"
export TF_VAR_vm_admin_username="azureuser"
export TF_VAR_vm_admin_password="<secure-password>"
```

### 3. Inicializar Terraform

```bash
terraform init
```

### 4. Planificar cambios

```bash
terraform plan -var-file="environments/dev/terraform.tfvars"
```

### 5. Aplicar cambios

```bash
terraform apply -var-file="environments/dev/terraform.tfvars"
```

### 6. Destruir recursos

```bash
terraform destroy -var-file="environments/dev/terraform.tfvars"
```

---

## Backend Remoto (Producción)

Para almacenar el estado de Terraform en Azure Storage, descomenta el bloque `backend "azurerm"` en `backend.tf` y crea el storage account:

```bash
az group create --name ms-tfstate-rg --location "East US 2"
az storage account create --name mstfstate --resource-group ms-tfstate-rg --sku Standard_LRS
az storage container create --name tfstate --account-name mstfstate
```

Luego ejecuta `terraform init` nuevamente para migrar el estado.

---

## Gestión de Secretos

- **Desarrollo:** Variables de entorno `TF_VAR_*` (ver sección 2)
- **Producción:** [Azure Key Vault](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault_secret) con el data source `azurerm_key_vault_secret`

> ⚠️ **NUNCA** incluyas contraseñas o credenciales en archivos `.tfvars` versionados en Git.

---

## Microservicios

| Nombre | Base de Datos | VM Size |
|--------|--------------|---------|
| `gestionComercios` | MariaDB 10.6 | Standard_B1s |
| `banco` | MariaDB 10.6 | Standard_B1s |
| `procesaTransaccion` | PostgreSQL 14 | Standard_B1s |

---

## Mapeo AWS CDK → Azure

| Recurso AWS CDK | Recurso Terraform Azure |
|----------------|------------------------|
| `ec2.Vpc` | `azurerm_virtual_network` |
| `ec2.Subnet` | `azurerm_subnet` |
| `rds.DatabaseInstance` (MariaDB) | `azurerm_mariadb_server` |
| `rds.DatabaseInstance` (PostgreSQL) | `azurerm_postgresql_server` |
| `ec2.CfnInstance` | `azurerm_linux_virtual_machine` |
| CloudFormation Stack | Terraform Root Module + Child Modules |
