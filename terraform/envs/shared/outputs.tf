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
