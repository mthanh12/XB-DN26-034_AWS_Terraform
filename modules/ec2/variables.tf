variable "project_name" {
  description = "Project name used for resource names."
  type        = string
}

variable "environment" {
  description = "Environment name used for resource names."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
}

variable "subnet_id" {
  description = "Public subnet ID for the web server."
  type        = string
}

variable "security_group_ids" {
  description = "Security group IDs attached to the web server."
  type        = list(string)
}

variable "static_assets_bucket_arn" {
  description = "ARN of the static assets S3 bucket."
  type        = string
}
