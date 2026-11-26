# Terraform Workspace Mini Project

This project provisions AWS infrastructure (EC2 instances and S3 buckets) that varies per **Terraform workspace** (`dev`, `qa`, `prod`). Each resource uses `terraform.workspace` with the `count` meta-argument to decide whether it gets created in a given workspace, so a single configuration drives all three environments.

## Requirements / Resource Matrix

| Resource                     | dev              | qa                      | prod                                   |
|-------------------------------|------------------|-------------------------|-----------------------------------------|
| Primary EC2 instance          | ✅ Created        | ❌ Not created (separate QA instance instead) | ✅ Created |
| &nbsp;&nbsp;Region             | us-east-1        | —                       | us-east-1                               |
| &nbsp;&nbsp;Instance type      | t2.micro         | —                       | t2.medium                               |
| QA EC2 instance               | ❌ Not created    | ✅ Created               | ❌ Not created                           |
| &nbsp;&nbsp;Region             | —                | ap-south-1              | —                                        |
| &nbsp;&nbsp;Instance type      | —                | t2.small                | —                                        |
| Extra Ubuntu EC2 instance     | ❌ Not created    | ❌ Not created           | ✅ Created                               |
| &nbsp;&nbsp;Region             | —                | —                       | ap-south-1                              |
| &nbsp;&nbsp;Instance type      | —                | —                       | t2.large                                |
| S3 bucket (prod)              | ❌ Not created    | ❌ Not created           | ✅ Created                               |
| &nbsp;&nbsp;Region             | —                | —                       | us-east-1                               |
| S3 bucket (qa)                | ❌ Not created    | ✅ Created               | ❌ Not created                           |
| &nbsp;&nbsp;Region             | —                | ap-south-1              | —                                        |

## Summary per Workspace

| Workspace | EC2 Instances                                                                 | S3 Bucket            |
|-----------|--------------------------------------------------------------------------------|-----------------------|
| **dev**   | 1x `t2.micro` in `us-east-1`                                                   | None                  |
| **qa**    | 1x `t2.small` in `ap-south-1`                                                  | 1x bucket in `ap-south-1` |
| **prod**  | 1x `t2.medium` in `us-east-1` + 1x `t2.large` Ubuntu instance in `ap-south-1`  | 1x bucket in `us-east-1`  |

## Key Design Points

- **Workspace-driven sizing**: `local.instance_type` maps each workspace (`dev`, `qa`, `prod`) to its EC2 instance type (`t2.micro`, `t2.small`, `t2.medium` respectively).
- **Conditional creation**: Every resource uses `count = <condition> ? 1 : 0` to only exist in the workspace(s) it belongs to. A resource with `count = 0` is simply not created.
- **Multi-region support**: The `provider` meta-argument can't be set conditionally, so resources that must run in `ap-south-1` (the QA instance, QA bucket, and prod's Ubuntu instance) are defined as separate resource blocks using an aliased provider (`aws.ap_south_1`), distinct from the default `us-east-1` provider used for dev/prod's primary instance and the prod bucket.
- **AMIs**: AMI IDs are region-specific; each instance uses an AMI valid for the region it's launched in.

## Outputs

| Output                          | Description                                                                 |
|----------------------------------|-------------------------------------------------------------------------------|
| `active_workspace`               | Name of the currently selected Terraform workspace                          |
| `instance_type`                  | Instance type of the active workspace's primary server                     |
| `selected_Instance_type`         | Instance type looked up from `local.instance_type` for the active workspace |
| `workspace_server_public_ip`     | `"<workspace>: <public_ip>"` of the active workspace's primary server       |
| `prod_ubuntu_server_public_ip`   | `"<workspace>: <public_ip>"` of the extra Ubuntu instance (prod only, `null` otherwise) |

## Usage

```bash
terraform init

terraform workspace new dev
terraform workspace new qa
terraform workspace new prod

terraform workspace select dev
terraform apply

terraform workspace select qa
terraform apply

terraform workspace select prod
terraform apply
```
