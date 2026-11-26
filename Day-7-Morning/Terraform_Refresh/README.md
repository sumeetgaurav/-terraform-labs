# Terraform Refresh

## Requirement

Terraform creates a server named `Sumeet-Server`, and the state file records `Sumeet-Server`.
Someone then renames it to `dev-server` by hand in the AWS Console (i.e., outside of Terraform).

**Question:** Does `terraform refresh` set the state file to `Sumeet-Server` or `dev-server`?

## Implementation

`main.tf` provisions an EC2 instance on AWS:

```hcl
provider "aws" {
  region = "us-east-1"
}
resource "aws_instance" "my_ec2_instance" {

  ami           = "ami-0aacbf72109c53c0c"
  instance_type = "t2.small"

  tags = {
    Name        = "Sumeet-Server"
    Environment = "Development"
  }
}

output "public_ip" {
  value = aws_instance.my_ec2_instance.public_ip
}
```

### Commands

```powershell
# Initialize the working directory and download the AWS provider
terraform init

# Preview the resources that will be created
terraform plan

# Create the EC2 instance (confirm with 'yes')
terraform apply

# Refresh the state file to match real infrastructure (deprecated)
terraform refresh

# Preferred replacement: shows changes before writing them to state
terraform apply -refresh-only
```

## Answer

`dev-server`.

`terraform refresh` reads the real infrastructure and updates the state file to match it. It doesn't change AWS, and it doesn't change your code.

Your `main.tf` still says `kastro-server`, so the next `terraform plan` will show drift and offer to rename the server back.

> **Note:** In newer Terraform versions, `terraform refresh` is deprecated. Use `terraform apply -refresh-only` instead, because it shows you the changes before writing them to state.
