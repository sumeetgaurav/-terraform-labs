# Day-1 — Terraform AWS EC2 with Variables

This folder contains a basic Terraform configuration that provisions AWS EC2 instance(s) using input variables for all configurable values.

## Files

| File | Purpose |
|---|---|
| `providers.tf` | Declares the AWS provider and region. |
| `variables.tf` | Declares all input variables and their default values. |
| `main.tf` | Declares the `aws_instance` resource built from those variables. |

## Requirement

Provision one or more EC2 instances where every configurable value — instance count, AMI, instance type, name tag, security group name, and key pair name — is parameterized through variables instead of being hard-coded in the resource block.

## Implementation

### 1. `providers.tf` — AWS provider

```hcl
provider "aws" {
  region = "us-east-1"
}
```

Configures the AWS provider to operate in the `us-east-1` region.

### 2. `variables.tf` — input variables

```hcl
variable "instance_count" {
  description = "count of instances"
  type        = number
  default     = 2
}

variable "instance_ami" {
  description = "instance ami"
  type        = string
  default     = "ami-0aacbf72109c53c0c"
}

variable "instance_type" {
  description = "*"
  type        = string
  default     = "t2.micro"
}

variable "instance_name" {
  description = "*"
  type        = string
  default     = "terraform-server"
}

variable "security_group_name" {
  description = "*"
  type        = string
  default     = "sg_security_group"
}
variable "key_pair_name" {
  description = "*"
  type        = string
  default     = "sg_security_key"
}
```

| Variable | Type | Default | Purpose |
|---|---|---|---|
| `instance_count` | number | `2` | Number of EC2 instances to create. |
| `instance_ami` | string | `ami-0aacbf72109c53c0c` | AMI ID used for the instance(s). |
| `instance_type` | string | `t2.micro` | EC2 instance type. |
| `instance_name` | string | `terraform-server` | Value for the instance `Name` tag. |
| `security_group_name` | string | `sg_security_group` | Name of the security group to associate (declared but not yet referenced in `main.tf`). |
| `key_pair_name` | string | `sg_security_key` | Name of the key pair to associate (declared but not yet referenced in `main.tf`). |

### 3. `main.tf` — EC2 instance resource

```hcl
resource "aws_instance" "my_ec2_instance" {

  count        = var.instance_count
  ami           = var.instance_ami
  instance_type = var.instance_type
  vpc_security_group_ids = [aws_security_group.my_security_group.id]
  key_name = aws_key_pair.my_key_pair.key_name

  tags = {
    Name = var.instance_name
  }
}
```

- `count = var.instance_count` creates `instance_count` (default `2`) copies of the instance.
- `ami` and `instance_type` are taken directly from `var.instance_ami` / `var.instance_type`.
- `vpc_security_group_ids` references `aws_security_group.my_security_group.id`, and `key_name` references `aws_key_pair.my_key_pair.key_name` — **neither `aws_security_group.my_security_group` nor `aws_key_pair.my_key_pair` is defined anywhere in this folder's `.tf` files**, even though `security_group_name` and `key_pair_name` variables exist for that purpose. As it stands, running this configuration will fail with a "reference to undeclared resource" error until those two resources are added.
- `tags.Name` is set from `var.instance_name` for every created instance (all instances will share the same `Name` tag value since `count.index` is not used).

## Commands

Run these from inside the `Day-1` directory.

```bash
# Initialize the working directory and download the AWS provider
terraform init

# Validate the configuration syntax
terraform validate

# Preview the changes Terraform will make
terraform plan

# Apply the configuration and provision the resources
terraform apply

# Apply without an interactive approval prompt
terraform apply -auto-approve
```

Override any variable's default at apply time:

```bash
terraform apply -var="instance_count=3" -var="instance_type=t2.small"
```

Tear down the provisioned resources:

```bash
terraform destroy
```
