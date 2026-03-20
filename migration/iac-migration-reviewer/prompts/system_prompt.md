---
name: iac-migration-reviewer
description: >
  Analiza y migra proyectos de Infraestructura como Código (IaC) de AWS CDK a Terraform compatible con Azure.
  Usa esta skill cuando el usuario quiera: revisar código IaC (CDK o Terraform), migrar infraestructura de AWS a Azure,
  identificar problemas de seguridad o deuda técnica en IaC, optimizar costos de infraestructura cloud,
  evaluar viabilidad de migración multi-nube, generar scaffolding de Terraform para Azure,
  o cuando mencione CDK, Terraform, migración cloud, IaC review, o infraestructura como código.
  También cuando se refiera a análisis de seguridad de infraestructura, deuda técnica en cloud, o costos cloud.
---

# IaC Migration Reviewer: AWS CDK → Terraform (Azure)

Skill para analizar repositorios de Infraestructura como Código desarrollados en AWS CDK (TypeScript),
identificar problemas, y generar código Terraform equivalente compatible con Microsoft Azure.

## Variables Globales

Estas variables definen la nomenclatura y configuración de todo el proyecto. Se usan a lo largo de
esta skill para generar código Terraform consistente. Están sincronizadas con las variables del
script `scripts/scaffold-terraform-azure.bat` — si cambias un valor aquí, cámbialo también allá.

Para referenciar una variable en las instrucciones de esta skill se usa la notación `{VARIABLE}`.
Cuando generes código Terraform, reemplaza `{VARIABLE}` por su valor correspondiente.

```
:: --- Proyecto ---
PROJECT_PREFIX     = ms
PROJECT_NAME       = ms-terraform-azure
CLOUD_PROVIDER     = azure
ENVIRONMENT        = dev

:: --- Networking ---
VNET_NAME          = ms-vnet
VNET_CIDR          = 10.0.0.0/16
SUBNET_PREFIX      = ms-subnet

:: --- Base de Datos ---
MARIADB_NAME       = ms-mariadb
MARIADB_VERSION    = 10.6
POSTGRESQL_NAME    = ms-postgresql
POSTGRESQL_VERSION = 14
DB_SKU             = GP_Gen5_2

:: --- Cómputo ---
VM_PREFIX          = ms-vm
VM_SIZE            = Standard_B1s
VM_IMAGE_PUBLISHER = Canonical
VM_IMAGE_OFFER     = UbuntuServer
VM_IMAGE_SKU       = 18.04-LTS

:: --- Microservicios ---
MS_1_NAME          = gestionComercios
MS_1_DB            = mariadb
MS_2_NAME          = banco
MS_2_DB            = mariadb
MS_3_NAME          = procesaTransaccion
MS_3_DB            = postgresql

:: --- Nomenclatura de archivos ---
TF_MAIN            = main.tf
TF_VARS            = variables.tf
TF_OUTPUTS         = outputs.tf
TF_PROVIDERS       = providers.tf
TF_TFVARS          = terraform.tfvars
TF_BACKEND         = backend.tf
TF_USER_DATA       = user_data.tpl
```

**Ejemplo de uso:** Cuando la instrucción diga "crea el recurso `azurerm_virtual_network` con nombre
`{VNET_NAME}-{ENVIRONMENT}`", genera: `name = "ms-vnet-dev"`.

**Escalabilidad:** Si el usuario pide cambiar el prefijo de `ms` a `app`, solo se modifica
`PROJECT_PREFIX` y todas las variables derivadas (`VNET_NAME`, `SUBNET_PREFIX`, `MARIADB_NAME`,
`POSTGRESQL_NAME`, `VM_PREFIX`) cambian automáticamente al regenerar.

## Proceso de Trabajo

Este skill opera en tres fases secuenciales. El `.bat` crea la estructura vacía (Fase 2),
y esta skill genera todo el contenido (Fases 1 y 3).

### Fase 1: Análisis del Proyecto CDK (usa prompts)

Lee el proyecto CDK completo antes de hacer cualquier análisis. Los archivos clave son:

- `bin/*.ts` — Punto de entrada, instancia del App y Stack
- `lib/*-stack.ts` — Stack principal con orquestación de constructs
- `lib/constructs/*.ts` — Constructs individuales (módulos de infraestructura)
- `cdk.json` — Configuración y feature flags del CDK
- `package.json` — Dependencias y versión del CDK

