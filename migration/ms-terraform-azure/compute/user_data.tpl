#!/bin/bash
# user_data.tpl — Script de inicialización para ${service_name}
# Equivalente al userData (base64) en AWS CDK ec2.CfnInstance

set -e

# Variables de entorno de base de datos
export DB_HOST="${db_host}"
export DB_PORT="${db_port}"
export DB_USERNAME="${db_username}"

# Persistir variables en /etc/environment (disponibles para todos los procesos)
echo "DB_HOST=${db_host}"       >> /etc/environment
echo "DB_PORT=${db_port}"       >> /etc/environment
echo "DB_USERNAME=${db_username}" >> /etc/environment
echo "SERVICE_NAME=${service_name}" >> /etc/environment

# Log de arranque
echo "[$(date)] Microservicio ${service_name} inicializado. DB: $DB_HOST:$DB_PORT" >> /var/log/ms-init.log
