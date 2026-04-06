#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib/core';
import { AwsStack } from '../lib/aws-stack';

const app = new cdk.App();
new AwsStack(app, 'MicroservicesStack', {
  env: { region: 'us-east-2' },

  // Configuración de la infraestructura
  prefix: 'ms',
  environment: 'dev',
  vpcCidr: '10.0.0.0/16',
  availabilityZones: ['us-east-2a', 'us-east-2b'],
  amiId: 'ami-0fb653ca2d3203ac1',
  instanceType: 't2.micro',
  mariadbUsername: 'admin',
  mariadbPassword: 'password123',
  postgresqlUsername: 'postgres',
  postgresqlPassword: 'password123',
});
