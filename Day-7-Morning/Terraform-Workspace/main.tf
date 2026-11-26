provider "aws"{
    region = "us-east-1"
}

locals{

    instance_type = {
            dev = "t2.micro"
            qa =  "t2.small" 
            prod = "t2.medium"
    }
    
}

resource "aws_instance" "workspace-resource" {
  ami           = "ami-0aacbf72109c53c0c"
  instance_type = local.instance_type[terraform.workspace]
  tags = {
    Name = "${terraform.workspace}-Server"
  }
}

output "active_workspace" {
  value = terraform.workspace
}

output "instance_type" {
  value = aws_instance.workspace-resource.instance_type
}

output "selected_Instance_type" {
  value = local.instance_type[terraform.workspace]
}