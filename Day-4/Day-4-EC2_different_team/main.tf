# this file contains the resource definitions for the infrastructure

resource "aws_instance" "my_ec2_instance" {
    count        = var.instance_count
    ami           = var.instance_ami
    instance_type = var.instance_type

  tags = {
    Name        = "${var.instance_name}-${count.index + 1}" # Adding count.index + 1 to the instance name to make it unique for each instance
    Environment =  var.environment_name
  }
}