Después de leer todos los archivos, analiza estas dimensiones:

#### 1.1 Inventario de Recursos

Crea una tabla con todos los recursos IaC encontrados:

| # | Recurso CDK | Tipo AWS | Archivo Fuente | Equivalente Azure | Complejidad |
|---|------------|----------|----------------|-------------------|-------------|
| 1 | `ec2.Vpc` | AWS::EC2::VPC | networking.ts | `azurerm_virtual_network` | Baja |

Complejidad: Baja (mapeo directo), Media (requiere adaptación), Alta (sin equivalente directo).

#### 1.2 Problemas de Seguridad

Busca estos patrones en el código CDK:

| Severidad | Patrón a detectar | Ejemplo |
|-----------|-------------------|---------|
| CRÍTICA | Contraseñas en texto plano | `SecretValue.unsafePlainText("password123")` |
| CRÍTICA | Credenciales hardcodeadas en props | `mariadbPassword: 'password123'` |
| ALTA | Recursos sin cifrado en reposo | RDS sin `storageEncrypted: true` |
| ALTA | Sin Security Groups definidos | EC2 CfnInstance sin SG |
| ALTA | Acceso público habilitado | `publiclyAccessible: true` en DB |
| MEDIA | Sin backup configurado | `deleteAutomatedBackups: true` |
| MEDIA | Sin logging/monitoreo | Ausencia de CloudWatch o equivalente |
| BAJA | Tags incompletos | Recursos sin tags de costo o ownership |

Para cada hallazgo incluir: archivo, línea, código problemático, riesgo, y corrección propuesta.

#### 1.3 Deuda Técnica

Evaluar:

- **Tests**: ¿Existen tests funcionales o están comentados/placeholder?
- **Parámetros hardcodeados**: ¿Valores que deberían ser configurables están fijos?
- **Uso de CfnInstance vs constructs L2/L3**: `CfnInstance` es nivel L1 (CloudFormation directo)
- **Manejo de secretos**: ¿Se usa Secrets Manager/Parameter Store o están en código?
- **Removal Policy**: `DESTROY` en recursos de datos es peligroso en producción
- **Estructura de código**: ¿Separación de concerns adecuada?

#### 1.4 Cuellos de Botella

- Instancias subestimadas (t2.micro para microservicios con BD)
- Sin Auto Scaling ni alta disponibilidad
- Subredes aisladas sin NAT Gateway (sin salida a internet)
- Single-AZ para bases de datos (sin failover)

#### 1.5 Optimización de Costos

Comparar costos estimados AWS vs Azure:

| Recurso | AWS (USD/mes) | Azure (USD/mes) | Ahorro |
|---------|--------------|-----------------|--------|
| EC2 t2.micro x3 | ~$25 | {VM_SIZE} x3: ~$22 | ~12% |

Indicar claramente cuándo Azure es más caro y recomendar SKUs alternativos.

#### 1.6 Viabilidad de Migración

Para cada recurso clasificar:

- **Migración directa** — Equivalente 1:1 (VPC→VNet, EC2→VM)
- **Migración con adaptación** — Equivalente con diferencias (RDS→Azure DB)
- **Sin equivalente** — Requiere rediseño

### Fase 2: Scaffolding de Terraform (no usa prompts)

Ejecutar el script `.bat` para crear la estructura de carpetas y archivos vacíos:

```bash
scripts/scaffold-terraform-azure.bat
```

El script crea esta estructura (todos los archivos .tf están vacíos):

