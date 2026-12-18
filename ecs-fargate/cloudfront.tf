locals {
  # true  -> repoint the existing CloudFront distribution's origin to the new ALB (Path A)
  # false -> create a brand new CloudFront distribution + Route53 record for it
  reuse_existing_cloudfront = var.existing_cloudfront_distribution_id != null
}

data "aws_cloudfront_cache_policy" "managed_caching_disabled" {
  name = "Managed-CachingDisabled"
}

data "aws_cloudfront_origin_request_policy" "managed_all_viewer_except_host_header" {
  name = "Managed-AllViewerExceptHostHeader"
}

# ---------------------------------------------------------------------------
# Path A (when existing_cloudfront_distribution_id is set): reuse the
# CloudFront distribution that already fronts the domain (e.g. App Runner
# during a migration). This just repoints
# its origin to the new ALB via a CLI patch — no new alias, no new cert, no
# Route53 change, so there is no CNAME conflict and no DNS cutover at all.
#
# IMPORTANT: this changes a resource that belongs to the app-runner/ stack's
# Terraform state, not this one. Once the cutover is confirmed, update (or
# `terraform state mv`/import) that resource's origin in app-runner/ too —
# otherwise the next `terraform apply` there will revert the origin back to
# App Runner, since that state doesn't know about this change.
# ---------------------------------------------------------------------------

resource "null_resource" "repoint_existing_cloudfront_origin" {
  count = local.reuse_existing_cloudfront && var.create_ecs_service ? 1 : 0

  triggers = {
    distribution_id = var.existing_cloudfront_distribution_id
    origin_domain   = local.origin_domain
  }

  provisioner "local-exec" {
    command = "${path.module}/scripts/repoint-cloudfront-origin.sh ${var.existing_cloudfront_distribution_id} ${local.origin_domain}"
  }

  depends_on = [
    aws_lb_listener.https,
    aws_route53_record.origin
  ]
}

# ---------------------------------------------------------------------------
# Path B (when existing_cloudfront_distribution_id is null): create a
# new distribution + alias + Route53 record from scratch. Only use this for
# a domain that isn't already served by another CloudFront distribution
# (e.g. a brand new environment), since CloudFront rejects a duplicate alias.
# ---------------------------------------------------------------------------

resource "aws_cloudfront_response_headers_policy" "response_headers_policy" {
  count = local.reuse_existing_cloudfront ? 0 : 1

  name    = "${local.service_full_name}-response-headers-policy"
  comment = "Response headers policy for ${local.service_full_name} to handle CORS"

  cors_config {
    origin_override                  = false
    access_control_max_age_sec       = var.cors_max_age_seconds
    access_control_allow_credentials = var.cors_allow_credentials
    access_control_allow_origins {
      items = var.cors_allow_origins
    }

    access_control_allow_headers {
      items = var.cors_allow_headers
    }

    access_control_allow_methods {
      items = var.cors_allow_methods
    }

    access_control_expose_headers {
      items = var.cors_expose_headers
    }
  }
}

resource "aws_cloudfront_distribution" "cloudfront" {
  count = var.create_ecs_service && !local.reuse_existing_cloudfront ? 1 : 0

  enabled             = true
  is_ipv6_enabled     = true
  comment             = "Edge for ${local.service_full_name}"
  default_root_object = var.cloudfront_default_root_object
  http_version        = var.cloudfront_http_version
  aliases             = [var.api_domain]

  origin {
    origin_id   = "alb"
    domain_name = local.origin_domain # not the ALB DNS name: it must match the certificate

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "https-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  default_cache_behavior {
    target_origin_id           = "alb"
    smooth_streaming           = true
    compress                   = true
    allowed_methods            = var.cloudfront_allowed_methods
    cached_methods             = var.cloudfront_cached_methods
    cache_policy_id            = data.aws_cloudfront_cache_policy.managed_caching_disabled.id
    origin_request_policy_id   = data.aws_cloudfront_origin_request_policy.managed_all_viewer_except_host_header.id
    response_headers_policy_id = aws_cloudfront_response_headers_policy.response_headers_policy[0].id
    viewer_protocol_policy     = "redirect-to-https"
    min_ttl                    = 0
    default_ttl                = 0
    max_ttl                    = 0
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = false
    minimum_protocol_version       = "TLSv1.2_2021"
    ssl_support_method             = "sni-only"
    acm_certificate_arn            = aws_acm_certificate_validation.certificate_validation.certificate_arn
  }

  tags = {
    Name = "${local.service_full_name}-cloudfront"
  }

  depends_on = [
    aws_lb_listener.https,
    aws_route53_record.origin
  ]
}

resource "aws_route53_record" "domain_record" {
  count = var.create_ecs_service && !local.reuse_existing_cloudfront ? 1 : 0

  name    = var.api_domain
  type    = "A"
  zone_id = data.aws_route53_zone.domain_zone.zone_id

  alias {
    name                   = aws_cloudfront_distribution.cloudfront[0].domain_name
    zone_id                = aws_cloudfront_distribution.cloudfront[0].hosted_zone_id
    evaluate_target_health = false
  }

  depends_on = [
    aws_cloudfront_distribution.cloudfront
  ]
}
