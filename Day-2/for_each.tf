# This will main .tf file will create 2 EC2 instances with the same name.

provider "aws" {
  region = "us-east-1"
}

data "aws_security_group" "existing_sg" {
  name   = "sg_security_group" 
  region = "us-east-1"
}

variable "vm_count" {
  type    = number
  default = 2   # by default it will create 2 VMs
}

# locals block is used to compute reusable values inside terraform
locals {
  server_names = [
    for i in range(1, var.vm_count + 1) : "test-server-${i}"
  ]
  # vm_count = 2  →  ["test-server-1", "test-server-2"]
}

resource "aws_instance" "test_servers" {
  for_each               = toset(local.server_names)
  ami                    = "ami-0aacbf72109c53c0c"      # use a valid ap-south-1 AMI
  key_name               = "sg_security_key"
  instance_type          = "t2.micro"
  vpc_security_group_ids = [data.aws_security_group.existing_sg.id]

  tags = {
    Name = each.key       # "test-server-1", "test-server-2"
  }
}

output "server_ids" {
  value = { for name, inst in aws_instance.test_servers : name => inst.id }
}