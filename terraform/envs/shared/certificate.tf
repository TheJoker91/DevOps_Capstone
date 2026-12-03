# Existing public hosted zone, managed outside Terraform
data "aws_route53_zone" "primary" {
  name         = var.domain_name
  private_zone = false
}

# Public TLS certificate for the API hostname
resource "aws_acm_certificate" "api" {
  domain_name               = var.api_hostname
  subject_alternative_names = [var.api_dev_hostname]
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

# DNS records that prove domain ownership to ACM
resource "aws_route53_record" "api_certificate_validation" {
  for_each = {
    for option in aws_acm_certificate.api.domain_validation_options : option.domain_name => {
      name   = option.resource_record_name
      type   = option.resource_record_type
      record = option.resource_record_value
    }
  }

  zone_id         = data.aws_route53_zone.primary.zone_id
  name            = each.value.name
  type            = each.value.type
  records         = [each.value.record]
  ttl             = 60
  allow_overwrite = true
}

# Wait until ACM marks the certificate as issued
resource "aws_acm_certificate_validation" "api" {
  certificate_arn         = aws_acm_certificate.api.arn
  validation_record_fqdns = [for record in aws_route53_record.api_certificate_validation : record.fqdn]
}
