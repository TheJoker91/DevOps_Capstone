# Create customer-managed KMS key for platform data
resource "aws_kms_key" "platform" {
  description             = "Encrypts Terraform state and EKS Kubernetes secrets for devops-capstone"
  enable_key_rotation     = true
  deletion_window_in_days = 30

  lifecycle {
    prevent_destroy = true
  }
}

# Give the key a stable alias for lookups
resource "aws_kms_alias" "platform" {
  name          = "alias/devops-capstone-platform"
  target_key_id = aws_kms_key.platform.key_id
}
