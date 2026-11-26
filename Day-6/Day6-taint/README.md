# Day6-taint

## Requirement

Provision AWS infrastructure using Terraform and demonstrate the use of `terraform taint` to force recreation of a resource on the next apply:

- An AWS EC2 instance (`aws_instance.my_ec2_instance`)
  - AMI: `ami-0aacbf72109c53c0c`
  - Instance type: `t2.small`
  - Region: `us-east-1`
  - Tags: `Name = "Tainted EC2 Instance"`, `Environment = "Development"`
- An AWS S3 bucket (`aws_s3_bucket.my_s3_bucket`)
  - Bucket name: `tainted-bucket`
- Output the EC2 instance's public IP (`public_ip`)

## Implementation

Resources are defined in `main.tf`:

- `provider "aws"` configures the AWS provider for region `us-east-1`.
- `resource "aws_instance" "my_ec2_instance"` creates the EC2 instance with the specified AMI, instance type, and tags.
- `resource "aws_s3_bucket" "my_s3_bucket"` creates the S3 bucket.
- `output "public_ip"` exposes `aws_instance.my_ec2_instance.public_ip`.

### Commands

Initialize the working directory (downloads the AWS provider):

```
terraform init
```

Review the execution plan:

```
terraform plan
```

Apply the configuration to create the resources:

```
terraform apply
```

Mark the EC2 instance as tainted so Terraform destroys and recreates it on the next apply:

```
terraform taint aws_instance.my_ec2_instance
```

Re-apply to recreate the tainted resource:

```
terraform apply
```

Destroy the resources when done:

```
terraform destroy
```
