# Terraform example showing how to use locals to centralize(all the configurable values are defined once)
# configuration values.

provider "aws" {
    region = "ap-south-1"
}

locals {
    app_name       = "Net-Flix"
    environment    = "Dev"
    instance_count = 2
    instance_type  = "t2.micro"

    tags = {
        Name = "${local.app_name}-${local.environment}-${count.index + 1}"
    }
}

resource "aws_instance" "local-instance" {
    ami           = "ami-0aacbf72109c53c0c"
    instance_type = local.instance_type
    count         = local.instance_count
    tags          = local.tags
}

output "instance_ids" {
    description = "List of EC2 Instance IDs"
    value       = aws_instance.local-instance[*].id
}