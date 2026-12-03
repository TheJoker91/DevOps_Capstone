# Output ECR repository URL
output "ecr_repository_url" {
  description = "URL used to push and pull application images"
  value       = module.ecr.repository_url
}

# Output ECR repository ARN
output "ecr_repository_arn" {
  description = "ARN of the ECR repository, used in IAM policies"
  value       = module.ecr.repository_arn
}

# Output GitHub Actions role ARN
output "github_ci_role_arn" {
  description = "ARN of the IAM role assumed by GitHub Actions to push images"
  value       = module.github_ci_role.role_arn
}
# Teardown check role ARN
output "teardown_check_role_arn" {
  description = "ARN of the read-only role used by the nightly teardown check"
  value       = aws_iam_role.teardown_check.arn
}

output "api_certificate_arn" {
  description = "ARN of the issued ACM certificate for the API hostname"
  value       = aws_acm_certificate_validation.api.certificate_arn
}

output "hosted_zone_id" {
  description = "Route 53 hosted zone ID for the apex domain"
  value       = data.aws_route53_zone.primary.zone_id
}
