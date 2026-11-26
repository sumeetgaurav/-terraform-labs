# Terraform Import

## What It Is

`terraform import` takes a resource that already exists in AWS (one someone made by hand in the Console) and records it in your state file, so Terraform manages it from then on.

Terraform Import shows how Terraform manages itself when an `AWS_EC2_Instance` is created manually in the AWS Console.

## Requirements

Terraform needs two things:

1. **A resource address in your code**, such as `aws_instance.my_server`. This is where the resource will be recorded in state.
2. **The real resource's ID in AWS**, such as an instance ID like `i-0abc123...`.

Syntax:

```
terraform import <resource_type>.<name> <real_resource_id>
```

## Example: Import a Hand-Made EC2 Instance

### Step 1 — Create the resource manually

Create the server by hand in the AWS Console and copy its Instance ID, for example `i-0918fbb6484439730`.

### Step 2 — Write an empty resource block

In `main.tf`:

```hcl
provider "aws" {
    region= "us-east-1"
}

resource "aws_instance" "my_server" {
  # leave empty for now
}
```

### Step 3 — Run the import

```
terraform import aws_instance.my_server i-0a1b2c3d4e5f67890
```

### Step 4 — Check the state

```
terraform state list
# aws_instance.my_server

terraform state show aws_instance.my_server
# shows ami, instance_type, tags, etc.
```

### Step 5 — Fill in main.tf using the values from `state show`

```hcl
resource "aws_instance" "my_server" {
  ami           = "ami-0abcd1234efgh5678"
  instance_type = "t2.micro"
  tags = {
    Name = "dev-server"
  }
}
```

### Step 6 — Run terraform plan

```
terraform plan
```

The goal is to see **"No changes."** That means your code, the state file, and AWS all match. If the plan shows changes, keep adjusting `main.tf` until they're gone.

## Key Points

- Import only updates the state file. With the classic command, you still write the code yourself.
- It handles one resource per command. Ten resources means ten import commands, which is why Terraformer is used for bulk imports.
- The ID format depends on the resource type. EC2 uses an instance ID, S3 uses a bucket name, a security group uses `sg-xxxx`, and so on. Each resource's Terraform Registry page lists its import format at the bottom.
- Skipping Step 5 is dangerous. If the code doesn't match, `terraform apply` may try to change or even replace the real resource.

## Import vs. Refresh

| | `terraform refresh` | `terraform import` |
|---|---|---|
| Resource already in state? | Yes | No |
| What it does | Updates state to match AWS | Adds an untracked resource to state |
| Use case | Someone changed a managed resource by hand | Someone created a resource outside Terraform |

## Interview One-Liner

> "`terraform import` brings existing infrastructure under Terraform management by mapping a real resource ID to a resource address in the state file. It doesn't generate code (unless you use `-generate-config-out` with import blocks), and it works one resource at a time. For bulk imports, tools like Terraformer are used."
