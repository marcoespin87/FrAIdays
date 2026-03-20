@echo off
chcp 65001 >nul 2>&1
setlocal EnableDelayedExpansion

:: ============================================================================
:: SCAFFOLD TERRAFORM AZURE - Generador de estructura IaC
:: Migración AWS CDK → Terraform (Azure)
::
:: Crea carpetas y archivos vacíos. El contenido de cada .tf lo genera
:: el prompt de iac-migration-reviewer via Claude Code.
:: ============================================================================

:: ======================== VARIABLES GLOBALES ================================
set "PROJECT_PREFIX=ms"
set "PROJECT_NAME=%PROJECT_PREFIX%-terraform-azure"
set "ENVIRONMENT=dev"

set "MARIADB_NAME=%PROJECT_PREFIX%-mariadb"
set "POSTGRESQL_NAME=%PROJECT_PREFIX%-postgresql"

set "TF_MAIN=main.tf"
set "TF_VARS=variables.tf"
set "TF_OUTPUTS=outputs.tf"
set "TF_PROVIDERS=providers.tf"
set "TF_TFVARS=terraform.tfvars"
set "TF_BACKEND=backend.tf"
set "TF_USER_DATA=user_data.tpl"

set "OUTPUT_DIR=%~dp0..\..\%PROJECT_NAME%"

:: ======================== VALIDACIONES ======================================

echo.
echo ============================================================================
echo   SCAFFOLD TERRAFORM AZURE
echo   Proyecto: %PROJECT_NAME% / Entorno: %ENVIRONMENT%
echo ============================================================================
echo.

if exist "%OUTPUT_DIR%" (
    set /p "OVERWRITE=El directorio ya existe. Sobrescribir? (s/n): "
    if /i "!OVERWRITE!" neq "s" (
        echo Operacion cancelada.
        goto :END
    )
    rmdir /s /q "%OUTPUT_DIR%"
)

:: ======================== CREACION DE ESTRUCTURA ============================

echo Creando estructura de directorios y archivos...

:: Directorios
mkdir "%OUTPUT_DIR%" 2>nul
if %ERRORLEVEL% neq 0 (
    echo [ERROR] No se pudo crear: %OUTPUT_DIR%
    goto :END
)
for %%D in (networking, database\%MARIADB_NAME%, database\%POSTGRESQL_NAME%, compute, environments\%ENVIRONMENT%) do (
    mkdir "%OUTPUT_DIR%\%%D" 2>nul
)

:: Archivos raiz
for %%F in (%TF_PROVIDERS%, %TF_BACKEND%, %TF_MAIN%, %TF_VARS%, %TF_OUTPUTS%, %TF_TFVARS%, README.md) do (
    type nul > "%OUTPUT_DIR%\%%F"
)

:: Modulos (main, vars, outputs)
for %%M in (networking, database\%MARIADB_NAME%, database\%POSTGRESQL_NAME%, compute) do (
    for %%F in (%TF_MAIN%, %TF_VARS%, %TF_OUTPUTS%) do (
        type nul > "%OUTPUT_DIR%\%%M\%%F"
    )
)

:: Archivos especiales
type nul > "%OUTPUT_DIR%\compute\%TF_USER_DATA%"
type nul > "%OUTPUT_DIR%\environments\%ENVIRONMENT%\%TF_TFVARS%"

:: .gitignore (unico archivo con contenido)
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

:: ======================== RESUMEN ===========================================

echo.
echo [OK] Scaffold completado: %OUTPUT_DIR%
echo.
echo   %PROJECT_NAME%\
echo   +-- providers.tf, backend.tf, main.tf, variables.tf, outputs.tf, terraform.tfvars
echo   +-- .gitignore, README.md
echo   +-- networking\        (main, vars, outputs)
echo   +-- database\%MARIADB_NAME%\   (main, vars, outputs)
echo   +-- database\%POSTGRESQL_NAME%\ (main, vars, outputs)
echo   +-- compute\           (main, vars, outputs, user_data.tpl)
echo   +-- environments\%ENVIRONMENT%\  (terraform.tfvars)
echo.
echo   Total: 21 archivos (20 vacios + 1 .gitignore)
echo   Siguiente: ejecutar el prompt de iac-migration-reviewer para generar contenido.
echo.

:END
endlocal
