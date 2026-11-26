provider "aws" {
  region = "us-east-1"
}
# terraform block to configure the remote state backend and it should be defined in the main.tf file only. It is not allowed to define it in child modules.
terraform {
  backend "s3" {
    bucket         = "s3-terraform-state-file-bucket-v1"
    key            = "dev/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    use_lockfile = true # enable state locking to prevent concurrent modifications to the state file. This is especially important when multiple users or automation processes are working with the same Terraform configuration.
  }
}

# 
resource "aws_instance" "local-instance" {
  ami           = "ami-0aacbf72109c53c0c"
  instance_type = "t2.micro"

tags = {
    Name = "Terraform-Remote-State-File Service"
  }
}