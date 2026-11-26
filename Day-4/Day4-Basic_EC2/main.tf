# contains the resource definitions for the infrastructure

resource "aws_instance" "my_ec2_instance" {
    count        = var.instance_count
    ami           = var.instance_ami
    instance_type = var.instance_type

  tags = {
    Name        = var.instance_name
    Environment = var.environment_name
  }
}
