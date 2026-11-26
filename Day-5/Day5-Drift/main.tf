provider "aws" {
  region = "us-east-1"
}
resource "aws_instance" "terraform-drift-demo" {
  ami           = "ami-0aacbf72109c53c0c"
  instance_type = "t2.micro"
  #disable_api_termination = true # This will prevent the instance from being terminated via the API, but it can still be terminated via the console or CLI.
  tags = {
    Name        = "MyEC2Instance"
    Environment = "Development"
  }
}