# 🚀 Terraform Learning Lab

A day-by-day, hands-on journey through **Terraform on AWS** — from the first `provider` block to multi-region deployments, remote state, workspaces, and drift detection.

Every folder is a self-contained mini-project with its own `.tf` files and its own `README.md` explaining the requirement, the implementation, and the exact commands to run it.

[![Terraform](https://img.shields.io/badge/Terraform-1.17-844FBA?logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform)
[![AWS](https://img.shields.io/badge/Cloud-AWS-FF9900?logo=amazonaws&logoColor=white)](https://aws.amazon.com/)
[![Status](https://img.shields.io/badge/Status-Learning%20in%20Progress-brightgreen)]()

---

## 📁 Repository Structure

```
Terraform/
├── terrraform_installation          # How to install Terraform on Amazon Linux
│
├── Day-1/                           # Variables 101
├── Day-2/                           # count vs for_each
├── Day-3/                           # Lists, maps, sets & built-in functions
│   └── Day-3-EC2/                   # Parameterized EC2 (count-ready)
├── Day-4/                           # Multi-environment configs
│   ├── Day4-Basic_EC2/
│   ├── Day-4-EBS/                   # EC2 + EBS volumes via for_each
│   └── Day-4-EC2_different_team/    # One config, many .tfvars
├── Day-5/                           # Networking, storage & drift
│   ├── Day5-Drift/
│   ├── Day5-S3_Bucket/
│   └── Day-5-VPC/                   # Public/private subnets, IGW, route tables
├── Day-6/                           # State management
│   ├── Day6-Local_Block/
│   ├── Day6-Securing_State_File/    # Remote S3 backend, encryption, locking
│   └── Day6-taint/                  # terraform taint
└── Day-7-Morning/                   # Advanced operations
    ├── MultiRegion_in_Terraform/    # Aliased providers
    ├── Terraform_Import/            # Bringing existing resources under Terraform
    ├── Terraform_Refresh/           # terraform refresh vs apply -refresh-only
    └── Terraform-Workspace/         # Workspaces + a multi-env mini project
        └── Terraform-Workspace-mini-project/
```

---

## 🗺️ Learning Path

| Day | Topic | Key Concept | Folder |
|:---:|-------|-------------|--------|
| **1** | Variables 101 | Parameterizing a resource entirely with `variable` blocks | [`Day-1`](./Day-1) |
| **2** | `count` vs `for_each` | Why `for_each` tracks state more safely than numeric indexes | [`Day-2`](./Day-2) |
| **3** | Collections & functions | Lists, sets, maps, `zipmap`, `lookup`, `join`, `toset`, `concat` | [`Day-3`](./Day-3) |
| **4** | Multi-environment configs | One codebase, many `.tfvars` files (dev/qa/prod); EBS via `for_each` | [`Day-4`](./Day-4) |
| **5** | Networking, storage & drift | VPC/subnets/routing, S3 buckets, detecting out-of-band changes | [`Day-5`](./Day-5) |
| **6** | State management | `locals`, remote S3 backend with locking/encryption, `terraform taint` | [`Day-6`](./Day-6) |
| **7** | Advanced operations | Multi-region aliasing, `import`, `refresh`, **workspaces** | [`Day-7-Morning`](./Day-7-Morning) |

---

## 📦 Module Details

### Day 1 — [Variables & Basic EC2](./Day-1)
Provisions EC2 instance(s) where every value (AMI, type, count, name, security group, key pair) comes from a `variable`, not a hardcoded literal.

### Day 2 — [`count` vs `for_each`](./Day-2)
Two configs side-by-side: `count` indexes resources numerically (`[0]`, `[1]`) which can reshuffle state on removal; `for_each` keys resources by name (`["test-server-1"]`), keeping unrelated resources stable.

### Day 3 — [Terraform Functions](./Day-3)
A function playground: `length`, `concat`, list/set/map indexing, `zipmap`, `lookup`, `join`, `toset` — plus [`Day-3-EC2`](./Day-3/Day-3-EC2), a minimal variable-driven EC2 instance.

### Day 4 — Multi-Environment Patterns
- [`Day4-Basic_EC2`](./Day-4/Day4-Basic_EC2) — `count`-based EC2 driven by `terraform.tfvars`.
- [`Day-4-EBS`](./Day-4/Day-4-EBS) — EC2 instances + dedicated EBS volumes + attachments, all fanned out from a single `instances` map via `for_each`.
- [`Day-4-EC2_different_team`](./Day-4/Day-4-EC2_different_team) — the same `main.tf` applied with `dev-team.tfvars` / `qa-team.tfvars` / `prod-team.tfvars`, plus an important caveat: **all three share one state file unless you use workspaces**.

### Day 5 — Networking, Storage & Drift
- [`Day-5-VPC`](./Day-5/Day-5-VPC) — a VPC with a public subnet (Internet Gateway + route) and a private subnet (no outbound route).
- [`Day5-S3_Bucket`](./Day-5/Day5-S3_Bucket) — a variable-driven S3 bucket.
- [`Day5-Drift`](./Day-5/Day5-Drift) — demonstrates configuration drift: changing a resource by hand in the AWS Console, then detecting it with `terraform plan` / `-refresh-only`.

### Day 6 — State Management
- [`Day6-Local_Block`](./Day-6/Day6-Local_Block) — centralizing config in a `locals` block instead of repeating literals.
- [`Day6-Securing_State_File`](./Day-6/Day6-Securing_State_File) — remote state in S3 with `encrypt = true` and lockfile-based locking.
- [`Day6-taint`](./Day-6/Day6-taint) — forcing a resource to be destroyed & recreated with `terraform taint`.

### Day 7 Morning — Advanced Operations
- [`MultiRegion_in_Terraform`](./Day-7-Morning/MultiRegion_in_Terraform) — two aliased `aws` provider blocks deploying EC2 instances into `ap-south-1` and `us-east-1` simultaneously.
- [`Terraform_Import`](./Day-7-Morning/Terraform_Import) — adopting a manually-created EC2 instance into Terraform state with `terraform import`.
- [`Terraform_Refresh`](./Day-7-Morning/Terraform_Refresh) — what `terraform refresh` (and its replacement, `apply -refresh-only`) actually updates.
- [`Terraform-Workspace`](./Day-7-Morning/Terraform-Workspace) — one config, three workspaces (`dev`/`qa`/`prod`), each with its own state file and instance size.
  - [`Terraform-Workspace-mini-project`](./Day-7-Morning/Terraform-Workspace/Terraform-Workspace-mini-project) — a capstone: conditional resource creation (`count = <condition> ? 1 : 0`) + multi-region aliasing, all driven by `terraform.workspace`.

---

## ⚙️ Prerequisites

- An **AWS account** with programmatic credentials (`aws configure`, environment variables, or an IAM role).
- **Terraform CLI** ≥ 1.x.

### Installing Terraform (Amazon Linux)

See [`terrraform_installation`](./terrraform_installation):

```bash
sudo yum install -y yum-utils shadow-utils
sudo yum-config-manager --add-repo https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo
sudo yum install -y terraform
terraform -v
```

---

## ▶️ Running Any Module

Every subfolder follows the same workflow — `cd` into it and run:

```bash
terraform init          # download the AWS provider
terraform validate      # check syntax
terraform plan          # preview changes
terraform apply         # create resources
terraform destroy       # tear down when done
```

Folders with a `.tfvars` file need it passed explicitly:

```bash
terraform plan   -var-file="dev-team.tfvars"
terraform apply  -var-file="dev-team.tfvars"
```

> ⚠️ **Cost & cleanup reminder:** these are live AWS resources (EC2, S3, EBS, VPC). Always `terraform destroy` when you're done experimenting to avoid unexpected billing.

---

## 🧠 Key Takeaways Across the Repo

| Concept | Lesson Learned |
|---------|-----------------|
| `count` vs `for_each` | `for_each` keys state by name, avoiding index-shift churn |
| `.tfvars` files | Let one `main.tf` serve many environments — but **state is still shared** unless isolated |
| **Workspaces** | The proper way to isolate dev/qa/prod state from a single configuration |
| Remote backends | Store state in S3 with encryption + locking instead of a local file |
| `terraform import` | Brings hand-created resources under Terraform management (state only, no code generation) |
| `terraform refresh` | Updates **state** to match real infrastructure — never touches your `.tf` code or AWS itself |
| `terraform taint` | Forces destroy + recreate of a specific resource on the next apply |
| Provider aliasing | Deploy to multiple regions/accounts from one configuration |

---

## 👤 Author

**Sumeet** — learning Terraform & AWS, one day at a time.
