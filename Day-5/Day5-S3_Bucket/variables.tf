variable "bucket_name" {
  type = string
  description = "The name of the S3 bucket to create"
}

variable "region" {
  type = string
  description = "The AWS region where the S3 bucket will be created"
  }

  variable "environment" {
    type = string   
    description = "The environment for the S3 bucket (e.g., Development, Production)"
  }