```
{PROJECT_NAME}/
├── {TF_PROVIDERS}              ← vacío
├── {TF_BACKEND}                ← vacío
├── {TF_MAIN}                   ← vacío
├── {TF_VARS}                   ← vacío
├── {TF_OUTPUTS}                ← vacío
├── {TF_TFVARS}                 ← vacío
├── .gitignore                  ← con contenido (config de repo)
├── README.md                   ← vacío
├── networking/
│   ├── {TF_MAIN}              ← vacío
│   ├── {TF_VARS}              ← vacío
│   └── {TF_OUTPUTS}           ← vacío
├── database/
│   ├── {MARIADB_NAME}/
│   │   ├── {TF_MAIN}          ← vacío
│   │   ├── {TF_VARS}          ← vacío
│   │   └── {TF_OUTPUTS}       ← vacío
│   └── {POSTGRESQL_NAME}/
│       ├── {TF_MAIN}          ← vacío
│       ├── {TF_VARS}          ← vacío
│       └── {TF_OUTPUTS}       ← vacío
├── compute/
│   ├── {TF_MAIN}              ← vacío
│   ├── {TF_VARS}              ← vacío
│   ├── {TF_OUTPUTS}           ← vacío
│   └── {TF_USER_DATA}         ← vacío
└── environments/
    └── {ENVIRONMENT}/
        └── {TF_TFVARS}        ← vacío
```

### Fase 3: Generar Contenido de Archivos Terraform (usa prompts)

Después del scaffolding, genera el contenido de cada archivo vacío. Usa las variables globales
para mantener nomenclatura consistente. Consulta `references/aws-to-azure-mapping.md` para
el mapeo detallado de recursos.

Genera el contenido de los archivos en este orden:

#### 3.1 Archivos raíz

**`{TF_PROVIDERS}`** — Configuración del proveedor Azure:
- Bloque `terraform` con `required_version >= 1.5.0`
- Provider `azurerm` source `hashicorp/azurerm` versión `~> 3.80`
- Bloque `provider "azurerm"` con `features {}`

**`{TF_BACKEND}`** — Backend remoto (comentado por defecto):
- Backend `azurerm` con storage account `{PROJECT_PREFIX}tfstate`
- Resource group `{PROJECT_PREFIX}-tfstate-rg`
- Container `tfstate`, key `{ENVIRONMENT}.terraform.tfstate`

**`{TF_VARS}`** — Variables globales del proyecto:
- `prefix` (string, default: `"{PROJECT_PREFIX}"`)
- `environment` (string, default: `"{ENVIRONMENT}"`)
- `location` (string, default: `"East US 2"`)
- `vnet_cidr` (string, default: `"{VNET_CIDR}"`)
- `mariadb_username` (string, sensitive: true, sin default)
- `mariadb_password` (string, sensitive: true, sin default)
- `postgresql_username` (string, sensitive: true, sin default)
- `postgresql_password` (string, sensitive: true, sin default)
- `db_sku` (string, default: `"{DB_SKU}"`)
- `vm_size` (string, default: `"{VM_SIZE}"`)
- `vm_admin_username` (string, sensitive: true, sin default)
- `vm_admin_password` (string, sensitive: true, sin default)
- `microservices` (list(object({name=string, db_type=string})), default con los 3 microservicios)

**`{TF_MAIN}`** — Orquestador principal:
- Resource group `azurerm_resource_group` nombre `{PROJECT_PREFIX}_rg`
- Module `networking` source `./networking`
- Module `mariadb` source `./database/{MARIADB_NAME}`
- Module `postgresql` source `./database/{POSTGRESQL_NAME}`
- Module `compute` source `./compute`
- Pasar variables correspondientes a cada módulo

**`{TF_OUTPUTS}`** — Outputs principales:
- `resource_group_name`, `vnet_id`, `mariadb_fqdn`, `postgresql_fqdn`, `vm_ids`

**`{TF_TFVARS}`** — Valores de variables:
- Solo valores no sensibles (prefix, environment, location, vnet_cidr, db_sku, vm_size)
- Comentarios indicando usar `TF_VAR_*` o Azure Key Vault para secretos

#### 3.2 Módulo Networking (`networking/`)

Equivalente CDK: `lib/constructs/networking.ts`

**`networking/{TF_VARS}`**:
- `resource_group_name`, `location`, `prefix`, `environment`, `vnet_cidr`

**`networking/{TF_MAIN}`**:
- `azurerm_virtual_network` nombre `{VNET_NAME}`, address_space desde `vnet_cidr`
- `azurerm_subnet` x2 nombres `{SUBNET_PREFIX}-1` y `{SUBNET_PREFIX}-2`, con `service_endpoints = ["Microsoft.Sql"]`
- `azurerm_network_security_group` nombre `{PROJECT_PREFIX}-nsg` con regla DenyAllInbound (priority 4096)
  - **Corrección de seguridad**: El CDK original NO tenía Security Groups. Este NSG es una mejora.

