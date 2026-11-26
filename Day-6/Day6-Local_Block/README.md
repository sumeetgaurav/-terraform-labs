# Day6 - Local Block

## Requirement

Use Terraform's `locals` block to centralize configurable values (app name, environment, instance count, instance type, and tags) so that all the configurable values for the infrastructure are defined once and reused across resources, instead of being hardcoded in multiple places.

## Implementation

The configuration is defined in [`main.tf`](./main.tf):

1. **Provider** - Configures the AWS provider to use the `ap-south-1` region.

   ```hcl
   provider "aws" {
       region = "ap-south-1"
   }
   ```

2. **Locals** - Defines the centralized configuration values:
   - `app_name` = `"Net-Flix"`
   - `environment` = `"Dev"`
   - `instance_count` = `2`
   - `instance_type` = `"t2.micro"`
   - `tags` - A map with a `Name` tag built using string interpolation of `local.app_name`, `local.environment`, and `count.index + 1`.

   ```hcl
   locals {
       app_name       = "Net-Flix"
       environment    = "Dev"
       instance_count = 2
       instance_type  = "t2.micro"

       tags = {
           Name = "${local.app_name}-${local.environment}-${count.index + 1}"
       }
   }
   ```

3. **Resource** - Creates `aws_instance.local-instance`, using the local values for `instance_type`, `count`, and `tags`:

   ```hcl
   resource "aws_instance" "local-instance" {
       ami           = "ami-0aacbf72109c53c0c"
       instance_type = local.instance_type
       count         = local.instance_count
       tags          = local.tags
   }
   ```

4. **Output** - Outputs the list of EC2 instance IDs created:

   ```hcl
   output "instance_ids" {
       description = "List of EC2 Instance IDs"
       value       = aws_instance.local-instance[*].id
   }
   ```

## Commands

Run the following commands from this directory:

```sh
# Initialize the working directory and download the AWS provider plugin
terraform init

# Validate the configuration syntax
terraform validate

# Preview the changes that will be applied
terraform plan

# Apply the configuration and create the resources
terraform apply

# Destroy the resources created by this configuration
terraform destroy
```
