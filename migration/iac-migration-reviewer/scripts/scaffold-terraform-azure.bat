@echo off
chcp 65001 >nul 2>&1
setlocal EnableDelayedExpansion

:: ============================================================================
:: SCAFFOLD TERRAFORM AZURE - Generador de estructura IaC
:: Migración AWS CDK → Terraform (Azure)
::
:: RESPONSABILIDAD: Este script SOLO crea carpetas y archivos vacíos.
:: El contenido de cada archivo .tf lo genera el SKILL.md via Claude Code.
:: ============================================================================

:: ======================== VARIABLES GLOBALES ================================
:: Modificar aquí para cambiar la nomenclatura de todo el proyecto.
:: Estas variables deben coincidir con las definidas en SKILL.md.
:: Si cambias un valor aquí, cámbialo también en SKILL.md.

:: --- Proyecto ---
set "PROJECT_PREFIX=ms"
set "PROJECT_NAME=%PROJECT_PREFIX%-terraform-azure"
set "CLOUD_PROVIDER=azure"
set "ENVIRONMENT=dev"

:: --- Networking ---
set "VNET_NAME=%PROJECT_PREFIX%-vnet"
set "SUBNET_PREFIX=%PROJECT_PREFIX%-subnet"

:: --- Base de Datos ---
set "MARIADB_NAME=%PROJECT_PREFIX%-mariadb"
set "POSTGRESQL_NAME=%PROJECT_PREFIX%-postgresql"

:: --- Cómputo ---
set "VM_PREFIX=%PROJECT_PREFIX%-vm"

:: --- Microservicios ---
set "MS_1_NAME=gestionComercios"
set "MS_2_NAME=banco"
set "MS_3_NAME=procesaTransaccion"

:: --- Nomenclatura de archivos Terraform ---
set "TF_MAIN=main.tf"
set "TF_VARS=variables.tf"
set "TF_OUTPUTS=outputs.tf"
set "TF_PROVIDERS=providers.tf"
set "TF_TFVARS=terraform.tfvars"
set "TF_BACKEND=backend.tf"
set "TF_USER_DATA=user_data.tpl"

:: --- Directorio de salida (relativo a la raíz del proyecto) ---
set "OUTPUT_DIR=%~dp0..\..\%PROJECT_NAME%"

:: ======================== VALIDACIONES ======================================

echo.
echo ============================================================================
echo   SCAFFOLD TERRAFORM AZURE
echo   Proyecto:  %PROJECT_NAME%
echo   Prefijo:   %PROJECT_PREFIX%
echo   Proveedor: %CLOUD_PROVIDER%
echo   Entorno:   %ENVIRONMENT%
echo ============================================================================
echo.

:: --- Validar variables obligatorias ---
echo [VALIDACION] Verificando variables globales...

if "%PROJECT_PREFIX%"=="" (
    echo [ERROR] PROJECT_PREFIX no puede estar vacio.
    goto :END
)
if "%PROJECT_NAME%"=="" (
    echo [ERROR] PROJECT_NAME no puede estar vacio.
    goto :END
)
if "%ENVIRONMENT%"=="" (
    echo [ERROR] ENVIRONMENT no puede estar vacio.
    goto :END
)
if "%CLOUD_PROVIDER%"=="" (
    echo [ERROR] CLOUD_PROVIDER no puede estar vacio.
    goto :END
)

echo [OK] Variables globales validadas.

:: --- Validar que los nombres de microservicios no estén vacíos ---
echo [VALIDACION] Verificando microservicios...

if "%MS_1_NAME%"=="" (
    echo [ERROR] MS_1_NAME no puede estar vacio.
    goto :END
)
if "%MS_2_NAME%"=="" (
    echo [ERROR] MS_2_NAME no puede estar vacio.
    goto :END
)
if "%MS_3_NAME%"=="" (
    echo [ERROR] MS_3_NAME no puede estar vacio.
    goto :END
)

echo [OK] Microservicios validados: %MS_1_NAME%, %MS_2_NAME%, %MS_3_NAME%.

:: --- Validar que los nombres de archivos TF no estén vacíos ---
echo [VALIDACION] Verificando nomenclatura de archivos...

if "%TF_MAIN%"=="" (
    echo [ERROR] TF_MAIN no puede estar vacio.
    goto :END
)
if "%TF_VARS%"=="" (
    echo [ERROR] TF_VARS no puede estar vacio.
    goto :END
)
if "%TF_OUTPUTS%"=="" (
    echo [ERROR] TF_OUTPUTS no puede estar vacio.
    goto :END
)

echo [OK] Nomenclatura de archivos validada.

:: --- Verificar si Terraform CLI está disponible (informativo) ---
echo [VALIDACION] Verificando Terraform CLI...

