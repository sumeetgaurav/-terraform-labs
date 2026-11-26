data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {          
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]  # must be a list
  }
}



resource "aws_security_group" "my_security_group" {
  name        = "my-security-group-dev"
  description = "Created for development environment"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow SSH access from anywhere"
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow HTTP access from anywhere"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all egress traffic"
  }

  tags = {
    Name        = "my-security-group-dev"
    Environment = "Development"
  }
}

resource "aws_instance" "dev_ec2_instance" {
  for_each               = var.instances
  ami                    = var.instance_ami
  instance_type          = var.instance_type
  subnet_id              = data.aws_subnets.default.ids[0]
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.my_security_group.id]

  tags = {
    Name        = each.key
    Environment = var.environment_name
  }
}   # <-- instance block ends here

resource "aws_ebs_volume" "dev_ebs_volume" {
  for_each          = var.instances
  availability_zone = aws_instance.dev_ec2_instance[each.key].availability_zone  # same AZ as the instance
  size              = each.value
  type              = "gp3"
  # delete_on_termination = false  # This ensures that the EBS volume is not deleted when the EC2 instance is terminated. You can change this to true if you want the volume to be deleted along with the instance.

  tags = {
    Name        = "${each.key}-ebs-volume"
    Environment = var.environment_name
  }
}

resource "aws_volume_attachment" "dev_volume_attachment" {
  for_each    = var.instances
  device_name = "/dev/xvdf"
  volume_id   = aws_ebs_volume.dev_ebs_volume[each.key].id
  instance_id = aws_instance.dev_ec2_instance[each.key].id
}
