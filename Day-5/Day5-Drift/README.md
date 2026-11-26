# Day-5 Drift

## Requirement

Provision a single AWS EC2 instance to demonstrate **Terraform configuration drift** — i.e. what happens when a resource's real-world state (changed manually, e.g. via the AWS Console/CLI) no longer matches the state Terraform has recorded, and how `terraform plan`/`refresh` detects and reports that difference.

## Implementation

### Provider (`main.tf`)
- Configures the `aws` provider, region hardcoded to `us-east-1`.

### Resources (`main.tf`)
- **EC2 Instance** `aws_instance.terraform-drift-demo`:
  - `ami` — `ami-0aacbf72109c53c0c`
  - `instance_type` — `t2.micro`
  - `tags` — `Name = "MyEC2Instance"`, `Environment = "Development"`
  - `disable_api_termination` is present but commented out, left as an example of an attribute that can be toggled to reproduce drift (e.g. enabling it outside Terraform, then changing it back, or vice versa).

### Demonstrating drift
1. `terraform init && terraform apply` to create the instance.
2. Manually change the instance outside Terraform (AWS Console/CLI) — e.g. edit a tag, change the instance type, or toggle termination protection.
3. Run `terraform plan` (or `terraform plan -refresh-only`) — Terraform detects the out-of-band change and shows the diff between the real infrastructure and the last-known state, without the user having edited `main.tf`.
4. `terraform apply` either reverts the drift back to the declared configuration, or the configuration can be updated to match reality and re-applied.
