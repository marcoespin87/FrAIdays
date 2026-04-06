# Presentación: Automatización de Migración IaC
## AWS CDK → Terraform Azure con IA

---

## DIAPOSITIVA 1 — Portada

```
┌─────────────────────────────────────────────────────────────────────┐
│                                                                     │
│         Automatización de Migración de Infraestructura              │
│                  como Código con Inteligencia Artificial            │
│                                                                     │
│                    AWS CDK  ──→  Terraform Azure                    │
│                                                                     │
│  FrAIdays · 2026                                                    │
└─────────────────────────────────────────────────────────────────────┘
```

**Tema:** Migración automatizada de IaC usando ingeniería de prompts con Claude Code

---

## DIAPOSITIVA 2 — Agenda

| # | Sección |
|---|---------|
| 1 | El escenario: problema real en producción |
| 2 | Propuesta de solución |
| 3 | Alcance del proyecto |
| 4 | Metodología: las 3 fases |
| 5 | Recursos del proyecto |
| 6 | El script de scaffolding |
| 7 | El motor de migración: los prompts |
| 8 | Demo en vivo |

---

## DIAPOSITIVA 3 — El Escenario

### Contexto

Una empresa fintech ofrece una plataforma de procesamiento de pagos para comercios.
Su infraestructura está desplegada en **AWS** y fue construida con **AWS CDK (TypeScript)**.

```
                        PLATAFORMA DE PAGOS
                ┌────────────────────────────────┐
                │          AWS  us-east-2         │
                │                                │
                │   VPC 10.0.0.0/16              │
                │   ┌──────────────────────────┐ │
                │   │  Subnet privada /24 (×2) │ │
                │   │                          │ │
                │   │  [EC2] gestionComercios  │ │
                │   │  [EC2] banco             │──┼──→ RDS MariaDB 10.6
                │   │  [EC2] procesaTrx        │──┼──→ RDS PostgreSQL 14
                │   └──────────────────────────┘ │
                └────────────────────────────────┘
```

### El Problema

La empresa fintech es **adquirida por un grupo financiero** cuya infraestructura corporativa
opera íntegramente sobre **Microsoft Azure**. Como condición del acuerdo de adquisición:

- Todos los sistemas deben migrarse a Azure en un plazo definido
- La identidad y accesos deben unificarse bajo **Azure Active Directory** del grupo
- Los requisitos de auditoría y compliance del sector financiero exigen que los sistemas
  queden bajo la gobernanza centralizada de Microsoft Sentinel y Azure Policy del adquirente

**El reto técnico:**
Reescribir manualmente la IaC de AWS CDK a Terraform para Azure es un proceso:
- ⏱ Lento — requiere conocer dos plataformas IaC distintas en profundidad
- ⚠️ Propenso a errores — mappings incorrectos de recursos equivalentes
- 💰 Costoso — horas de ingeniería senior que podrían dedicarse a nuevas funcionalidades

> **Pregunta clave:** ¿Cómo reducir el tiempo y riesgo de la migración sin sacrificar
> calidad ni completitud del código generado?

---

## DIAPOSITIVA 4 — Propuesta de Solución

### Motor de Migración Asistido por IA

Construir un **revisor de migración IaC** basado en ingeniería de prompts que, dado
el código CDK fuente, genere automáticamente la estructura y el contenido completo
del proyecto Terraform para Azure equivalente.

```
  ENTRADA                   PROCESO                      SALIDA
  ───────                   ───────                      ──────

  aws-cdk/                  ┌─────────────────────┐      ms-terraform-azure/
  ├── bin/*.ts               │                     │      ├── providers.tf
  ├── lib/                   │   Claude Code +     │      ├── main.tf
  │   ├── aws-stack.ts  ───→ │   Prompt Maestro    │ ───→ ├── networking/
  │   └── constructs/        │   +                 │      ├── database/
  │       ├── networking.ts  │   Mapeo AWS→Azure   │      │   ├── ms-mariadb/
  │       ├── mariadb.ts     │                     │      │   └── ms-postgresql/
  │       ├── postgresql.ts  └─────────────────────┘      ├── compute/
  │       └── microservice.ts                             └── environments/dev/
  └── cdk.json
                              ↑
                    scripts/scaffold-terraform-azure.bat
                    (crea la estructura de archivos vacíos)
```

### Principios de la Solución

| Principio | Descripción |
|-----------|-------------|
| **Equivalencia funcional** | Cada recurso CDK tiene su equivalente Terraform Azure |
| **Variables globales** | Toda la nomenclatura se centraliza; sin literales dispersos |
| **Seguridad por defecto** | SSL habilitado, acceso público desactivado, credenciales `sensitive` |
| **Modularidad** | Estructura por módulos (networking, database, compute) lista para reusar |

