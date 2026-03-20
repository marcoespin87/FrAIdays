import { Construct } from 'constructs';
import * as ec2 from 'aws-cdk-lib/aws-ec2';
import * as cdk from 'aws-cdk-lib/core';

export interface MicroserviceProps {
  serviceName: string;
  environment: string;
  vpc: ec2.IVpc;
  subnet: ec2.ISubnet;
  instanceType?: string;
  amiId: string;
  environmentVariables?: { [key: string]: string };
}

export class Microservice extends Construct {
  public readonly instance: ec2.CfnInstance;
  public readonly instanceId: string;

  constructor(scope: Construct, id: string, props: MicroserviceProps) {
    super(scope, id);

    // Generar user_data con las variables de entorno
    const envVars = props.environmentVariables || {};
    const envExports = Object.entries(envVars)
      .map(([key, value]) => `export ${key}="${value}"`)
      .join('\n');

    const userData = `#!/bin/bash
# Script de inicialización para el microservicio ${props.serviceName}

# Exportar variables de entorno para la conexión a base de datos
${envExports}

echo "Microservicio ${props.serviceName} configurado correctamente"
`;

    // Instancia EC2 para el microservicio
    this.instance = new ec2.CfnInstance(this, 'Instance', {
      imageId: props.amiId,
      instanceType: props.instanceType ?? 't2.micro',
      subnetId: props.subnet.subnetId,
      userData: cdk.Fn.base64(userData),
      tags: [
        { key: 'Name', value: `${props.serviceName}-ec2` },
        { key: 'Environment', value: props.environment },
      ],
    });

    this.instanceId = this.instance.ref;
  }
}
