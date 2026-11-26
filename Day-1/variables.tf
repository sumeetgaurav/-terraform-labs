variable "instance_count" {
  description = "count of instances"
  type        = number
  default     = 2
}

variable "instance_ami" {
  description = "instance ami"
  type        = string
  default     = "ami-0aacbf72109c53c0c"
}

variable "instance_type" {
  description = "*"
  type        = string
  default     = "t2.micro"
}

variable "instance_name" {
  description = "*"
  type        = string
  default     = "terraform-server"
}

variable "security_group_name" {
  description = "*"
  type        = string
  default     = "sg_security_group"
}
variable "key_pair_name" {
  description = "*"
  type        = string
  default     = "sg_security_key"
}