# Terraform Project Analysis

## Requirement

Provision EC2 instances on AWS where the **number of instances, AMI, instance type,
name, and environment tag differ per team/environment** (dev, QA, prod), without
duplicating Terraform code for each environment.

## Implementation

### `provider.tf`
Configures the AWS provider. The region is parameterized via `var.region` instead of
being hardcoded, so it can change per environment too.

### `variables.tf`
Declares 6 typed variables with **no defaults**, which forces every value to come from
a `.tfvars` file at apply time:

| Variable | Type | Purpose |
|---|---|---|
| `instance_count` | number | how many EC2 instances to create |
| `instance_ami` | string | AMI ID (OS image) |
| `instance_type` | string | EC2 size (t2.small, t2.medium, t2.large) |
| `instance_name` | string | base Name tag |
| `environment_name` | string | Environment tag value |
| `region` | string | AWS region |

### `main.tf`
A single `aws_instance` resource block, fully parameterized:

- `count = var.instance_count` — the key mechanism. One resource block expands into
  N instances.
- `tags.Name = "${var.instance_name}-${count.index + 1}"` — appends a 1-based suffix
  so each instance in the `count` loop gets a unique Name tag (e.g. `...Dev-1`,
  `...Dev-2`); without it every instance would share an identical tag.
- `tags.Environment = var.environment_name` — environment classification tag.

### `*.tfvars` files
One per team, supplying the actual values for the shared config:

| File | Count | AMI | Type | Environment |
|---|---|---|---|---|
| `dev-team.tfvars` | 2 | Amazon Linux AMI | t2.small | Dev-Server |
| `qa-team.tfvars` | 2 | Ubuntu AMI | t2.medium | QA-Server |
| `prod-team.tfvars` | 1 | Ubuntu AMI | t2.large | Production-Server |

> Note: `prod-team.tfvars` still sets `instance_name = "Ubuntu- QA Environment"` —
> looks like a copy-paste leftover from the QA file.

**Design pattern:** one reusable config (`main.tf` + `variables.tf`) → many
`-var-file` value sets, with `count` driving the per-team instance fan-out.

## Commands

```bash
# one-time setup
terraform init

# validate syntax / preview changes for a given team
terraform validate
terraform plan -var-file="dev-team.tfvars"

# apply a specific team's config
terraform apply --auto-approve -var-file="dev-team.tfvars"

# inspect what's tracked in state
terraform state list
terraform state show aws_instance.my_ec2_instance[0]

# tear down that team's resources
terraform destroy --auto-approve -var-file="dev-team.tfvars"
```

Swap the filename to `qa-team.tfvars` / `prod-team.tfvars` to target those
environments.

## Important Caveat: Shared State

All three `.tfvars` files share **one state file** in this folder. Applying
`dev-team.tfvars` then `qa-team.tfvars` does **not** create separate infrastructure —
the second apply mutates or replaces what the first created, because Terraform tracks
resources by address (`aws_instance.my_ec2_instance[0..n]`), not by which `.tfvars`
file produced them.

To truly isolate environments, use **workspaces** (one state per workspace):

```bash
terraform workspace new dev
terraform apply -var-file="dev-team.tfvars"

terraform workspace new qa
terraform apply -var-file="qa-team.tfvars"

terraform workspace new prod
terraform apply -var-file="prod-team.tfvars"
```
