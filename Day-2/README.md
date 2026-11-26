# Day-2 — Terraform `count` vs `for_each`

This folder contains two independent Terraform configurations that provision EC2 instances on AWS, demonstrating the difference between the `count` meta-argument and the `for_each` meta-argument.

## Files

| File | Purpose |
|---|---|
| `main.tf` | Creates EC2 instances using `count`. |
| `for_each.tf` | Creates EC2 instances using `for_each` (with `locals`). |

> Both files declare their own `provider "aws"` block and their own `data "aws_security_group"` data source. If both files are applied together in this same directory, Terraform will error on duplicate provider/data blocks — they are meant to be run as separate examples.

## Requirement

Provision multiple EC2 instances that:
- Use an existing (pre-created) security group, looked up via a `data` source instead of being hard-coded.
- Use a shared AMI (`ami-0aacbf72109c53c0c`) and key pair (`sg_security_key`).
- Are each given a unique `Name` tag.
- Illustrate how Terraform tracks resource state differently depending on whether `count` or `for_each` is used.

## Implementation

### 1. `main.tf` — using `count`

```hcl
provider "aws" {
  region = "us-east-1"
}

data "aws_security_group" "existing_security_group" {
  name   = "sg_security_group"
  region = "us-east-1"
}

resource "aws_instance" "terraform_server" {
  count                  = 2
  ami                    = "ami-0aacbf72109c53c0c"
  instance_type          = "t2.medium"
  key_name               = "sg_security_key"
  vpc_security_group_ids = [
    data.aws_security_group.existing_security_group.id
  ]

  tags = {
    Name = "sumeet-server-${count.index + 1}" # This will not maintain the state list
  }
}
```

- `count = 2` creates 2 instances of type `t2.medium`.
- Each instance's `Name` tag is derived from `count.index` (`sumeet-server-1`, `sumeet-server-2`).
- Instances are tracked in state by their numeric index (`aws_instance.terraform_server[0]`, `[1]`). As noted in the code comment, this **does not maintain the state list** well — removing/reordering an instance in the middle shifts the index of every instance after it, which Terraform then wants to destroy/recreate.

### 2. `for_each.tf` — using `for_each`

```hcl
provider "aws" {
  region = "us-east-1"
}

data "aws_security_group" "existing_sg" {
  name   = "sg_security_group"
  region = "us-east-1"
}

variable "vm_count" {
  type    = number
  default = 2   # by default it will create 2 VMs
}

locals {
  server_names = [
    for i in range(1, var.vm_count + 1) : "test-server-${i}"
  ]
  # vm_count = 2  →  ["test-server-1", "test-server-2"]
}

resource "aws_instance" "test_servers" {
  for_each               = toset(local.server_names)
  ami                    = "ami-0aacbf72109c53c0c"      # use a valid ap-south-1 AMI
  key_name               = "sg_security_key"
  instance_type          = "t2.micro"
  vpc_security_group_ids = [data.aws_security_group.existing_sg.id]

  tags = {
    Name = each.key       # "test-server-1", "test-server-2"
  }
}

output "server_ids" {
  value = { for name, inst in aws_instance.test_servers : name => inst.id }
}
```

- `variable "vm_count"` makes the number of instances configurable (defaults to `2`).
- The `locals` block computes `server_names`, a list like `["test-server-1", "test-server-2"]`, using a `for` expression over `range(1, var.vm_count + 1)`.
- `for_each = toset(local.server_names)` creates one `aws_instance` per unique name in that set, each of type `t2.micro`.
- Each instance is keyed in state by its **name** (`aws_instance.test_servers["test-server-1"]`), not by a numeric index — so adding, removing, or renaming an entry only affects that specific resource instead of shifting others.
- `output "server_ids"` exposes a map of `server_name => instance_id` for all created instances.

## Commands

Run these from inside the `Day-2` directory, with only one of the two `.tf` files present/active at a time (since both declare the same provider/data block names).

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

For `for_each.tf`, you can override the default instance count:

```bash
# Create 4 instances instead of the default 2
terraform apply -var="vm_count=4"
```

View outputs after apply (only relevant to `for_each.tf`, which defines `server_ids`):

```bash
terraform output
terraform output server_ids
```

Inspect how resources are tracked in state:

```bash
# main.tf (count) — indexed resource addresses
terraform state list
# aws_instance.terraform_server[0]
# aws_instance.terraform_server[1]

# for_each.tf (for_each) — named resource addresses
terraform state list
# aws_instance.test_servers["test-server-1"]
# aws_instance.test_servers["test-server-2"]
```

Tear down the provisioned resources:

```bash
terraform destroy
```
