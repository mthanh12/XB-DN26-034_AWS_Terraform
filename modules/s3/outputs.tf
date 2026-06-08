output "bucket_name" {
  description = "Static assets bucket name."
  value       = aws_s3_bucket.this.bucket
}

output "bucket_arn" {
  description = "Static assets bucket ARN."
  value       = aws_s3_bucket.this.arn
}
