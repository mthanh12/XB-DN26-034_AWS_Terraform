output "ec2_public_ip" {
  description = "Public IP address of the web server."
  value       = module.ec2.public_ip
}

output "ec2_public_dns" {
  description = "Public DNS name of the web server."
  value       = module.ec2.public_dns
}

output "ec2_ssm_role_name" {
  description = "IAM role name attached to EC2 for Systems Manager Session Manager."
  value       = module.ec2.ssm_role_name
}

output "rds_endpoint" {
  description = "RDS MySQL endpoint."
  value       = module.rds.endpoint
}

output "static_assets_bucket_name" {
  description = "S3 bucket used for static assets."
  value       = module.s3.bucket_name
}
