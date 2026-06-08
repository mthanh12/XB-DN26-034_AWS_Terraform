variable "aws_region" {
  description = "AWS region for the backend resources."
  type        = string
  default     = "ap-southeast-1"
}

variable "project_name" {
  description = "Project name used for tags."
  type        = string
  default     = "aws-web-app"
}

variable "environment" {
  description = "Environment name used for tags."
  type        = string
  default     = "dev"
}

variable "state_bucket_name" {
  description = "Globally unique S3 bucket name for Terraform remote state."
  type        = string
}

variable "lock_table_name" {
  description = "DynamoDB table name for Terraform state locking."
  type        = string
  default     = "terraform-state-locks"
}
