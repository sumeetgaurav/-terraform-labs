# Terraform Workspaces

## What a Workspace Is

A workspace is a separate environment within the same Terraform code. Each workspace keeps its own state file, so you can deploy `dev`, `qa`, and `prod` from one `main.tf` without them overwriting each other.

## Where the State Files Go

Each non-default workspace gets its own folder, and each folder holds that workspace's state file, under `terraform.tfstate.d/`:

```
terraform.tfstate              ← default workspace
terraform.tfstate.d/
  ├── dev/terraform.tfstate
  ├── qa/terraform.tfstate
  └── prod/terraform.tfstate
```

## Workspace Commands

| Command | What it does |
|---|---|
| `terraform workspace list` | Lists workspaces; `*` marks the active one |
| `terraform workspace new <name>` | Creates a workspace and switches to it |
| `terraform workspace show` | Shows the current workspace |
| `terraform workspace select <name>` | Switches to an existing workspace |
| `terraform workspace delete <name>` | Deletes a workspace (it can't be the current one or default, and its state should be empty) |

## The Code (`main.tf`)

- **Provider:** AWS in `us-east-1`.
- **`locals` map:** links each workspace name to an instance size:
  - `dev` → `t2.micro`
  - `qa` → `t2.small`
  - `prod` → `t2.medium`
- **Resource:** one EC2 instance whose settings come from the active workspace:
  - `instance_type = local.instance_type[terraform.workspace]` picks the size from the map.
  - `Name = "${terraform.workspace}-Server"` gives tags like `dev-Server` or `prod-Server`.
- **Outputs:** the active workspace, the instance type actually created, and the type chosen from the map.

## Result

The same code creates differently sized servers depending on the active workspace.

```bash
terraform workspace new dev    # → dev-Server, t2.micro
terraform apply -auto-approve

terraform workspace new prod   # → prod-Server, t2.medium
terraform apply -auto-approve
```

Each environment's server is tracked in its own state file.