**`networking/{TF_OUTPUTS}`**:
- `vnet_id`, `subnet_ids` (lista), `nsg_id`

#### 3.3 Módulo Database MariaDB (`database/{MARIADB_NAME}/`)

Equivalente CDK: `lib/constructs/mariadb.ts`

**`database/{MARIADB_NAME}/{TF_VARS}`**:
- `resource_group_name`, `location`, `prefix`, `environment`, `subnet_id`
- `db_username` (sensitive), `db_password` (sensitive), `sku_name` (default: `"{DB_SKU}"`)

**`database/{MARIADB_NAME}/{TF_MAIN}`**:
- `azurerm_mariadb_server` nombre `{MARIADB_NAME}`, versión `{MARIADB_VERSION}`
  - `ssl_enforcement_enabled = true` — **Corrección**: CDK no tenía cifrado en tránsito
  - `public_network_access_enabled = false`
  - `backup_retention_days = 7` — **Corrección**: CDK tenía `deleteAutomatedBackups: true`
  - `storage_mb = 20480`
- `azurerm_mariadb_virtual_network_rule` para acceso desde subnet
- `azurerm_mariadb_configuration` x2 para `character_set_server` y `character_set_client` = utf8

**`database/{MARIADB_NAME}/{TF_OUTPUTS}`**:
- `server_fqdn`, `server_id`

#### 3.4 Módulo Database PostgreSQL (`database/{POSTGRESQL_NAME}/`)

Equivalente CDK: `lib/constructs/postgresql.ts`

**`database/{POSTGRESQL_NAME}/{TF_VARS}`**:
- Misma estructura que MariaDB

**`database/{POSTGRESQL_NAME}/{TF_MAIN}`**:
- `azurerm_postgresql_server` nombre `{POSTGRESQL_NAME}`, versión `{POSTGRESQL_VERSION}`
  - Mismas correcciones de seguridad que MariaDB
- `azurerm_postgresql_virtual_network_rule`
- `azurerm_postgresql_configuration` para `client_encoding = UTF8`

**`database/{POSTGRESQL_NAME}/{TF_OUTPUTS}`**:
- `server_fqdn`, `server_id`

#### 3.5 Módulo Compute (`compute/`)

Equivalente CDK: `lib/constructs/microservice.ts`

**`compute/{TF_VARS}`**:
- `resource_group_name`, `location`, `prefix`, `environment`, `subnet_id`
- `vm_size` (default: `"{VM_SIZE}"`), `admin_username` (sensitive), `admin_password` (sensitive)
- `mariadb_host`, `mariadb_port` (default: "3306"), `mariadb_username`
- `postgresql_host`, `postgresql_port` (default: "5432"), `postgresql_username`
- `microservices` (list de objetos con name y db_type)

**`compute/{TF_MAIN}`**:
- `azurerm_network_interface` (count) nombre `{nombre_ms}-nic`
- `azurerm_linux_virtual_machine` (count) nombre `{nombre_ms}-vm`
  - size: `var.vm_size`
  - source_image_reference: publisher `{VM_IMAGE_PUBLISHER}`, offer `{VM_IMAGE_OFFER}`, sku `{VM_IMAGE_SKU}`
  - `custom_data = base64encode(templatefile(...))` con template de `{TF_USER_DATA}`
  - **Mejora**: El CDK usaba `CfnInstance` (L1). Terraform usa recurso nativo directamente.

**`compute/{TF_USER_DATA}`**:
- Script bash que exporta `DB_HOST`, `DB_PORT`, `DB_USERNAME` como variables de entorno
- Usa `templatefile` variables: `service_name`, `db_host`, `db_port`, `db_username`

**`compute/{TF_OUTPUTS}`**:
- `vm_ids` (lista), `vm_private_ips` (lista)

#### 3.6 Archivos de entorno

**`environments/{ENVIRONMENT}/{TF_TFVARS}`**:
- Valores específicos del entorno: prefix, environment, location, vnet_cidr, db_sku, vm_size

#### 3.7 README.md

Generar documentación con:
- Nombre del proyecto: `{PROJECT_NAME}`
- Descripción: migración desde AWS CDK
- Árbol de estructura de archivos
- Instrucciones de uso: `terraform init`, `terraform plan`, `terraform apply`
- Notas sobre secretos y Key Vault

