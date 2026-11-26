variable "ami_id"{
    description = "AMI ID for the EC2 instance"
    type = string
    default = "ami-0aacbf72109c53c0c"

}


variable "instance_type"{
    description = "Instance type for the EC2 instance"
    type = string
    default = "t2.micro"
}

variable "instance_name"{
    description = "Name tag for the EC2 instance"
    type = string
    default = "MyEC2Instance"
}

variable "environment_name"{
    description = "Environment name for the EC2 instance"
    type = string
    default = "Development"
}