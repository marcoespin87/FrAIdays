# Mapeo de Recursos: AWS CDK → Terraform Azure

Referencia completa de equivalencias entre recursos AWS (usados via CDK) y recursos Terraform para Azure.
Usar como guía durante la Fase 3 (generación de código Terraform).

## Variables de Nomenclatura

Todos los recursos en Azure siguen el patrón: `{PROJECT_PREFIX}-{recurso}-{ENVIRONMENT}`

```
PROJECT_PREFIX = ms
ENVIRONMENT    = dev
```

## Tabla de Mapeo Completo

### Networking

| Recurso AWS CDK | Recurso CloudFormation | Recurso Terraform Azure | Notas de Migración |
|-----------------|----------------------|-------------------------|-------------------|
| `ec2.Vpc` | `AWS::EC2::VPC` | `azurerm_virtual_network` | `cidrBlock` → `address_space` (lista) |
| `ec2.Subnet` (PRIVATE_ISOLATED) | `AWS::EC2::Subnet` | `azurerm_subnet` | En Azure se definen dentro de la VNet. Agregar `service_endpoints = ["Microsoft.Sql"]` para acceso a BD |
| N/A (no definido en CDK) | N/A | `azurerm_network_security_group` | **Corrección**: el CDK original no define Security Groups. En Azure se crea NSG con deny-all por defecto |
| `cdk.Tags.of()` | Tags en recurso | Bloque `tags {}` | Mapeo directo. Mantener tags Environment y Project |

### Bases de Datos

| Recurso AWS CDK | Recurso CloudFormation | Recurso Terraform Azure | Notas de Migración |
|-----------------|----------------------|-------------------------|-------------------|
| `rds.DatabaseInstance` (MariaDB) | `AWS::RDS::DBInstance` | `azurerm_mariadb_server` | Engine version: `10.6` → `version = "10.6"` |
| `rds.DatabaseInstance` (PostgreSQL) | `AWS::RDS::DBInstance` | `azurerm_postgresql_server` | Engine version: `14.17` → `version = "14"` (Azure usa major only) |
| `rds.SubnetGroup` | `AWS::RDS::DBSubnetGroup` | `azurerm_*_virtual_network_rule` | Modelo diferente: AWS usa subnet groups, Azure usa VNet rules |
| `rds.ParameterGroup` | `AWS::RDS::DBParameterGroup` | `azurerm_*_configuration` | Un recurso Terraform por cada parámetro individual |
| `rds.Credentials.fromPassword()` | N/A | `administrator_login` + `administrator_login_password` | **Corrección**: el CDK usa `unsafePlainText`. En Terraform usar `sensitive = true` |

### Cómputo

| Recurso AWS CDK | Recurso CloudFormation | Recurso Terraform Azure | Notas de Migración |
|-----------------|----------------------|-------------------------|-------------------|
| `ec2.CfnInstance` | `AWS::EC2::Instance` | `azurerm_linux_virtual_machine` | CDK usa L1 (CfnInstance). En Terraform se usa recurso nativo, que es mejor |
| N/A (inline en CfnInstance) | N/A | `azurerm_network_interface` | **Nuevo**: Azure requiere NIC como recurso separado |
| `userData` (base64) | UserData | `custom_data` + `templatefile()` | `Fn.base64()` → `base64encode()`. Usar `templatefile` para variables |
| AMI ID (`ami-*`) | ImageId | `source_image_reference {}` | AMI no aplica. Usar publisher/offer/sku de Azure Marketplace |

### Equivalencia de Tamaños

| AWS Instance Type | Azure VM Size | vCPUs | RAM | Notas |
|-------------------|---------------|-------|-----|-------|
| `t2.micro` | `Standard_B1s` | 1 | 1 GB | Equivalente económico. B-series = burstable como T-series |
| `t2.small` | `Standard_B1ms` | 1 | 2 GB | |
| `t2.medium` | `Standard_B2s` | 2 | 4 GB | |
| `t3.small` (DB) | `GP_Gen5_2` (SKU) | 2 | 10 GB | SKU de BD gestionada, no VM |

### Equivalencia de Almacenamiento

| AWS Storage | Azure Storage | Notas |
|-------------|--------------|-------|
| `gp2` (SSD general) | `Standard_LRS` | LRS = Locally Redundant. Para producción usar `Premium_LRS` |
| `gp3` (SSD optimizado) | `Premium_LRS` | Premium SSD equivalente |
| RDS 20 GB | `storage_mb = 20480` | Azure DB usa MB, no GB |

## Diferencias Arquitectónicas Clave

### 1. Resource Group (sin equivalente en AWS)
Azure requiere un `azurerm_resource_group` como contenedor de todos los recursos.
AWS no tiene este concepto; los recursos se agrupan por Stack/Tags.

```hcl
resource "azurerm_resource_group" "ms_rg" {
  name     = "ms-dev-rg"
  location = "East US 2"
}
```

### 2. Subnets como sub-recurso
En AWS, las subnets son recursos independientes con su propio CIDR.
En Azure, las subnets se definen dentro de la VNet y usan `address_prefixes`.

```hcl
# AWS CDK: subnet separada con cidrMask
# Azure: subnet referencia la VNet
resource "azurerm_subnet" "ms-subnet_1" {
  virtual_network_name = azurerm_virtual_network.ms-vnet.name
  address_prefixes     = [cidrsubnet("10.0.0.0/16", 8, 1)]
}
```

### 3. Network Interface explícita
AWS EC2 puede tener NIC implícita. Azure siempre requiere `azurerm_network_interface` como recurso separado.

### 4. Modelo de seguridad de BD
- AWS: `rds.SubnetGroup` + Security Group con ingress rules
- Azure: `virtual_network_rule` + `ssl_enforcement_enabled` + `public_network_access_enabled = false`

### 5. Parámetros de BD individuales
- AWS CDK: `rds.ParameterGroup` con objeto `parameters: { key: value }`
- Azure: Un recurso `azurerm_*_configuration` por cada parámetro

```hcl
# Cada parámetro es un recurso independiente
resource "azurerm_mariadb_configuration" "charset_server" {
  name  = "character_set_server"
  value = "utf8"
}
```

## Servicios Sin Equivalente Directo

| Servicio AWS | Situación en Azure | Alternativa |
|-------------|-------------------|-------------|
| AWS CDK Constructs L2/L3 | No aplica | Terraform modules cumplen el rol |
| CloudFormation Outputs | No aplica | Terraform `output` blocks |
| CDK Feature Flags (`cdk.json`) | No aplica | No se migran; son config del toolkit CDK |
| CDK App/Stack model | No aplica | Terraform root module + child modules |
