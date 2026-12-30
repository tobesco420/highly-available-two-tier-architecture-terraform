# Highly Available Two-Tier Architecture on AWS Using Terraform

![AWS](https://img.shields.io/badge/Cloud-AWS-orange?logo=amazonaws)
![Terraform](https://img.shields.io/badge/IaC-Terraform-844FBA?logo=terraform)
![Infrastructure](https://img.shields.io/badge/Infrastructure-Two--Tier-blue)
![Region](https://img.shields.io/badge/Region-us--east--1-green)
![Status](https://img.shields.io/badge/Status-Completed-success)

## Table of Contents

- [Project Overview](#project-overview)
- [Architecture Overview](#architecture-overview)
- [Architecture Diagram](#architecture-diagram)
- [Project Screenshots](#project-screenshots)
- [AWS Services Used](#aws-services-used)
- [Network Configuration](#network-configuration)
- [Load Balancer Configuration](#load-balancer-configuration)
- [EC2 Application Instances](#ec2-application-instances)
- [Security Configuration](#security-configuration)
- [Private Subnet Connectivity](#private-subnet-connectivity)
- [VPC Flow Logs](#vpc-flow-logs)
- [Infrastructure as Code with Terraform](#infrastructure-as-code-with-terraform)
- [Deployment and Testing](#deployment-and-testing)
- [Project Structure](#project-structure)
- [Deployment Instructions](#deployment-instructions)
- [Current Limitations](#current-limitations)
- [Challenges and Lessons Learned](#challenges-and-lessons-learned)
- [Future Improvements](#future-improvements)
- [Cleanup](#cleanup)

## Project Overview

In this project, I designed and deployed a highly available two-tier architecture on AWS using Terraform.

The architecture consists of a Virtual Private Cloud (VPC), public and private subnets, distributed across two Availability Zones.

The objective was to build a secure and scalable infrastructure while gaining practical experience in AWS networking, compute services, load balancing, and infrastructure as Code (IaC).

## Architecture Overview

The infrastructure was deployed in the AWS US East (N. Virginia) region (`us-east-1`) across two Availability Zones:

- `us-east-1a`
- `us-east-1b`

The architecture separates internet-facing resources from application resources through public and private subnets.

The Application Load Balancer receives incoming HTTP requests and distributes them across two EC2 application servers deployed in the private subnets.

I deployed a NAT instance that provides outbound internet connectivity for resources in the private subnets, while an S3 Gateway Endpoint enables private access to Amazon S3.

I used VPC Flow Logs to configure and capture network traffic information and deliver the logs to CloudWatch.

## AWS Services Used

| AWS Service | Purpose |
|---|---|
| Amazon VPC | Provides an isolated virtual network for the infrastructure. |
| Amazon EC2 | Hosts the application servers and NAT instance. |
| Application Load Balancer | Distributes incoming HTTP requests across the application servers. |
| Internet Gateway | Enables internet connectivity for resources in the public subnets. |
| NAT Instance | Provides outbound internet access for resources in the private subnets. |
| Amazon S3 Gateway Endpoint | Enables private connectivity to Amazon S3. |
| Amazon CloudWatch | Receives and stores VPC Flow Logs. |
| AWS IAM | Manages permissions required by VPC Flow Logs. |
| Security Groups | Control inbound and outbound traffic between resources. |

## Network Configuration

The infrastructure was deployed inside a custom VPC with the CIDR block `10.20.0.0/16`.

Four subnets were created across two Availability Zones.

| Subnet | CIDR Block | Availability Zone | Type |
|---|---|---|---|
| Public Subnet 1 | 10.20.1.0/24 | us-east-1a | Public |
| Public Subnet 2 | 10.20.2.0/24 | us-east-1b | Public |
| Private Subnet 1 | 10.20.11.0/24 | us-east-1a | Private |
| Private Subnet 2 | 10.20.12.0/24 | us-east-1b | Private |

### Network Components

- I attached Internet Gateway to the VPC to provide internet connectivity to the public subnets.
- Public route tables directed internet-bound traffic to the Internet Gateway.
- Private route tables directed outbound internet traffic through the NAT instance.
- An S3 Gateway Endpoint was associated with the private route table to enable private access to Amazon S3.

## Load Balancer Configuration

An internet-facing Application Load Balancer was deployed in the two public subnets.

I configured the load balancer with:

- An HTTP listener on port 80.
- A target group containing two EC2 application instances.
- Health checks using the root path (`/`).
- Traffic forwarding to healthy registered targets.

The Application Load Balancer distributes incoming requests between the two application servers, allowing both instances to serve application traffic.

The application instances are located in private subnets and are not directly exposed to the internet.

## EC2 Application Instances

I deployed two Amazon EC2 instances across separate Availability Zones within the private subnets.

Both instances use Amazon Linux 2023 and were configured with Apache HTTP Server through EC2 User Data.

Each instance serves a simple web page displaying its server identity:

- App Server 1
- App Server 2

The instances communicate with the Application Load Balancer through HTTP on port 80.

They do not have public IP addresses, ensuring that application traffic is accessed through the load balancer rather than directly from the internet.

## Security Configuration

Security Groups were configured to control traffic between the different infrastructure components.

The following rules were implemented:

| Security Group | Inbound Rules |
|---|---|
| Load Balancer Security Group | HTTP (Port 80) from `0.0.0.0/0` |
| Application Security Group | HTTP (Port 80) from the Load Balancer Security Group |
| NAT Security Group | Traffic from the private subnet CIDR ranges |

The application instances only accept HTTP traffic from the Application Load Balancer Security Group.

This prevents direct external access to the application servers and ensures that incoming application traffic passes through the load balancer.

## Private Subnet Connectivity

Since the application instances were deployed in private subnets, a NAT instance was configured to provide them with outbound internet connectivity. The NAT instance was deployed in a public subnet, with IP forwarding and masquerading enabled to handle traffic originating from the private network.

The private route table directs internet-bound traffic to the NAT instance through its network interface.

An S3 Gateway Endpoint was also configured to allow private subnet resources to access Amazon S3 without routing that traffic through the NAT instance or the public internet.

## VPC Flow Logs

I enabled VPC Flow Logs to capture information about network traffic flowing through the VPC.

The logs were configured to capture all traffic, including accepted and rejected connections, and delivered to Amazon CloudWatch Logs.

An IAM role and associated permissions were created to allow the VPC Flow Logs service to publish log data to CloudWatch.

The CloudWatch Log Group was configured with a seven-day retention period.


## Infrastructure as Code with Terraform

I used Terraform to provision and manage the AWS infrastructure.

The configuration was organised into separate files for provider settings, resource definitions, variables, input values, and outputs. This made the infrastructure easier to manage, modify, and reproduce.

I carried out the deployment using Terraform’s initialization, validation, planning, and application commands.

## Deployment and Testing

After completing the Terraform configuration, the infrastructure was deployed successfully in the us-east-1 region.

The Application Load Balancer DNS name was accessed through a web browser to test application availability.

Both EC2 instances were registered with the target group and reported healthy status.

Repeated requests to the load balancer returned responses from both App Server 1 and App Server 2, confirming that traffic was successfully distributed across the two application instances.

## Architecture Diagram
```mermaid
flowchart TB
    Internet((Internet))
    IGW[Internet Gateway]

    subgraph VPC["AWS VPC - 10.20.0.0/16"]

        subgraph AZ1["Availability Zone: us-east-1a"]
            subgraph PUB1["Public Subnet - 10.20.1.0/24"]
                NAT[NAT Instance<br/>EC2 t3.micro]
            end

            subgraph PRIV1["Private Subnet - 10.20.11.0/24"]
                EC2A[EC2 App Server 1<br/>Amazon Linux 2023 + Apache]
            end
        end

        subgraph AZ2["Availability Zone: us-east-1b"]
            subgraph PUB2["Public Subnet - 10.20.2.0/24"]
            end

            subgraph PRIV2["Private Subnet - 10.20.12.0/24"]
                EC2B[EC2 App Server 2<br/>Amazon Linux 2023 + Apache]
            end
        end

        ALB[Application Load Balancer<br/>Internet-facing - HTTP Port 80]
        TG[Target Group<br/>HTTP Port 80 - Health Check: /]

        RT[Private Route Table]
        S3EP[S3 Gateway Endpoint]

        FLOW[VPC Flow Logs<br/>Traffic Type: ALL]
    end

    CW[Amazon CloudWatch Logs<br/>Retention: 7 Days]

    Internet --> IGW
    IGW --> ALB

    ALB --> TG
    TG --> EC2A
    TG --> EC2B

    EC2A --> RT
    EC2B --> RT
    RT -->|Internet-bound traffic| NAT
    NAT --> IGW

    RT -->|S3 traffic| S3EP
    S3EP --> S3[(Amazon S3)]

    FLOW --> CW
```

## Project Structure

The Terraform configuration is organised into the following files:

| File | Purpose |
|---|---|
| `providers.tf` | Configures the AWS provider and deployment region. |
| `main.tf` | Defines the AWS infrastructure resources. |
| `variables.tf` | Declares input variables used by the configuration. |
| `terraform.tfvars` | Provides values for the declared variables. |
| `outputs.tf` | Defines useful outputs from the deployment. |
| `.gitignore` | Excludes Terraform state files and other sensitive or unnecessary files from version control. |

## Project Screenshots

### VPC Network Screenshots

![VPC Network Configuration](images/Network-configuration.png)

### Application Load Balancer

![Application Load Balancer](images/alb-configuration.png)

### Target Group Health

![Target Group Health](images/target-group-health.png)

### Application Server 1 Reponse

![Application Server 1](images/app-server-1-response.png)

### Application Server 2 Response

![Application Server 2](images/app-server-2-response.png)

### EC2 Application Instances

![EC2 Application Instances](images/ec2-application-1-instance.png)

![EC2 Application Instances](images/ec2-application-2-instance.png)

### NAT Instance

![NAT Instance](images/nat-instance.png)

### S3 Gateway Endpoint

![S3 Gateway Endpoint](images/s3-gateway-endpoint.png)

### VPC Flow Logs

![VPC Flow Logs](images/vpc-flow-logs.png)

## Deployment Instructions

The following instructions explain how to set up and deploy this infrastructure in your own AWS account.

### Prerequisites

Before getting started, ensure you have:

An active AWS account.
AWS CLI installed and configured.
Terraform installed.
Git installed.
Basic familiarity with AWS and Terraform.
1. Clone the Repository

Clone the repository to your local machine:
```
git clone https://github.com/https://github.com/tobesco420/highly-available-two-tier-architecture-terraform.git/highly-available-two-tier-architecture-terraform.git
```
Navigate into the project directory:
```
cd highly-available-two-tier-architecture-terraform
```
2. Configure AWS Credentials

Configure your AWS CLI credentials using:
```
aws configure
```
Provide your AWS access key, secret access key, preferred region (us-east-1), and output format.

Ensure that the configured IAM identity has the necessary permissions to create and manage the AWS resources defined in the Terraform configuration.

3. Configure Terraform Variables

Review variables.tf to understand the input variables required by the configuration.

Create a terraform.tfvars file in the project directory and provide appropriate values for the declared variables.

Note: The terraform.tfvars file is excluded from version control. Do not commit AWS credentials, secrets, or other sensitive information.

4. Initialise Terraform

Download the required provider plugins and initialise the working directory:
```
terraform init
```
5. Validate the Configuration

Check the Terraform configuration for syntax and structural errors:
```
terraform validate
```
6. Review the Execution Plan

Preview the infrastructure changes Terraform intends to make:
```
terraform plan
```
Review the proposed resources and estimated changes before proceeding.

7. Deploy the Infrastructure

Apply the configuration:
```
terraform apply
```
Review the proposed changes and confirm the deployment when prompted.

8. Access the Application

After deployment, retrieve the Application Load Balancer DNS name from the Terraform outputs:
```
terraform output
```
Open the ALB DNS address in a web browser using HTTP.

Repeated requests should return responses from the two application servers.

9. Clean Up

When you no longer need the infrastructure, follow the cleanup instructions provided in the Cleanup section.

Important: AWS resources created through this project may incur charges. Review the resources and their associated costs before deployment.

## Challenges and Lessons Learned

Building this architecture gave me a better understanding of how different AWS networking components work together.

One of the areas I had to spend time understanding was the NAT instance configuration. Getting private instances to access the internet required more than simply launching a NAT instance. I had to understand how IP forwarding, IP masquerading, and route table configurations work together to handle outbound traffic.

I also gained a better understanding of Security Groups and how traffic should flow between resources. Configuring the rules helped me appreciate the importance of restricting access while still allowing the necessary communication between the load balancer, application instances, and NAT instance.

Working with Terraform was another valuable part of the project. Organising the configuration into separate files, defining variables, managing outputs, and deploying the infrastructure helped me understand how Infrastructure as Code makes infrastructure easier to manage and reproduce.

### Future Improvements

There are a few things I would like to build on in future versions of this project.

One of my priorities would be improving the availability of the NAT layer. The current deployment uses a single NAT instance, so having one in each Availability Zone would make the architecture more resilient.

I would also like to introduce HTTPS using AWS Certificate Manager and configure an Auto Scaling Group to make the application tier more adaptable to changing traffic demands.

Another area I intend to explore is better infrastructure monitoring through CloudWatch dashboards and alarms. I would also like to configure AWS Systems Manager so that I can securely manage the private EC2 instances without needing to expose them to the internet.

## Cleanup

After completing the project, the infrastructure can be removed using Terraform.

From the project directory, run:
```
terraform destroy
```
Review the proposed changes and confirm the destruction when prompted.

This removes the AWS resources managed by the Terraform configuration and helps prevent unnecessary costs from leaving resources running.

Important: Before running terraform destroy, ensure you’re using the correct project directory and AWS account. It will delete the infrastructure managed by this Terraform configuration.

## Current Limitations

Although the project demonstrates a multi-AZ application architecture, there are some limitations in the current implementation.

The NAT layer uses a single NAT instance, making it a potential single point of failure for outbound internet connectivity.
The application tier does not currently have a database integration.
HTTPS has not been configured on the Application Load Balancer.
The S3 Gateway Endpoint was deployed, but application-level connectivity through the endpoint was not tested.
Auto Scaling has not been implemented.
These are areas I intend to revisit as I expand my knowledge of AWS networking, compute, databases, and infrastructure automation.

