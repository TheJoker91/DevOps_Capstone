# Grant AWS Load Balancer Controller its AWS permissions
module "lb_controller_role" {
  source = "../../modules/pod-identity-role"

  cluster_name    = module.eks.cluster_name
  cluster_arn     = module.eks.cluster_arn
  role_name       = "${local.name_prefix}-aws-lb-controller"
  namespace       = "kube-system"
  service_account = "aws-load-balancer-controller"
  policy_json     = file("${path.module}/policies/aws-load-balancer-controller.json")
}

# Define Cluster Autoscaler permissions
data "aws_iam_policy_document" "cluster_autoscaler" {
  statement {
    sid    = "DescribeScalingResources"
    effect = "Allow"
    actions = [
      "autoscaling:DescribeAutoScalingGroups",
      "autoscaling:DescribeAutoScalingInstances",
      "autoscaling:DescribeLaunchConfigurations",
      "autoscaling:DescribeScalingActivities",
      "autoscaling:DescribeTags",
      "ec2:DescribeImages",
      "ec2:DescribeInstanceTypes",
      "ec2:DescribeLaunchTemplateVersions",
      "ec2:GetInstanceTypesFromInstanceRequirements",
      "eks:DescribeNodegroup",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "ScaleClusterNodeGroups"
    effect = "Allow"
    actions = [
      "autoscaling:SetDesiredCapacity",
      "autoscaling:TerminateInstanceInAutoScalingGroup",
    ]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/k8s.io/cluster-autoscaler/${module.eks.cluster_name}"
      values   = ["owned"]
    }
  }
}

# Grant Cluster Autoscaler its AWS permissions
module "cluster_autoscaler_role" {
  source = "../../modules/pod-identity-role"

  cluster_name    = module.eks.cluster_name
  cluster_arn     = module.eks.cluster_arn
  role_name       = "${local.name_prefix}-cluster-autoscaler"
  namespace       = "kube-system"
  service_account = "cluster-autoscaler"
  policy_json     = data.aws_iam_policy_document.cluster_autoscaler.json
}
# Existing public hosted zone, managed outside Terraform
data "aws_route53_zone" "primary" {
  name         = var.domain_name
  private_zone = false
}

# Define ExternalDNS permissions limited to the API hostnames
data "aws_iam_policy_document" "external_dns" {
  statement {
    sid       = "ManageApiRecords"
    effect    = "Allow"
    actions   = ["route53:ChangeResourceRecordSets"]
    resources = [data.aws_route53_zone.primary.arn]

    condition {
      test     = "ForAllValues:StringLike"
      variable = "route53:ChangeResourceRecordSetsNormalizedRecordNames"
      values   = flatten([for hostname in var.public_hostnames : [hostname, "*-${hostname}"]])
    }

    condition {
      test     = "ForAllValues:StringEquals"
      variable = "route53:ChangeResourceRecordSetsRecordTypes"
      values   = ["A", "AAAA", "CNAME", "TXT"]
    }
  }

  statement {
    sid    = "ReadZoneRecords"
    effect = "Allow"
    actions = [
      "route53:ListResourceRecordSets",
      "route53:ListTagsForResources",
    ]
    resources = [data.aws_route53_zone.primary.arn]
  }

  statement {
    sid       = "ListZones"
    effect    = "Allow"
    actions   = ["route53:ListHostedZones"]
    resources = ["*"]
  }
}

# Grant ExternalDNS its AWS permissions
module "external_dns_role" {
  source = "../../modules/pod-identity-role"

  cluster_name    = module.eks.cluster_name
  cluster_arn     = module.eks.cluster_arn
  role_name       = "${local.name_prefix}-external-dns"
  namespace       = "kube-system"
  service_account = "external-dns"
  policy_json     = data.aws_iam_policy_document.external_dns.json
}
