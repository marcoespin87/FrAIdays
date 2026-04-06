import { Construct } from 'constructs';
import * as ec2 from 'aws-cdk-lib/aws-ec2';
import * as rds from 'aws-cdk-lib/aws-rds';
import * as cdk from 'aws-cdk-lib/core';

export interface PostgreSqlProps {
  prefix: string;
  environment: string;
  vpc: ec2.IVpc;
  subnets: ec2.ISubnet[];
  dbUsername: string;
  dbPassword: string;
  allocatedStorage?: number;
}

export class PostgreSql extends Construct {
  public readonly endpoint: string;
  public readonly address: string;
  public readonly port: string;
  public readonly username: string;
  public readonly instance: rds.DatabaseInstance;

  constructor(scope: Construct, id: string, props: PostgreSqlProps) {
    super(scope, id);

    // Grupo de subredes para PostgreSQL
    const subnetGroup = new rds.SubnetGroup(this, 'SubnetGroup', {
      subnetGroupName: `${props.prefix}-postgresql-subnet-group`,
      description: `Subnet group for ${props.prefix} PostgreSQL`,
      vpc: props.vpc,
      vpcSubnets: { subnets: props.subnets },
    });

    // Grupo de parámetros para PostgreSQL
    const parameterGroup = new rds.ParameterGroup(this, 'ParameterGroup', {
      engine: rds.DatabaseInstanceEngine.postgres({
        version: rds.PostgresEngineVersion.VER_14_17,
      }),
      description: `Parameter group for ${props.prefix} PostgreSQL`,
      parameters: {
        client_encoding: 'utf8',
      },
    });

    // Instancia RDS para PostgreSQL
    this.instance = new rds.DatabaseInstance(this, 'Instance', {
      instanceIdentifier: `${props.prefix}-postgresql`,
      engine: rds.DatabaseInstanceEngine.postgres({
        version: rds.PostgresEngineVersion.VER_14_17,
      }),
      instanceType: ec2.InstanceType.of(
        ec2.InstanceClass.T3,
        ec2.InstanceSize.SMALL
      ),
      allocatedStorage: props.allocatedStorage || 20,
      storageType: rds.StorageType.GP2,
      credentials: rds.Credentials.fromPassword(
        props.dbUsername,
        cdk.SecretValue.unsafePlainText(props.dbPassword)
      ),
      parameterGroup: parameterGroup,
      subnetGroup: subnetGroup,
      publiclyAccessible: false,
      removalPolicy: cdk.RemovalPolicy.DESTROY,
      deleteAutomatedBackups: true,
      vpc: props.vpc,
      vpcSubnets: { subnets: props.subnets },
    });

    this.endpoint = this.instance.dbInstanceEndpointAddress + ':' + this.instance.dbInstanceEndpointPort;
    this.address = this.instance.dbInstanceEndpointAddress;
    this.port = this.instance.dbInstanceEndpointPort;
    this.username = props.dbUsername;

    // Tags
    cdk.Tags.of(this).add('Name', `${props.prefix}-postgresql`);
    cdk.Tags.of(this).add('Environment', props.environment);
  }
}
