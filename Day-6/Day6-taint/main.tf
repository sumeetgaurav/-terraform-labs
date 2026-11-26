provider "aws" {
  region = "us-east-1"
}
resource "aws_instance" "my_ec2_instance" {
  
  ami           = "ami-0aacbf72109c53c0c"
  instance_type = "t2.small"

  tags = {
    Name        = "Tainted EC2 Instance"
    Environment = "Development"
  }
}

resource "aws_s3_bucket" "my_s3_bucket" {
  bucket = "tainted-bucket"
    
}

output "public_ip" {
  value = aws_instance.my_ec2_instance.public_ip
}