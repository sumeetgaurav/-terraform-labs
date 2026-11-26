instance_count   = 3
instance_name    = "Linux - Developement Environment"
instance_ami     = "ami-0aacbf72109c53c0c"
instance_type    = "t2.medium"
environment_name = "Dev-Server"
region           = "us-east-1"
key_name         = "sg_security_key"
instances = {
  dev-1 = 5
  dev-2 = 6
  dev-3 = 7

}