---

## DIAPOSITIVA 5 — Alcance del Proyecto

```
┌─────────────────────────────────────────────────────────────────┐
│                        ALCANCE                                  │
├────────────────────────────┬────────────────────────────────────┤
│      DENTRO DEL ALCANCE    │       FUERA DEL ALCANCE            │
├────────────────────────────┼────────────────────────────────────┤
│ ✅ Generación automática   │ ❌ Ejecución de terraform apply    │
│    de la estructura de     │    (solo se genera el código,      │
│    archivos (.bat)         │     no se despliega la infra)      │
│                            │                                    │
│ ✅ Generación del contenido│ ❌ Pipelines CI/CD                 │
│    de cada archivo .tf     │                                    │
│    (providers, backend,    │ ❌ Configuración de la aplicación  │
│    main, variables,        │                                    │
│    outputs, tfvars)        │ ❌ Gestión de secretos en          │
│                            │    Azure Key Vault                 │
│ ✅ Mapeo de recursos        │                                    │
│    AWS CDK → Terraform     │ ❌ Recursos no declarados          │
│    Azure (todos los        │    en el CDK fuente                │
│    módulos: networking,    │                                    │
│    database, compute)      │ ❌ Tests de infraestructura        │
│                            │                                    │         │                                    │
└────────────────────────────┴────────────────────────────────────┘
```

---

## DIAPOSITIVA 6 — Metodología: Las 3 Fases

```
  ┌──────────────────────────────────────────────────────────────┐
  │                    FLUJO DE TRABAJO                          │
  └──────────────────────────────────────────────────────────────┘

  ┌──────────────────┐    ┌──────────────────┐    ┌─────────────────┐
  │    FASE 1        │    │    FASE 2         │    │    FASE 3       │
  │   Scaffolding    │───→│  Análisis CDK    │───→│  Generación TF  │
  └──────────────────┘    └──────────────────┘    └─────────────────┘
         │                        │                       │
         ▼                        ▼                       ▼
  Ejecutar el .bat         Leer todos los          Generar contenido
  para crear la            archivos CDK y          de cada .tf vacío
  estructura vacía         construir el            usando variables
  de carpetas y            inventario de           globales y el
  archivos .tf             recursos                mapeo AWS→Azure
  (21 archivos)            CDK → Azure             por módulo

         │                        │                       │
         ▼                        ▼                       ▼
  ms-terraform-azure/      Tabla de mapeo:         providers.tf
  ├── providers.tf         ┌──────────────┐        backend.tf
  ├── backend.tf           │ CDK  → Azure │        main.tf
  ├── main.tf         ←────│ ec2.Vpc →    │        networking/
  ├── networking/          │ azurerm_vnet │        database/
  ├── database/            │ rds.DBInst→  │        compute/
  └── compute/             │ azurerm_     │        environments/
                           │ mariadb_svr  │        README.md
                           └──────────────┘
```

### Detalle de cada fase

**Fase 1 — Scaffolding:**
El script `scaffold-terraform-azure.bat` crea las 21 carpetas y archivos `.tf` completamente
vacíos. Este paso garantiza que la estructura del proyecto Terraform exista antes de que
el prompt empiece a escribir contenido.

**Fase 2 — Análisis CDK:**
Claude Code lee el proyecto `aws-cdk/` completo (bin, lib, constructs, cdk.json, package.json)
y construye un inventario exhaustivo que mapea cada construct CDK a su equivalente en Azure,
clasificando la complejidad de cada migración: Baja (mapeo directo), Media (requiere adaptación),
Alta (sin equivalente directo).

**Fase 3 — Generación Terraform:**
Con el inventario construido y los archivos vacíos listos, el prompt genera el contenido HCL
de cada archivo usando las **Variables Globales** para nomenclatura consistente y el archivo
`aws-to-azure-mapping.md` como referencia técnica del mapeo.

---

## DIAPOSITIVA 7 — Recursos del Proyecto

