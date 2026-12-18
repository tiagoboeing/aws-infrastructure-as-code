output "ecs_cluster_name" {
  value = aws_ecs_cluster.cluster.name
}

output "ecs_service_name" {
  value = var.create_ecs_service ? aws_ecs_service.service[0].name : null
}

output "task_definition_arn" {
  value = aws_ecs_task_definition.service.arn
}

output "alb_dns_name" {
  value = aws_lb.service.dns_name
}

output "alb_arn" {
  value = aws_lb.service.arn
}

output "target_group_arn" {
  value = aws_lb_target_group.service.arn
}

# null when the stack reuses an existing distribution (Path A) or the service is not created yet
output "cloudfront_domain_name" {
  value = try(aws_cloudfront_distribution.cloudfront[0].domain_name, null)
}

output "ecr_repository_url" {
  value = aws_ecr_repository.registry.repository_url
}

output "ecr_repository_arn" {
  value = aws_ecr_repository.registry.arn
}

output "ecr_repository_name" {
  value = aws_ecr_repository.registry.name
}

output "origin_domain" {
  description = "Hostname CloudFront uses as origin (Route53 alias to the ALB, covered by the certificate)"
  value       = aws_route53_record.origin.fqdn
}
