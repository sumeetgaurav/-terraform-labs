# Day6 - Securing State File

## Requirement

- Configure Terraform to store its state file remotely in an S3 bucket instead of locally, so the state is secure and shared.
- The `terraform` block (remote state backend configuration) must be defined only in the main `main.tf` file. It is not allowed to be defined in child modules.
- Enable encryption for the state file stored in S3.
- Enable state locking to prevent concurrent modifications to the state file when multiple users or automation processes work with the same Terraform configuration.
- Provision an AWS EC2 instance using this configuration.

## Implementation

### Provider

```hcl
provider "aws" {
  region = "us-east-1"
}
```

Configures the AWS provider to operate in the `us-east-1` region.

### Remote State Backend (S3)

```hcl
terraform {
  backend "s3" {
    bucket         = "s3-terraform-state-file-bucket-v1"
    key            = "dev/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    use_lockfile   = true
  }
}
```

- `bucket` - S3 bucket (`s3-terraform-state-file-bucket-v1`) used to store the state file.
- `key` - Path of the state file inside the bucket (`dev/terraform.tfstate`).
- `region` - Region of the S3 bucket (`us-east-1`).
- `encrypt` - Enables encryption of the state file at rest in S3.
- `use_lockfile` - Enables state locking to prevent concurrent modifications to the state file.

### Resource

```hcl
resource "aws_instance" "local-instance" {
  ami           = "ami-0aacbf72109c53c0c"
  instance_type = "t2.micro"

  tags = {
    Name = "Terraform-Remote-State-File Service"
  }
}
```

Creates an EC2 instance (`t2.micro`) using AMI `ami-0aacbf72109c53c0c`, tagged `Terraform-Remote-State-File Service`.

## Commands

```bash
# Initialize Terraform and configure the S3 backend
terraform init

# Preview the execution plan
terraform plan

# Apply the configuration and provision resources
terraform apply

# Destroy the provisioned resources
terraform destroy
```