```
  RECURSOS DE ENTRADA                    RECURSOS GENERADOS
  ───────────────────                    ──────────────────

  ┌─────────────────────┐                ┌────────────────────────────┐
  │  CÓDIGO FUENTE CDK  │                │  PROMPTS DE MIGRACIÓN      │
  │                     │                │                            │
  │  aws-cdk/           │                │  system_prompt.md          │
  │  ├── bin/aws.ts     │                │  → Prompt maestro          │
  │  ├── lib/           │                │     con las 3 fases,       │
  │  │   ├── aws-       │                │     variables globales,    │
  │  │   │   stack.ts   │                │     instrucciones por      │
  │  │   └── constructs │                │     módulo y formato       │
  │  │       ├── net..  │                │     del reporte            │
  │  │       ├── maria. │                │                            │
  │  │       ├── post.. │                │  aws-to-azure-mapping.md   │
  │  │       └── micro. │                │  → Prompt de apoyo         │
  │  └── cdk.json       │                │     con tabla de mapeo     │
  └─────────────────────┘                │     completo de recursos,  │
                                         │     tamaños, almacenamiento│
  ┌─────────────────────┐                │     y diferencias arq.     │
  │  ENTORNO DE TRABAJO │                └────────────────────────────┘
  │                     │
  │  Claude Code CLI    │                ┌────────────────────────────┐
  │  (con los prompts   │                │  SCRIPT DE SCAFFOLDING     │
  │   cargados como     │                │                            │
  │   system prompt)    │                │  scaffold-terraform-       │
  │                     │                │  azure.bat                 │
  │  Windows / bash     │                │  → Crea la estructura      │
  └─────────────────────┘                │     vacía de 21 archivos   │
                                         │     .tf listos para que    │
                                         │     el prompt los rellene  │
                                         └────────────────────────────┘
```

---

## DIAPOSITIVA 8 — El Script de Scaffolding

### ¿Qué hace `scaffold-terraform-azure.bat`?

Crea la estructura completa de carpetas y archivos vacíos del proyecto Terraform en un solo paso.
Es el punto de partida de la Fase 1: sin esta estructura previa, el prompt no tiene dónde escribir.

### Estructura generada (21 archivos)

```
ms-terraform-azure/                      ← Directorio raíz del proyecto
│
├── providers.tf                         ← Configuración del provider azurerm
├── backend.tf                           ← Backend remoto (Azure Storage)
├── main.tf                              ← Orquestador: resource group + módulos
├── variables.tf                         ← Variables globales del proyecto
├── outputs.tf                           ← Outputs del proyecto
├── terraform.tfvars                     ← Valores no sensibles
├── .gitignore                           ← Exclusiones (tfstate, secrets) ← único con contenido
├── README.md                            ← Documentación del proyecto
│
├── networking/
│   ├── main.tf                          ← VNet, Subnets, NSG
│   ├── variables.tf
│   └── outputs.tf
│
├── database/
│   ├── ms-mariadb/
│   │   ├── main.tf                      ← azurerm_mariadb_server + VNet rules
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── ms-postgresql/
│       ├── main.tf                      ← azurerm_postgresql_server + VNet rules
│       ├── variables.tf
│       └── outputs.tf
│
├── compute/
│   ├── main.tf                          ← NICs + Linux VMs (count = 3 microservicios)
│   ├── variables.tf
│   ├── outputs.tf
│   └── user_data.tpl                    ← Template bash: exporta DB_HOST, DB_PORT, DB_USERNAME
│
└── environments/
    └── dev/
        └── terraform.tfvars             ← Valores específicos del entorno dev
```

### Lógica interna del .bat

```
Variables globales
     │
     ▼
Verificar si el directorio ya existe → Preguntar si sobrescribir
     │
     ▼
Crear directorios (networking, database/ms-mariadb,
                   database/ms-postgresql, compute, environments/dev)
     │
     ▼
Crear archivos vacíos (type nul > archivo.tf)
     │
     ▼
Escribir .gitignore con contenido predefinido
     │
     ▼
Mostrar resumen en consola
```

---

## DIAPOSITIVA 9 — El Motor de Migración: Los Prompts

### Prompt Maestro: `system_prompt.md`

El prompt maestro está compuesto por **9 secciones** que guían a Claude Code a través
de toda la migración de forma estructurada:

```
system_prompt.md
│
├── Rol ────────────────── Define el perfil del agente
│                          "Analiza CDK y genera Terraform equivalente para Azure"
│
├── Contexto ───────────── El qué y el cómo en una sola frase
│                          Migración en 3 pasos: catalogar → estructurar → generar
│
├── Objetivo ───────────── El entregable esperado
│                          Inventario + estructura + código .tf + reporte Markdown
│
├── Variables Globales ─── Nomenclatura centralizada sincronizada con el .bat
│                          PROJECT_PREFIX, VNET_NAME, DB_SKU, VM_SIZE, microservicios...
│
├── Proceso de Trabajo ─── Las 3 fases con instrucciones detalladas
│   ├── Fase 1: Scaffolding (ejecutar el .bat)
│   ├── Fase 2: Análisis CDK (leer archivos, construir inventario)
│   └── Fase 3: Generar TF (contenido por módulo: raíz, networking,
│                            database/mariadb, database/postgresql, compute)
│
├── Mapeo AWS → Azure ──── Referencia al prompt de apoyo
│                          "Consultar aws-to-azure-mapping.md"
│
├── Formato del Reporte ── Plantilla Markdown del reporte final
│                          Resumen ejecutivo, inventario, detalle, recomendaciones
│
└── Modos de Ejecución ─── Ejecución rápida (sin interacción)
                            Revisión interactiva (fase por fase con el usuario)
```

