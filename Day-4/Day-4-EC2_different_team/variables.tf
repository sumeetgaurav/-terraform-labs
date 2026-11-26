# this file contains the variable definitions for the Terraform configuration.

variable "instance_count" {
  description = "Number of instances to create"
  type        = number
  
}

variable "instance_ami" {
  description = "AMI ID for the EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "Type of EC2 instance"
  type        = string
  
}

variable "instance_name" {
  description = "Name tag for the EC2 instance"
  type        = string
}
variable "environment_name" {
  description = "Environment name for the EC2 instance"
  type        = string
}

variable "region" {
  description = "AWS region to deploy the instance"
  type        = string
}