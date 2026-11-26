
resource "aws_instance" "mumbai" {
  provider = aws.ap-south-1
  ami           = "ami-02f853b31ccb5871f"
  instance_type = "t2.micro"
  tags = {
    Name = "Mumbai-Instance-Ubuntu"
  }
}

resource "aws_instance" "virginia" {
  provider = aws.us-east-1
  ami           = "ami-0aacbf72109c53c0c"
  instance_type = "t2.micro"
  tags = {
    Name = "Virginia-Instance-AmazonLinux"
  }
}