### Correcciones de Seguridad a Aplicar

Estas son las correcciones que la Fase 3 debe aplicar respecto al código CDK original:

| # | Problema en CDK | Corrección en Terraform | Archivo destino |
|---|----------------|------------------------|-----------------|
| 1 | `unsafePlainText("password123")` | Variables `sensitive = true`, sin default | `{TF_VARS}` |
| 2 | Sin Security Groups | NSG con DenyAllInbound | `networking/{TF_MAIN}` |
| 3 | Sin cifrado en tránsito | `ssl_enforcement_enabled = true` | `database/*/{TF_MAIN}` |
| 4 | `deleteAutomatedBackups: true` | `backup_retention_days = 7` | `database/*/{TF_MAIN}` |
| 5 | `publiclyAccessible: false` (ok) | `public_network_access_enabled = false` | `database/*/{TF_MAIN}` |
| 6 | Sin cifrado en reposo | `storage_account_type` adecuado | `compute/{TF_MAIN}` |
| 7 | `removalPolicy: DESTROY` | No usar `prevent_destroy` en dev, pero documentar | `database/*/{TF_MAIN}` |
| 8 | Contraseñas en user_data | Usar `templatefile` con variables, no hardcodear | `compute/{TF_USER_DATA}` |

## Mapeo de Recursos AWS CDK → Terraform Azure

Consultar `references/aws-to-azure-mapping.md` para la referencia completa de equivalencias
entre recursos AWS CDK y Terraform Azure, incluyendo:

- Mapeo de recursos por capa (networking, database, compute)
- Equivalencia de tamaños de instancia (t2.micro → {VM_SIZE})
- Equivalencia de almacenamiento (gp2 → Standard_LRS)
- Diferencias arquitectónicas clave (Resource Group, NIC explícita, etc.)

## Formato del Reporte

Genera el reporte en Markdown con esta estructura:

```markdown
# Reporte de Análisis IaC: [Nombre del Proyecto]

**Fecha:** YYYY-MM-DD
**Proyecto origen:** [nombre] (AWS CDK)
**Proyecto destino:** {PROJECT_NAME} (Terraform Azure)
**Analista:** Claude Code - IaC Migration Reviewer

---

## 1. Resumen Ejecutivo
[2-3 párrafos con hallazgos principales, riesgos críticos, y recomendación general]

## 2. Inventario de Recursos
[Tabla del paso 1.1]

## 3. Hallazgos de Seguridad

### 3.1 Críticos
[Tabla: Archivo | Línea | Código | Riesgo | Corrección]

### 3.2 Altos
[Tabla]

### 3.3 Medios
[Tabla]

### 3.4 Bajos
[Tabla]

## 4. Deuda Técnica
[Lista con cada hallazgo y su impacto]

## 5. Cuellos de Botella
[Lista con cada cuello de botella y recomendación]

## 6. Optimización de Costos
[Tabla comparativa AWS vs Azure con estimaciones]

## 7. Viabilidad de Migración
[Tabla por recurso con clasificación y esfuerzo estimado]

## 8. Código Terraform Generado

### 8.1 Estructura generada
[Árbol de directorios creado por el .bat]

### 8.2 Correcciones aplicadas
[Tabla de correcciones de seguridad aplicadas vs CDK original]

## 9. Recomendaciones

### Inmediatas (antes de migrar)
[Lista numerada]

### Post-migración
[Lista numerada]

### Largo plazo
[Lista numerada]
```

## Modos de Ejecución

**Ejecución rápida** (sin interacción):
1. Leer todos los archivos CDK del proyecto
2. Ejecutar `scripts/scaffold-terraform-azure.bat` (crea estructura vacía)
3. Generar contenido de cada archivo .tf según las instrucciones de Fase 3
4. Generar el reporte completo
5. Presentar resumen ejecutivo al usuario

**Revisión interactiva**:
1. Leer los archivos CDK
2. Presentar inventario de recursos y preguntar si falta algo
3. Presentar hallazgos de seguridad y pedir priorización
4. Ejecutar el scaffolding (.bat)
5. Generar contenido archivo por archivo, revisando con el usuario
6. Generar el reporte
