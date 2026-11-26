provider "aws"{
    region = "us-east-1"
}

provider "aws" {
  alias  = "ap_south_1"
  region = "ap-south-1"
}

locals{

    instance_type = {
            dev = "t2.micro"
            qa =  "t2.small" 
            prod = "t2.medium"
    }
    
}

resource "aws_instance" "workspace-resource" {
  count         = terraform.workspace != "qa" ? 1 : 0
  ami           = "ami-0aacbf72109c53c0c"
  instance_type = local.instance_type[terraform.workspace]
  tags = {
    Name = "${terraform.workspace}-Server"
  }
}

resource "aws_instance" "qa-workspace-resource" {
  count         = terraform.workspace == "qa" ? 1 : 0
  provider      = aws.ap_south_1
  ami           = "ami-0593d733c2fc5bd2e"
  instance_type = local.instance_type[terraform.workspace]
  tags = {
    Name = "${terraform.workspace}-Server"
  }
}


resource "aws_instance" "prod-ubuntu-server" {
  count         = terraform.workspace == "prod" ? 1 : 0
  provider      = aws.ap_south_1
  ami           = "ami-02f853b31ccb5871f"
  instance_type = "t2.large"
  tags = {
    Name = "${terraform.workspace}-Ubuntu-Server"
  }
}

resource "aws_s3_bucket" "prod-bucket" {
  count  = terraform.workspace == "prod" ? 1 : 0
  bucket = "prod-workspace-bucket-${terraform.workspace}"

  tags = {
    Name = "${terraform.workspace}-Bucket"
  }
}

resource "aws_s3_bucket" "qa-bucket" {
  count    = terraform.workspace == "qa" ? 1 : 0
  provider = aws.ap_south_1
  bucket   = "qa-workspace-bucket-${terraform.workspace}"

  tags = {
    Name = "${terraform.workspace}-Bucket"
  }
}

output "active_workspace" {
  value = terraform.workspace
}

output "instance_type" {
  value = terraform.workspace == "qa" ? aws_instance.qa-workspace-resource[0].instance_type : aws_instance.workspace-resource[0].instance_type
}

output "selected_Instance_type" {
  value = local.instance_type[terraform.workspace]
}

output "workspace_server_public_ip" {
  value = "${terraform.workspace}: ${terraform.workspace == "qa" ? aws_instance.qa-workspace-resource[0].public_ip : aws_instance.workspace-resource[0].public_ip}"
}

output "prod_ubuntu_server_public_ip" {
  value = terraform.workspace == "prod" ? "${terraform.workspace}: ${aws_instance.prod-ubuntu-server[0].public_ip}" : null
}