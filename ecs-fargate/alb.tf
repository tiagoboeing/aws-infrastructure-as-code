resource "aws_lb" "service" {
  name                       = "${local.service_full_name}-alb"
  internal                   = false
  load_balancer_type         = "application"
  drop_invalid_header_fields = true
  security_groups            = [aws_security_group.alb.id]
  subnets                    = var.public_subnet_ids # one per AZ -> multi-AZ by construction

  tags = {
    Name = "${local.service_full_name}-alb"
  }
}

resource "aws_lb_target_group" "service" {
  name        = "${local.service_full_name}-tg"
  port        = var.container_port
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip" # required for awsvpc network mode (Fargate)

  health_check {
    path                = var.service_healthcheck_path
    protocol            = "HTTP"
    timeout             = var.service_healthcheck_timeout
    interval            = var.service_healthcheck_interval
    healthy_threshold   = var.service_healthcheck_healthy_threshold
    unhealthy_threshold = var.service_healthcheck_unhealthy_threshold
  }

  tags = {
    Name = "${local.service_full_name}-tg"
  }
}

resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.service.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = aws_acm_certificate_validation.certificate_validation.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.service.arn
  }
}

resource "aws_lb_listener" "http_redirect" {
  count = var.restrict_alb_to_cloudfront ? 0 : 1

  load_balancer_arn = aws_lb.service.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

# DNS name used as CloudFront origin. It points to the ALB and is a SAN of the
# certificate, so the HTTPS handshake between CloudFront and the ALB succeeds.
resource "aws_route53_record" "origin" {
  name    = local.origin_domain
  type    = "A"
  zone_id = data.aws_route53_zone.domain_zone.zone_id

  alias {
    name                   = aws_lb.service.dns_name
    zone_id                = aws_lb.service.zone_id
    evaluate_target_health = true
  }
}
