provider "aws"  {
  region = "us-east-1"
}

variable "az_list"{
    type = list(string)
    default = ["us-west-1a", "us-west-1b", "us-west-1c"]
}

output "az_count" {
  value = length(var.az_list)
}

# print particualr availability zone from the list
output "az_First" {
  value = var.az_list[0]
}

variable "public_subnet"{
    type = list(string)
    default = ["subnet-1a", "subnet-1b", "subnet-1c"]
}

variable "private_subnet"{
    type = list(string)
    default = ["subnet-1d", "subnet-1e", "subnet-1f"]
}

output "all_subnets" {
  value = concat(var.public_subnet, var.private_subnet)
}

variable "instance_type" {
  type = list(string)
  default = ["t2.micro","t2.small", "t2.medium"]
}

output "particular_instance_type" {
  value = var.instance_type[1]
}

variable "tag_keys" {
  type = list(string)
  default = ["Name", "Environment", "Owner"]
}

variable "tag_values" {
  type = list(string)
  default = ["MyInstance", "Dev", "JohnDoe"]
}

output "tags" {
  value = zipmap(var.tag_keys, var.tag_values)
}

variable "ec2_tags" {
  type = map(string)
  default = {
    Name        = "MyEC2Instance"
    Environment = "Development"
    Owner       = "JohnDoe"
  }
}

output "ec2_tags_output" {
  value = lookup(var.ec2_tags, "Name")
}

variable "i_am_users" {
  type = list(string)
  default = ["John Doe", "Jane Smith", "Alice Johnson"]
}

output "user_string" {
  value = join(", ", var.i_am_users)
}

variable "i_am_roles" {
  type = set(string)
  default = ["Admin", "Developer", "Viewer", "Admin"]
}

output "unique_roles" {
  value = toset(var.i_am_roles)
}