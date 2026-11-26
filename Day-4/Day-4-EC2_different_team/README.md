# Terraform Multi-Environment Setup

Using separate `.tfvars` files for each environment (team), and then checking the Terraform state.

## 1. Folder layout

```
day4/
├── main.tf            # EC2 resource definition
├── variables.tf       # variable declarations
├── dev-team.tfvars    # values for dev
├── test-team.tfvars   # values for test
└── prod-team.tfvars   # values for prod
```

The same code (`main.tf`) is reused for every environment. Only the values change: each team has its own `.tfvars` file with things like instance type, count and tags.

## 2. Applying with one team's values

```
terraform apply --auto-approve -var-file="dev-team.tfvars"
```

| Flag | What it does |
|---|---|
| `-var-file="dev-team.tfvars"` | Loads all the variable values from the dev file. `.tfvars` files with custom names aren't loaded automatically, so you have to pass them this way. |
| `--auto-approve` | Skips the yes prompt and applies right away. It's handy in CI/CD, but be careful with it in prod. |

```
terraform state list
```

This lists every resource Terraform is tracking. The output is `aws_instance.my_ec2_instance[0]`, read as:

| Part | Meaning |
|---|---|
| `aws_instance` | The resource type |
| `my_ec2_instance` | The name you gave it in `main.tf` |
| `[0]` | The index, which shows the resource uses count. `[0]` is the first instance. |

```
terraform state show aws_instance.my_ec2_instance[0]
```

This shows every attribute of that instance: ID, AMI, instance type, public/private IP, tags and so on.

## 3. Destroying the dev resources

```
terraform destroy --auto-approve -var-file="dev-team.tfvars"
```

| Part | What it does |
|---|---|
| `terraform destroy` | Deletes every resource recorded in the current state file. Here that's `aws_instance.my_ec2_instance[0]`. |
| `-var-file="dev-team.tfvars"` | Passes the same values you used for apply. Terraform needs them to evaluate the configuration, especially for variables that have no default, so always destroy with the same var-file you applied with. |
| `--auto-approve` | Skips the yes confirmation and deletes right away. Be careful: it can't be undone. |

## Key point for interviews

If you apply `dev-team.tfvars` and then `test-team.tfvars` from the same folder, they share one state file. The test apply will change or replace the dev instance instead of creating a separate one. To keep environments properly separate, use Terraform workspaces:

```
terraform workspace new dev
terraform apply -var-file="dev-team.tfvars"
```
