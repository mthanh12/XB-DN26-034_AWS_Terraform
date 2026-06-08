variable "bucket_name" {
  description = "Globally unique S3 bucket name for static assets."
  type        = string
}

variable "project_name" {
  description = "Project name used for tags."
  type        = string
}

variable "environment" {
  description = "Environment name used for tags."
  type        = string
}
