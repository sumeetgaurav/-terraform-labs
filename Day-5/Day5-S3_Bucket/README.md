# Day 5 - Terraform S3 Bucket

## Requirement

Provision an AWS S3 bucket using Terraform, with the bucket name, AWS region,
and environment tag supplied as configurable input variables instead of being
hardcoded.

## Files

| File                 | Purpose                                                              |
|-----------------------|-----------------------------------------------------------------------|
| `provider.tf`         | Configures the AWS provider and region (via `var.region`).            |
| `variables.tf`        | Declares input variables: `bucket_name`, `region`, `environment`.     |
| `terraform.tfvars`    | Supplies values for the declared variables.                           |
| `main.tf`              | Defines the `aws_s3_bucket` resource and its tags.                    |

## Implementation

**provider.tf** sets up the AWS provider, reading the region from `var.region`:

```hcl
provider "aws" {
  region = var.region
}
```

**variables.tf** declares the inputs the configuration needs:

```hcl
variable "bucket_name" {
  type        = string
  description = "The name of the S3 bucket to create"
}

variable "region" {
  type        = string
  description = "The AWS region where the S3 bucket will be created"
}

variable "environment" {
  type        = string
  description = "The environment for the S3 bucket (e.g., Development, Production)"
}
```

**terraform.tfvars** provides the actual values:

```hcl
bucket_name = "sumeet-v1-bucket"
region      = "us-east-1"
environment = "Development"
```

> Note: S3 bucket names must be globally unique across all AWS accounts, and
> must not contain spaces or special characters.

**main.tf** creates the bucket and tags it with its name and environment:

```hcl
resource "aws_s3_bucket" "my_s3_bucket" {
  bucket = var.bucket_name
  tags = {
    Name        = var.bucket_name
    Environment = "Development"
  }
}
```

> Note: The `Environment` tag is currently hardcoded to `"Development"`. To
> make it fully driven by the tfvars file, change it to `var.environment`.

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) installed.
- An AWS account with credentials configured (one of):
  - `aws configure` (AWS CLI), or
  - Environment variables `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY`.

## Commands

Run these from this directory (`Day-5/Day5-S3_Bucket`):

```powershell
# Initialize Terraform and download the AWS provider plugin
terraform init

# Validate the configuration syntax
terraform validate

# Preview the changes Terraform will make
terraform plan

# Create the S3 bucket
terraform apply

# (optional) Apply without an interactive confirmation prompt
terraform apply -auto-approve

# View the current state
terraform show

# Destroy the bucket when no longer needed
terraform destroy
```

## Verify

```powershell
aws s3 ls | findstr sumeet-v1-bucket
```
