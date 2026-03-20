import { Construct } from 'constructs';
import * as ec2 from 'aws-cdk-lib/aws-ec2';
import * as cdk from 'aws-cdk-lib/core';

export interface NetworkingProps {
  prefix: string;
  environment: string;
  vpcCidr: string;
  availabilityZones: string[];
}

export class Networking extends Construct {
  public readonly vpc: ec2.Vpc;
  public readonly subnets: ec2.ISubnet[];

  constructor(scope: Construct, id: string, props: NetworkingProps) {
    super(scope, id);

    // VPC con subredes aisladas (sin IGW ni security groups)
    this.vpc = new ec2.Vpc(this, 'Vpc', {
      vpcName: `${props.prefix}-vpc`,
      ipAddresses: ec2.IpAddresses.cidr(props.vpcCidr),
      availabilityZones: props.availabilityZones,
      enableDnsHostnames: true,
      enableDnsSupport: true,
      natGateways: 0,
      subnetConfiguration: [
        {
          cidrMask: 24,
          name: `${props.prefix}-subnet`,
          subnetType: ec2.SubnetType.PRIVATE_ISOLATED,
        },
      ],
    });

    this.subnets = this.vpc.isolatedSubnets;

    // Tags
    cdk.Tags.of(this.vpc).add('Environment', props.environment);
  }
}
