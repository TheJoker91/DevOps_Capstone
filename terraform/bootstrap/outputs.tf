# Output state bucket name
output "state_bucket_name" {
  description = "S3 bucket that stores Terraform state for this project"
  value       = aws_s3_bucket.state.bucket
}

# Output region
output "region" {
  description = "Region of the state bucket"
  value       = var.region
}
# Platform KMS key ARN
output "platform_kms_key_arn" {
  description = "ARN of the customer-managed KMS key for Terraform state and EKS secrets"
  value       = aws_kms_key.platform.arn
}

# Platform KMS key alias
output "platform_kms_key_alias" {
  description = "Alias of the platform KMS key"
  value       = aws_kms_alias.platform.name
}