---

### Prompt de Apoyo: `aws-to-azure-mapping.md`

Actúa como **tabla de referencia técnica** que el prompt maestro consulta durante la Fase 3.
Contiene los mapeos exactos que Claude Code necesita para traducir cada recurso:

```
aws-to-azure-mapping.md
│
├── Networking
│   ec2.Vpc          ─────────────→  azurerm_virtual_network
│   ec2.Subnet       ─────────────→  azurerm_subnet (dentro de la VNet)
│   (sin equivalente)─────────────→  azurerm_network_security_group ← NUEVO en Azure
│
├── Bases de Datos
│   rds.DatabaseInstance (MariaDB) →  azurerm_mariadb_server
│   rds.DatabaseInstance (PgSQL)  →  azurerm_postgresql_server
│   rds.SubnetGroup   ─────────────→  azurerm_*_virtual_network_rule ← modelo diferente
│   rds.ParameterGroup─────────────→  azurerm_*_configuration (1 recurso por parámetro)
│
├── Cómputo
│   ec2.CfnInstance  ─────────────→  azurerm_linux_virtual_machine
│   (NIC implícita)  ─────────────→  azurerm_network_interface ← EXPLÍCITA en Azure
│   userData (base64)─────────────→  custom_data + templatefile()
│   AMI ID           ─────────────→  source_image_reference (publisher/offer/sku)
│
├── Equivalencia de Tamaños
│   t2.micro  →  Standard_B1s    │   t3.small (DB) →  GP_Gen5_2 (SKU managed DB)
│
├── Equivalencia de Almacenamiento
│   gp2  →  Standard_LRS         │   RDS 20 GB  →  storage_mb = 20480
│
└── Diferencias Arquitectónicas Clave
    1. Resource Group: contenedor obligatorio en Azure (no existe en AWS)
    2. Subnets como sub-recurso de la VNet (no independientes como en AWS)
    3. Network Interface explícita (implícita en AWS EC2)
    4. Modelo de seguridad de BD: VNet rules + SSL (vs. SubnetGroup + SG en AWS)
    5. Parámetros de BD: un recurso por parámetro (vs. ParameterGroup con objeto)
```

---

## DIAPOSITIVA 10 — Demo

### ¿Qué se muestra en la demo?

**Paso 1 — Punto de partida**
- Mostrar el proyecto `aws-cdk/` con los 4 constructs TypeScript

**Paso 2 — Ejecutar el scaffolding**
```bash
migration/iac-migration-reviewer/scripts/scaffold-terraform-azure.bat
```
- Muestra en consola la creación de 21 archivos vacíos en `ms-terraform-azure/`

**Paso 3 — Activar Claude Code con el prompt maestro**
- Abrir Claude Code con `system_prompt.md` como system prompt
- Solicitar la migración del proyecto `aws-cdk/`
- Claude Code lee los constructs, construye el inventario y empieza a llenar cada `.tf`

**Paso 4 — Resultado generado**
- Mostrar `ms-terraform-azure/main.tf` — orquestador con los 4 módulos
- Mostrar `ms-terraform-azure/networking/main.tf` — VNet, subnets, NSG
- Mostrar `ms-terraform-azure/compute/main.tf` — VMs con count para los 3 microservicios
- Mostrar el reporte de migración en Markdown

**Paso 5 — Validación**
```bash
cd ms-terraform-azure
terraform init
terraform validate
```

### Resultado esperado

```
                  ANTES                              DESPUÉS
         (AWS CDK - TypeScript)             (Terraform Azure - HCL)

  aws-stack.ts (1 archivo de stack)    main.tf + 4 módulos + entornos
  4 constructs TypeScript              21 archivos .tf con contenido
  Recursos AWS (ec2, rds)              Recursos Azure (azurerm_*)
  Desplegable en us-east-2             Desplegable en Azure East US 2
  cdk deploy                           terraform init && terraform apply
```

---

> **Nota para el presentador:** La sección de Demo puede hacerse en vivo o mostrar
> capturas del proceso. Se recomienda tener el resultado ya generado como respaldo
> en caso de problemas con la conexión o el entorno.
