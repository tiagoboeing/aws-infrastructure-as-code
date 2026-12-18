variable "region" {
  default     = "us-east-1"
  description = "AWS region where the resources will be created"
  type        = string
}

variable "service_name" {
  default     = "cluster"
  description = "Service name"
  type        = string
  nullable    = false
}

variable "stage" {
  default     = "dev"
  description = "Stage (e.g. dev, test, prod)"
  type        = string
}

# Existing network (this stack does NOT create a VPC)
variable "vpc_id" {
  description = "Existing VPC id where the ALB and the Fargate tasks are placed"
  type        = string
  nullable    = false
}

variable "public_subnet_ids" {
  description = "Public subnets (route to an Internet Gateway, no NAT) spread across at least 2 AZs. ALB and Fargate tasks are placed here."
  type        = list(string)
  nullable    = false

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "An ALB needs subnets in at least 2 Availability Zones."
  }
}

variable "private_endpoint_access" {
  description = "Private endpoints in the VPC the tasks must reach (e.g. a database over PrivateLink). Key = a friendly name; a rule is added to each endpoint security group allowing the task security group on the given port."
  type = map(object({
    security_group_id = string
    port              = number
  }))
  default = {}
  # Eg.: { database = { security_group_id = "sg-0123456789abcdef0", port = 443 } }
}

variable "restrict_alb_to_cloudfront" {
  description = "Only allow CloudFront (AWS managed origin-facing prefix list) to reach the ALB. Set to false to expose the ALB to the internet (e.g. no CloudFront in front of it)."
  type        = bool
  default     = true
}

# ECS / Fargate
variable "environment_variables" {
  description = "Environment variables for the container"
  type        = map(string)
  default     = {}
}

variable "ssm_secrets" {
  description = "Map of environment variable names to SSM parameter names for secrets"
  type        = map(string)
  default     = {}
  # Eg.: { "DATABASE_PASSWORD" = "/app/db/password" }
}

variable "create_ecs_service" {
  default     = false
  description = "Set to true to create the ECS service. Set to false to skip it (useful when you need to push an image to ECR first)."
  type        = bool
}

variable "container_port" {
  default     = 3000
  description = "Port the container listens on"
  type        = number
}

variable "start_command" {
  default     = null
  description = "Container entrypoint override (optional)"
  type        = list(string)
}

variable "service_healthcheck_path" {
  default     = "/"
  description = "Health check path used by the ALB target group"
  type        = string
}

variable "service_healthcheck_timeout" {
  default = 10
  type    = number
}

variable "service_healthcheck_interval" {
  default = 20
  type    = number
}

variable "service_healthcheck_healthy_threshold" {
  default = 2
  type    = number
}

variable "service_healthcheck_unhealthy_threshold" {
  default = 5
  type    = number
}

# Task sizing — same units used by App Runner (512 = 0.5 vCPU, 1024 MB)
variable "task_cpu" {
  default     = "512"
  description = "Fargate task-level CPU units"
  type        = string
}

variable "task_memory" {
  default     = "1024"
  description = "Fargate task-level memory in MB"
  type        = string
}

variable "container_insights" {
  default     = true
  description = "Enable CloudWatch Container Insights on the cluster (extra CloudWatch cost)"
  type        = bool
}

variable "log_retention_in_days" {
  default     = 30
  description = "CloudWatch log retention for the container logs"
  type        = number
}

variable "image_tag" {
  default = "latest"
  type    = string
}

# Availability / scaling
variable "desired_count" {
  default     = 1
  description = "Baseline number of on-demand (FARGATE) tasks always running"
  type        = number
}

variable "enable_spot_mix" {
  default     = false
  description = "When true, adds FARGATE_SPOT capacity alongside the on-demand baseline for cheaper multi-AZ redundancy (1 on-demand + N spot instead of N on-demand)"
  type        = bool
}

variable "spot_weight" {
  default     = 1
  description = "Relative weight given to FARGATE_SPOT when enable_spot_mix is true"
  type        = number
}

variable "autoscaling_min_size" {
  default = 1
  type    = number
}

variable "autoscaling_max_size" {
  default = 5
  type    = number
}

variable "autoscaling_target_cpu" {
  default     = 70
  description = "Target average CPU utilization (%) for the ECS service scaling policy"
  type        = number
}

# Image registry
variable "registry_name" {
  default     = null
  description = "ECR repository name. Defaults to <service_name>-<stage>-registry"
  type        = string
}

variable "registry_tag_mutability" {
  default = "MUTABLE"
  type    = string
}

variable "registry_scan_on_push" {
  default = true
  type    = bool
}

# CloudFront cutover strategy
variable "existing_cloudfront_distribution_id" {
  default     = null
  description = "ID of a CloudFront distribution that already fronts this domain (e.g. the one created by the app-runner/ stack). When set, its origin is repointed to the new ALB in place (zero DNS change), and no new distribution, alias or Route53 record is created. When null, a new distribution + Route53 record is created."
  type        = string
}

# Route53 / ACM
variable "route53_private_zone" {
  default = false
  type    = bool
}

variable "route53_zone_domain" {
  default     = ""
  type        = string
  description = "Route53 zone domain (base domain)"
  nullable    = false
}

variable "origin_domain" {
  default     = null
  description = "Hostname CloudFront uses to reach the ALB over HTTPS. It is added to the certificate and gets a Route53 alias to the ALB, so the TLS certificate matches. Defaults to origin-<api_domain>"
  type        = string
}

variable "api_domain" {
  type        = string
  description = "Domain name for the CloudFront distribution in front of the ALB"
  nullable    = false
}

# CloudFront
variable "cloudfront_allowed_methods" {
  default = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
  type    = list(string)
}

variable "cloudfront_cached_methods" {
  default = ["HEAD", "GET", "OPTIONS"]
  type    = list(string)
}

variable "cloudfront_default_root_object" {
  default = null
  type    = string
}

variable "cloudfront_http_version" {
  default = "http2and3"
  type    = string
}

# Response headers policy (CORS)
variable "cors_allow_credentials" {
  default = true
  type    = bool
}

variable "cors_allow_origins" {
  default = []
  type    = list(string)
}

variable "cors_allow_headers" {
  default = ["Authorization", "Access-Control-Allow-Origin", "x-request-id", "x-amzn-trace-id", "Content-Type"]
  type    = list(string)
}

variable "cors_allow_methods" {
  default = ["GET", "POST", "PUT", "PATCH", "HEAD", "DELETE", "OPTIONS"]
  type    = list(string)
}

variable "cors_expose_headers" {
  default = ["Access-Control-Allow-Credentials", "Access-Control-Allow-Origin", "Access-Control-Allow-Headers"]
  type    = list(string)
}

variable "cors_max_age_seconds" {
  default = 600
  type    = number
}
