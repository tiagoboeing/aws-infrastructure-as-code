# Same certificate covers both the ALB HTTPS listener and the CloudFront
# distribution — both live in us-east-1, so one ACM cert is enough.
#
# The origin hostname is a SAN because CloudFront validates the ALB
# certificate against the origin domain name (the Host header is not
# forwarded). Using the raw ALB DNS name (*.elb.amazonaws.com) as origin
# would fail that check and CloudFront would answer 502.
resource "aws_acm_certificate" "certificate" {
  domain_name               = var.api_domain
  subject_alternative_names = [local.origin_domain]
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "${local.service_full_name}-certificate"
  }
}

resource "aws_acm_certificate_validation" "certificate_validation" {
  certificate_arn         = aws_acm_certificate.certificate.arn
  validation_record_fqdns = [for record in aws_route53_record.certificate_records : record.fqdn]

  depends_on = [
    aws_acm_certificate.certificate
  ]

  timeouts {
    create = "10m"
  }
}

resource "aws_route53_record" "certificate_records" {
  for_each = {
    for dvo in aws_acm_certificate.certificate.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = data.aws_route53_zone.domain_zone.zone_id
}
