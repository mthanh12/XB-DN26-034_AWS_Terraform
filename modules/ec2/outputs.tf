output "instance_id" {
  description = "EC2 instance ID."
  value       = aws_instance.web.id
}

output "public_ip" {
  description = "EC2 public IP address."
  value       = aws_instance.web.public_ip
}

output "public_dns" {
  description = "EC2 public DNS name."
  value       = aws_instance.web.public_dns
}

output "ssm_role_name" {
  description = "IAM role name used for SSM access."
  value       = aws_iam_role.ssm.name
}