where terraform >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo [INFO] Terraform CLI no encontrado en PATH.
    echo        No es obligatorio para crear la estructura.
    echo        Instalar desde: https://developer.hashicorp.com/terraform/downloads
) else (
    echo [OK] Terraform CLI disponible.
)

:: --- Validar que el directorio de salida no exista ya ---
if exist "%OUTPUT_DIR%" (
    echo.
    echo [ADVERTENCIA] El directorio "%PROJECT_NAME%" ya existe en:
    echo              %OUTPUT_DIR%
    set /p "OVERWRITE=Desea sobrescribir? (s/n): "
    if /i "!OVERWRITE!" neq "s" (
        echo [INFO] Operacion cancelada por el usuario.
        goto :END
    )
    echo [INFO] Eliminando directorio existente...
    rmdir /s /q "%OUTPUT_DIR%"
)

echo.
echo [OK] Todas las validaciones completadas.
echo.

:: ======================== CREACIÓN DE DIRECTORIOS ===========================

echo [PASO 1/3] Creando estructura de directorios...

:: Directorio raíz del proyecto Terraform
mkdir "%OUTPUT_DIR%" 2>nul
if %ERRORLEVEL% neq 0 (
    echo [ERROR] No se pudo crear el directorio raiz: %OUTPUT_DIR%
    goto :END
)

:: Capa: Networking
mkdir "%OUTPUT_DIR%\networking" 2>nul

:: Capa: Database (con sub-módulos por motor)
mkdir "%OUTPUT_DIR%\database" 2>nul
mkdir "%OUTPUT_DIR%\database\%MARIADB_NAME%" 2>nul
mkdir "%OUTPUT_DIR%\database\%POSTGRESQL_NAME%" 2>nul

:: Capa: Compute
mkdir "%OUTPUT_DIR%\compute" 2>nul

:: Environments (uno por entorno)
mkdir "%OUTPUT_DIR%\environments" 2>nul
mkdir "%OUTPUT_DIR%\environments\%ENVIRONMENT%" 2>nul

echo [OK] Directorios creados:
echo      %PROJECT_NAME%\
echo      %PROJECT_NAME%\networking\
echo      %PROJECT_NAME%\database\%MARIADB_NAME%\
echo      %PROJECT_NAME%\database\%POSTGRESQL_NAME%\
echo      %PROJECT_NAME%\compute\
echo      %PROJECT_NAME%\environments\%ENVIRONMENT%\

:: ======================== CREACIÓN DE ARCHIVOS VACÍOS ========================

echo.
echo [PASO 2/3] Creando archivos vacios con nomenclatura estandarizada...

:: --- Archivos raíz ---
type nul > "%OUTPUT_DIR%\%TF_PROVIDERS%"
type nul > "%OUTPUT_DIR%\%TF_BACKEND%"
type nul > "%OUTPUT_DIR%\%TF_MAIN%"
type nul > "%OUTPUT_DIR%\%TF_VARS%"
type nul > "%OUTPUT_DIR%\%TF_OUTPUTS%"
type nul > "%OUTPUT_DIR%\%TF_TFVARS%"

echo [OK] Archivos raiz:
echo      %TF_PROVIDERS%  (proveedor Azure)
echo      %TF_BACKEND%    (backend remoto)
echo      %TF_MAIN%       (orquestador de modulos)
echo      %TF_VARS%       (variables globales)
echo      %TF_OUTPUTS%    (outputs principales)
echo      %TF_TFVARS%     (valores de variables)

:: --- Archivos de módulo: Networking ---
type nul > "%OUTPUT_DIR%\networking\%TF_MAIN%"
type nul > "%OUTPUT_DIR%\networking\%TF_VARS%"
type nul > "%OUTPUT_DIR%\networking\%TF_OUTPUTS%"

echo [OK] Modulo networking:
echo      networking\%TF_MAIN%
echo      networking\%TF_VARS%
echo      networking\%TF_OUTPUTS%

:: --- Archivos de módulo: Database MariaDB ---
type nul > "%OUTPUT_DIR%\database\%MARIADB_NAME%\%TF_MAIN%"
type nul > "%OUTPUT_DIR%\database\%MARIADB_NAME%\%TF_VARS%"
type nul > "%OUTPUT_DIR%\database\%MARIADB_NAME%\%TF_OUTPUTS%"

echo [OK] Modulo database\%MARIADB_NAME%:
echo      database\%MARIADB_NAME%\%TF_MAIN%
echo      database\%MARIADB_NAME%\%TF_VARS%
echo      database\%MARIADB_NAME%\%TF_OUTPUTS%

