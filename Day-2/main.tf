provider "aws" {
  region = "us-east-1"
}

data "aws_security_group" "existing_security_group" { # Data block: read something that already exists
  name   = "sg_security_group" 
  region = "us-east-1"
}


resource "aws_instance" "terraform_server" {
  count                  = 2
  ami                    = "ami-0aacbf72109c53c0c"
  instance_type          = "t2.medium"
  key_name               = "sg_security_key"
  vpc_security_group_ids = [
    data.aws_security_group.existing_security_group.id
  ]


  tags = {
    Name = "sumeet-server-${count.index + 1}" # This will not maintain the state list

  }
}