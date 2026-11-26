# Day 4 - EC2 with Attached EBS Volumes (Terraform)

## Requirement

Provision a development environment on AWS consisting of:

- Multiple EC2 instances (count and names driven by a variable map, not hardcoded).
- A security group allowing inbound **SSH (22)** and **HTTP (80)** from anywhere, and all outbound traffic.
- A dedicated, separately-sized **EBS volume** for each EC2 instance, attached to that instance.
- Everything deployed into the **default VPC** and one of its default subnets, so no custom networking has to be created first.

The number of instances and the size of each instance's EBS volume must be configurable without editing the `.tf` files — only the `.tfvars` file should need to change.

## How it is implemented

| File | Purpose |
|---|---|
| `provider.tf` | Configures the AWS provider, region comes from `var.region`. |
| `variables.tf` | Declares all input variables, including the `instances` map used to drive resource creation. |
| `ebs_vol.tfvars` | Supplies the actual values (region, AMI, instance type, key pair, and the `instances` map). |
| `main.tf` | Defines the AWS resources (data sources, security group, EC2 instances, EBS volumes, volume attachments). |

### Resource design

1. **Default VPC / Subnet lookup** — `data "aws_vpc" "default"` and `data "aws_subnets" "default"` read the account's existing default VPC and its subnets, so no VPC/subnet needs to be created.

2. **Security Group** (`aws_security_group.my_security_group`) — allows:
   - Inbound TCP 22 (SSH) from `0.0.0.0/0`
   - Inbound TCP 80 (HTTP) from `0.0.0.0/0`
   - All outbound traffic

3. **Dynamic instance count via `for_each`** — the `instances` variable is a map where each **key** is an instance name and each **value** is the size (GB) of the EBS volume for that instance:
   ```hcl
   instances = {
     dev-1 = 5
     dev-2 = 6
     dev-3 = 7
   }
   ```
   `aws_instance.dev_ec2_instance` uses `for_each = var.instances`, so one EC2 instance is created per map entry (`each.key` becomes the `Name` tag).

4. **Per-instance EBS volume** — `aws_ebs_volume.dev_ebs_volume` also uses `for_each = var.instances`. Each volume:
   - Is sized from `each.value` (the GB count in the map).
   - Is created in the **same availability zone** as its corresponding EC2 instance (`aws_instance.dev_ec2_instance[each.key].availability_zone`), which is required for attachment.

5. **Volume attachment** — `aws_volume_attachment.dev_volume_attachment` links each EBS volume to its matching EC2 instance on device `/dev/xvdf`, again driven by the same `for_each` map so the instance/volume pairing stays consistent.

This design means adding a 4th instance with a 10 GB volume is just one extra line in the `instances` map in `ebs_vol.tfvars` — no changes to `main.tf` are required.

## Prerequisites

- Terraform installed.
- AWS credentials configured (e.g. via `aws configure`, environment variables, or an IAM role) with permission to manage EC2, EBS, and security groups.
- An existing EC2 key pair in the target region matching `key_name` in `ebs_vol.tfvars` (currently `sg_security_key`).

## Usage

### Initialize

```bash
terraform init
```

### Review the plan

```bash
terraform plan -var-file="ebs_vol.tfvars"
```

### Create the infrastructure

```bash
terraform apply -var-file="ebs_vol.tfvars"
```

Add `--auto-approve` to skip the interactive confirmation prompt:

```bash
terraform apply --auto-approve -var-file="ebs_vol.tfvars"
```

### Inspect created resources

```bash
terraform state list
```

### Destroy the infrastructure

```bash
terraform destroy -var-file="ebs_vol.tfvars"
```

Add `--auto-approve` to skip the interactive confirmation prompt:

```bash
terraform destroy --auto-approve -var-file="ebs_vol.tfvars"
```
