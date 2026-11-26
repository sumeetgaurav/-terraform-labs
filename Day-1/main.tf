resource "aws_instance" "my_ec2_instance" {

  count        = var.instance_count
  ami           = var.instance_ami
  instance_type = var.instance_type
  vpc_security_group_ids = [aws_security_group.my_security_group.id]
  key_name = aws_key_pair.my_key_pair.key_name


  
   tags = {
     Name = var.instance_name
   }
 }