:: --- Archivos de módulo: Database PostgreSQL ---
type nul > "%OUTPUT_DIR%\database\%POSTGRESQL_NAME%\%TF_MAIN%"
type nul > "%OUTPUT_DIR%\database\%POSTGRESQL_NAME%\%TF_VARS%"
type nul > "%OUTPUT_DIR%\database\%POSTGRESQL_NAME%\%TF_OUTPUTS%"

echo [OK] Modulo database\%POSTGRESQL_NAME%:
echo      database\%POSTGRESQL_NAME%\%TF_MAIN%
echo      database\%POSTGRESQL_NAME%\%TF_VARS%
echo      database\%POSTGRESQL_NAME%\%TF_OUTPUTS%

:: --- Archivos de módulo: Compute ---
type nul > "%OUTPUT_DIR%\compute\%TF_MAIN%"
type nul > "%OUTPUT_DIR%\compute\%TF_VARS%"
type nul > "%OUTPUT_DIR%\compute\%TF_OUTPUTS%"
type nul > "%OUTPUT_DIR%\compute\%TF_USER_DATA%"

echo [OK] Modulo compute:
echo      compute\%TF_MAIN%
echo      compute\%TF_VARS%
echo      compute\%TF_OUTPUTS%
echo      compute\%TF_USER_DATA%

:: --- Archivo de entorno ---
type nul > "%OUTPUT_DIR%\environments\%ENVIRONMENT%\%TF_TFVARS%"

echo [OK] Entorno:
echo      environments\%ENVIRONMENT%\%TF_TFVARS%

:: ======================== ARCHIVOS AUXILIARES ================================

echo.
echo [PASO 3/3] Creando archivos auxiliares...

:: --- .gitignore (este sí lleva contenido porque es infraestructura del repo, no IaC) ---
(
echo # Terraform state
echo *.tfstate
echo *.tfstate.*
echo .terraform/
echo .terraform.lock.hcl
echo crash.log
echo override.tf
echo override.tf.json
echo *_override.tf
echo *_override.tf.json
echo.
echo # Secretos - NUNCA commitear
echo *.auto.tfvars
echo terraform.tfvars
echo.
echo # IDE
echo .vscode/
echo .idea/
) > "%OUTPUT_DIR%\.gitignore"

echo [OK] .gitignore creado.

:: --- README.md vacío (el contenido lo genera SKILL.md) ---
type nul > "%OUTPUT_DIR%\README.md"

echo [OK] README.md creado (vacio, contenido generado por SKILL.md).

:: ======================== RESUMEN ===========================================

echo.
echo ============================================================================
echo   SCAFFOLD COMPLETADO EXITOSAMENTE
echo ============================================================================
echo.
echo   Proyecto:       %PROJECT_NAME%
echo   Prefijo:        %PROJECT_PREFIX%
echo   Proveedor:      %CLOUD_PROVIDER%
echo   Entorno:        %ENVIRONMENT%
echo   Ubicacion:      %OUTPUT_DIR%
echo.
echo   Microservicios: %MS_1_NAME%, %MS_2_NAME%, %MS_3_NAME%
echo.
echo   Estructura creada:
echo.
echo   %PROJECT_NAME%\
echo   +-- %TF_PROVIDERS%
echo   +-- %TF_BACKEND%
echo   +-- %TF_MAIN%
echo   +-- %TF_VARS%
echo   +-- %TF_OUTPUTS%
echo   +-- %TF_TFVARS%
echo   +-- .gitignore
echo   +-- README.md
echo   +-- networking\
echo   ^|   +-- %TF_MAIN%
echo   ^|   +-- %TF_VARS%
echo   ^|   +-- %TF_OUTPUTS%
echo   +-- database\
echo   ^|   +-- %MARIADB_NAME%\
echo   ^|   ^|   +-- %TF_MAIN%
echo   ^|   ^|   +-- %TF_VARS%
echo   ^|   ^|   +-- %TF_OUTPUTS%
echo   ^|   +-- %POSTGRESQL_NAME%\
echo   ^|       +-- %TF_MAIN%
echo   ^|       +-- %TF_VARS%
echo   ^|       +-- %TF_OUTPUTS%
echo   +-- compute\
echo   ^|   +-- %TF_MAIN%
echo   ^|   +-- %TF_VARS%
echo   ^|   +-- %TF_OUTPUTS%
echo   ^|   +-- %TF_USER_DATA%
echo   +-- environments\
echo       +-- %ENVIRONMENT%\
echo           +-- %TF_TFVARS%
echo.
echo   Total archivos: 21 (20 vacios + 1 .gitignore)
echo.
echo   SIGUIENTE PASO: Ejecutar el SKILL.md de iac-migration-reviewer
echo   para que Claude Code genere el contenido de cada archivo .tf
echo   basado en el analisis del proyecto CDK origen.
echo.
echo ============================================================================

:END
endlocal
\r