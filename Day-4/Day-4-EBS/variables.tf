variable "instance_count" {
  description = "Number of instances to create"
  type        = number
}

variable "instance_ami" {
  description = "AMI ID for the instance"
  type        = string
}

variable "instance_type" {
  description = "Type of instance to create"
  type        = string
}

variable "instance_name" {
  description = "Name tag for the instance"
  type        = string
}

variable "environment_name" {
  description = "Environment name for the instance"
  type        = string
}

variable "region" {
  description = "AWS region to deploy the instance"
  type        = string

}

variable "key_name" {
  description = "Name of the key pair to use for the instance"
  type        = string
}

variable "instances" {
  description = "Tags to apply to the instance for the EBS volume"
  type        = map(number)
}