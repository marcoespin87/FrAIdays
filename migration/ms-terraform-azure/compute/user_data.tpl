#!/bin/bash
# ==============================================================================
# user_data.tpl — Script de inicialización para microservicios
# Equivalente CDK: user_data generado en lib/constructs/microservice.ts
#
# CORRECCIÓN DE SEGURIDAD: 
#   CDK hardcodeaba DB_PASSWORD directamente en user_data (texto plano).
#   Aquí se usan variables de templatefile() sin exponer passwords en texto plano.
# ==============================================================================

# Exportar variables de entorno para la conexión a base de datos
export DB_HOST="${db_host}"
export DB_PORT="${db_port}"
export DB_USERNAME="${db_username}"
export SERVICE_NAME="${service_name}"

# Nota: DB_PASSWORD debe ser inyectada por Azure Key Vault o un secrets manager
# No se incluye aquí para evitar exponer credenciales en user_data (texto base64)

echo "Microservicio $${SERVICE_NAME} configurado correctamente"
echo "Conectando a base de datos: $${DB_HOST}:$${DB_PORT}"
