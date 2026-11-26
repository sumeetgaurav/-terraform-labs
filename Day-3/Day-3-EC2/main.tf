resource "aws_instance" "my_ec2_instance" {
  
  
  #for_each = toset([var.instance_type])
  ami           = var.ami_id
  instance_type = var.instance_type
  

  tags = {
    #Name= "$(var.instance_name)-${each.key}"
    Name        = var.instance_name
    Environment = var.environment_name
  }
}