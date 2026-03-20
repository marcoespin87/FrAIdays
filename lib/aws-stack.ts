import * as cdk from 'aws-cdk-lib/core';
import { Construct } from 'constructs';
import { Networking } from './constructs/networking';
import { MariaDb } from './constructs/mariadb';
import { PostgreSql } from './constructs/postgresql';
import { Microservice } from './constructs/microservice';

// Archivo principal de CDK para desplegar infraestructura de microservicios
// Infraestructura simplificada: VPC + Subnets + EC2 + RDS (sin IGW, SGs, ECS, ECR, ALBs, CloudWatch)

export interface MicroservicesStackProps extends cdk.StackProps {
  prefix?: string;
  environment?: string;
  vpcCidr?: string;
  availabilityZones?: string[];
  amiId?: string;
  instanceType?: string;
  mariadbUsername?: string;
  mariadbPassword?: string;
  postgresqlUsername?: string;
  postgresqlPassword?: string;
}

export class AwsStack extends cdk.Stack {
  constructor(scope: Construct, id: string, props?: MicroservicesStackProps) {
    super(scope, id, props);

    // Valores por defecto
    const prefix = props?.prefix ?? 'ms';
    const environment = props?.environment ?? 'dev';
    const vpcCidr = props?.vpcCidr ?? '10.0.0.0/16';
    const availabilityZones = props?.availabilityZones ?? ['us-east-2a', 'us-east-2b'];
    const amiId = props?.amiId ?? 'ami-0fb653ca2d3203ac1';
    const instanceType = props?.instanceType ?? 't2.micro';
    const mariadbUsername = props?.mariadbUsername ?? 'admin';
    const mariadbPassword = props?.mariadbPassword ?? 'password123';
    const postgresqlUsername = props?.postgresqlUsername ?? 'postgres';
    const postgresqlPassword = props?.postgresqlPassword ?? 'password123';

    // Módulo de infraestructura de red base (VPC + Subnets)
    const networking = new Networking(this, 'Networking', {
      prefix,
      environment,
      vpcCidr,
      availabilityZones,
    });

    // Base de datos MariaDB
    const mariadb = new MariaDb(this, 'MariaDb', {
      prefix,
      environment,
      vpc: networking.vpc,
      subnets: networking.subnets,
      dbUsername: mariadbUsername,
      dbPassword: mariadbPassword,
    });

    // Base de datos PostgreSQL
    const postgresql = new PostgreSql(this, 'PostgreSql', {
      prefix,
      environment,
      vpc: networking.vpc,
      subnets: networking.subnets,
      dbUsername: postgresqlUsername,
      dbPassword: postgresqlPassword,
    });

    // Microservicio 1: gestionComercios (MariaDB)
    const gestionComercios = new Microservice(this, 'GestionComercios', {
      serviceName: 'gestionComercios',
      environment,
      vpc: networking.vpc,
      subnet: networking.subnets[0],
      instanceType,
      amiId,
      environmentVariables: {
        DB_HOST: mariadb.address,
        DB_PORT: mariadb.port,
        DB_USERNAME: mariadb.username,
        DB_PASSWORD: mariadbPassword,
      },
    });

    // Microservicio 2: banco (MariaDB)
    const banco = new Microservice(this, 'Banco', {
      serviceName: 'banco',
      environment,
      vpc: networking.vpc,
      subnet: networking.subnets[0],
      instanceType,
      amiId,
      environmentVariables: {
        DB_HOST: mariadb.address,
        DB_PORT: mariadb.port,
        DB_USERNAME: mariadb.username,
        DB_PASSWORD: mariadbPassword,
      },
    });

    // Microservicio 3: procesaTransaccion (PostgreSQL)
    const procesaTransaccion = new Microservice(this, 'ProcesaTransaccion', {
      serviceName: 'procesaTransaccion',
      environment,
      vpc: networking.vpc,
      subnet: networking.subnets[1],
      instanceType,
      amiId,
      environmentVariables: {
        DB_HOST: postgresql.address,
        DB_PORT: postgresql.port,
        DB_USERNAME: postgresql.username,
        DB_PASSWORD: postgresqlPassword,
      },
    });

    // ==================== OUTPUTS ====================

    // Outputs para las bases de datos
    new cdk.CfnOutput(this, 'MariaDbEndpoint', {
      description: 'Endpoint para conectarse a MariaDB',
      value: mariadb.endpoint,
    });

    new cdk.CfnOutput(this, 'PostgreSqlEndpoint', {
      description: 'Endpoint para conectarse a PostgreSQL',
      value: postgresql.endpoint,
    });

    // Outputs para los microservicios - IDs de instancias EC2
    new cdk.CfnOutput(this, 'GestionComerciosInstanceId', {
      description: 'ID de la instancia EC2 de Gestión de Comercios',
      value: gestionComercios.instanceId,
    });

    new cdk.CfnOutput(this, 'BancoInstanceId', {
      description: 'ID de la instancia EC2 de Banco',
      value: banco.instanceId,
    });

    new cdk.CfnOutput(this, 'ProcesaTransaccionInstanceId', {
      description: 'ID de la instancia EC2 de Procesamiento de Transacción',
      value: procesaTransaccion.instanceId,
    });
  }
}
