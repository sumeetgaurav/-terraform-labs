# Multi-Region Resource Creation in Terraform

## Requirement

Create resources in more than one AWS region from a single Terraform configuration.
This is achieved using multiple `provider` blocks for the same provider (`aws`), each
distinguished by an `alias`, and referencing the desired alias from each resource via
the `provider` meta-argument.

## Implementation

### 1. Provider configuration (`provider.tf`)

Two aliased `aws` provider blocks, one per region:

```hcl
provider "aws" {
  alias  = "ap-south-1"
  region = "ap-south-1"
}

provider "aws" {
  alias  = "us-east-1"
  region = "us-east-1"
}
```

### 2. Resources (`main.tf`)

One EC2 instance per region, each pinned to its region via `provider = aws.<alias>`:

```hcl
resource "aws_instance" "mumbai" {
  provider      = aws.ap-south-1
  ami           = "ami-02f853b31ccb5871f"
  instance_type = "t2.micro"
  tags = {
    Name = "Mumbai-Instance-Ubuntu"
  }
}

resource "aws_instance" "virginia" {
  provider      = aws.us-east-1
  ami           = "ami-0aacbf72109c53c0c"
  instance_type = "t2.micro"
  tags = {
    Name = "Virginia-Instance-AmazonLinux"
  }
}
```

| Resource               | Region      | AMI                     | Instance Type | Name Tag                   |
|-------------------------|-------------|--------------------------|----------------|------------------------------|
| `aws_instance.mumbai`   | ap-south-1  | `ami-02f853b31ccb5871f` | t2.micro       | Mumbai-Instance-Ubuntu       |
| `aws_instance.virginia` | us-east-1   | `ami-0aacbf72109c53c0c` | t2.micro       | Virginia-Instance-AmazonLinux|

### 3. Outputs (`output.tf`)

Public IPs of both instances are exposed as outputs:

```hcl
output "public_ip_mumbai" {
  value = aws_instance.mumbai.public_ip
}

output "public_ip_vir" {
  value = aws_instance.virginia.public_ip
}
```

## Commands

```bash
# Initialize the working directory and download the AWS provider
terraform init

# Preview the resources that will be created in both regions
terraform plan

# Create the EC2 instances in ap-south-1 and us-east-1
terraform apply

# Display the public_ip_mumbai and public_ip_vir outputs
terraform output

# Destroy both instances when done
terraform destroy
```
