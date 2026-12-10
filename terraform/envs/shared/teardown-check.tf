# GitHub OIDC subject for the main branch using immutable IDs
locals {
  github_main_subject = "repo:${split("/", var.github_repository)[0]}@${var.github_owner_id}/${split("/", var.github_repository)[1]}@${var.github_repository_id}:ref:refs/heads/main"
}

# Allow workflows on main to assume the teardown check role
data "aws_iam_policy_document" "teardown_check_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = [local.github_main_subject]
    }
  }
}

# Create read-only IAM role for the nightly teardown check
resource "aws_iam_role" "teardown_check" {
  name                 = "${var.project_name}-teardown-check"
  assume_role_policy   = data.aws_iam_policy_document.teardown_check_trust.json
  max_session_duration = 3600
}

# Define the read-only calls the teardown script makes
data "aws_iam_policy_document" "teardown_check_permissions" {
  statement {
    sid    = "DescribeBillableResources"
    effect = "Allow"
    actions = [
      "eks:ListClusters",
      "ec2:DescribeInstances",
      "ec2:DescribeNatGateways",
      "ec2:DescribeAddresses",
      "ec2:DescribeVolumes",
      "ec2:DescribeVpcs",
      "elasticloadbalancing:DescribeLoadBalancers",
    ]
    resources = ["*"]
  }
}

# Attach the read-only permissions to the role
resource "aws_iam_role_policy" "teardown_check" {
  name   = "describe-billable-resources"
  role   = aws_iam_role.teardown_check.id
  policy = data.aws_iam_policy_document.teardown_check_permissions.json
}

# Define the read-only Route 53 calls for the leftover DNS check
data "aws_iam_policy_document" "teardown_check_dns" {
  statement {
    sid       = "FindHostedZone"
    effect    = "Allow"
    actions   = ["route53:ListHostedZonesByName"]
    resources = ["*"]
  }

  statement {
    sid       = "ListApiRecords"
    effect    = "Allow"
    actions   = ["route53:ListResourceRecordSets"]
    resources = [data.aws_route53_zone.primary.arn]
  }
}

# Attach the Route 53 read permissions to the role
resource "aws_iam_role_policy" "teardown_check_dns" {
  name   = "read-api-dns-records"
  role   = aws_iam_role.teardown_check.id
  policy = data.aws_iam_policy_document.teardown_check_dns.json
}
