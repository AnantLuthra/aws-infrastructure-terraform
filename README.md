# AWS Infrastructure with Terraform

This project provisions the AWS networking and EC2 infrastructure for an
application that is configured separately by an Ansible project. Terraform
does not install Docker, Docker Compose, or deploy application containers on
the instance; run your Ansible project after the EC2 instance is available.

## What This Project Creates

- A custom VPC
- A subnet in the configured availability zone
- An Internet Gateway and a default route to the Internet
- A default security group with SSH and application-port access
- An EC2 key pair
- An Amazon Linux EC2 instance with a public IP address

## Project Structure

```text
.
├── main.tf
├── providers.tf
├── variables.tf
├── output.tf
├── terraform.tfvars
└── modules
    ├── subnet
    │   ├── main.tf
    │   ├── variables.tf
    │   └── output.tf
    └── webserver
        ├── main.tf
        ├── variables.tf
        └── output.tf
```

## Terraform Modules

### Subnet module

Creates a subnet, an Internet Gateway, and a route from the VPC's default
route table to the Internet.

### Webserver module

Creates a security group, an EC2 key pair, and an Amazon Linux EC2 instance.
The instance is provisioned without EC2 user data; software installation and
container deployment are handled by Ansible.

## Prerequisites

Install and configure:

- [Terraform](https://developer.hashicorp.com/terraform/downloads)
- AWS CLI credentials
- An AWS account with permissions to create the required resources
- An SSH key pair
- Your separate Ansible project and its prerequisites

Configure AWS credentials with:

```bash
aws configure
```

## Configuration

The repository ignores local Terraform variable files and key files. Before
running Terraform, create a root-level `terraform.tfvars` file with values
appropriate for your environment:

```hcl
vpc_cidr_block      = "10.0.0.0/16"
subnet_cidr_block   = "10.0.10.0/24"
avail_zone          = "ap-south-1b"
env_prefix          = "dev"
my_ip_address       = "YOUR_PUBLIC_IP/32"
instance_type       = "t3.micro"
public_key_location = "/path/to/id_ed25519.pub"
image_name          = "al2023-ami-2023.*-kernel-6.18-*"
```

Create or use the referenced SSH public and private key files. For example:

```text
~/.ssh/id_ed25519.pub
~/.ssh/id_ed25519
```

Set `public_key_location` to the public key's location. Use your public IP
address for `my_ip_address` so SSH access is restricted to your network. Do
not commit `terraform.tfvars`, private keys, or Terraform state files.

## Provision the Infrastructure

Initialize Terraform:

```bash
terraform init
```

Review the changes:

```bash
terraform plan
```

Create the infrastructure:

```bash
terraform apply
```

Get the instance's public IP address:

```bash
terraform output -raw ec2-instance_public_ip
```

## Configure the Instance with Ansible

Once the EC2 instance is available, use its public IP and the matching private
SSH key in your Ansible inventory or connection settings. The SSH login user
for the Amazon Linux instance is `ec2-user`. For example:

```bash
ssh -i /path/to/private-key ec2-user@<INSTANCE_PUBLIC_IP>
```

Run your Ansible playbook according to the Ansible project's instructions.
That project is responsible for installing Docker and Docker Compose,
performing any other host setup, and deploying and running the application
container.

The security group currently allows inbound TCP traffic on port `8080` from
the Internet. Confirm that this matches the port your containerized
application uses, and restrict or change the rule if needed.

## Destroy the Infrastructure

Remove all resources created by Terraform:

```bash
terraform destroy
```

## Security Notes

- Restrict `my_ip_address` to your own public IP.
- Do not allow SSH from `0.0.0.0/0`.
- Do not commit private keys, `terraform.tfvars`, or Terraform state files.
- Port `8080` is currently open to the entire Internet; change this if it is
  not the port your application needs or if it should not be publicly
  reachable.

## Notes

- Terraform does not configure the instance or deploy application containers;
  those tasks belong to the separate Ansible project.
- The `private_key_location` variable is declared but is not currently used by
  the Terraform resources.
