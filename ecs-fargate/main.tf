locals {
  service_full_name = "${var.service_name}-${var.stage}"

  # Hostname CloudFront uses to reach the ALB (covered by the certificate)
  origin_domain = coalesce(var.origin_domain, "origin-${var.api_domain}")
}

# Get AWS Account ID
data "aws_caller_identity" "current" {}

# Get Route53 Zone
data "aws_route53_zone" "domain_zone" {
  name         = "${var.route53_zone_domain}."
  private_zone = var.route53_private_zone
}

# Resource group with every resource tagged with this service
resource "aws_resourcegroups_group" "service" {
  name = local.service_full_name

  resource_query {
    query = <<JSON
    {
      "ResourceTypeFilters": ["AWS::AllSupported"],
      "TagFilters": [
        {
          "Key": "Service",
          "Values": ["${local.service_full_name}"]
        }
      ]
    }
    JSON
  }

  tags = {
    Name = "${local.service_full_name}-rg"
  }
}

# ---------------------------------------------------------------------------
# Security groups
# ---------------------------------------------------------------------------

# ALB: only public HTTPS ingress, forwards to the task SG
resource "aws_security_group" "alb" {
  name        = "${local.service_full_name}-alb-sg"
  description = "ALB ingress for ${local.service_full_name}"
  vpc_id      = var.vpc_id

  # Ingress rules are defined below (aws_vpc_security_group_ingress_rule):
  # only CloudFront origin-facing IPs when restrict_alb_to_cloudfront = true.

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.service_full_name}-alb-sg"
  }
}

# Fargate task: only accepts traffic from the ALB and egresses directly to the
# internet through its own public IP (public subnet, no NAT Gateway)
resource "aws_security_group" "task" {
  name        = "${local.service_full_name}-task-sg"
  description = "ECS Fargate task for ${local.service_full_name}"
  vpc_id      = var.vpc_id

  ingress {
    description     = "From ALB only"
    from_port       = var.container_port
    to_port         = var.container_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    description = "Third-party APIs, AWS APIs and private endpoints"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.service_full_name}-task-sg"
  }
}

# ALB ingress. With restrict_alb_to_cloudfront = true (default) only CloudFront
# can reach the ALB, using the AWS managed prefix list of CloudFront
# origin-facing IPs, so nobody can bypass the CDN (and its CORS / WAF / cache
# settings) by calling the ALB DNS name directly. CloudFront talks to the ALB
# over HTTPS only, so port 80 is not opened in that mode.
data "aws_ec2_managed_prefix_list" "cloudfront_origin_facing" {
  name = "com.amazonaws.global.cloudfront.origin-facing"
}

resource "aws_vpc_security_group_ingress_rule" "alb_https_from_cloudfront" {
  count = var.restrict_alb_to_cloudfront ? 1 : 0

  security_group_id = aws_security_group.alb.id
  description       = "HTTPS from CloudFront origin-facing IPs only"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  prefix_list_id    = data.aws_ec2_managed_prefix_list.cloudfront_origin_facing.id
}

resource "aws_vpc_security_group_ingress_rule" "alb_https_public" {
  count = var.restrict_alb_to_cloudfront ? 0 : 1

  security_group_id = aws_security_group.alb.id
  description       = "HTTPS from the internet"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "alb_http_public" {
  count = var.restrict_alb_to_cloudfront ? 0 : 1

  security_group_id = aws_security_group.alb.id
  description       = "HTTP from the internet (redirected to HTTPS)"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

# Let the task reach private endpoints that already exist in the VPC
# (e.g. a database over PrivateLink / VPC Endpoint). Those endpoints usually
# have their own security group that only allows its own members, so without
# this rule the task resolves the endpoint but gets a timeout when connecting.
# Nothing is created when private_endpoint_access is empty.
resource "aws_security_group_rule" "task_to_private_endpoint" {
  for_each = var.private_endpoint_access

  type                     = "ingress"
  from_port                = each.value.port
  to_port                  = each.value.port
  protocol                 = "tcp"
  security_group_id        = each.value.security_group_id
  source_security_group_id = aws_security_group.task.id
  description              = "Allow ${local.service_full_name} Fargate tasks to reach ${each.key}"
}

# ---------------------------------------------------------------------------
# ECS cluster / logs / registry
# ---------------------------------------------------------------------------

resource "aws_ecs_cluster" "cluster" {
  name = local.service_full_name

  setting {
    name  = "containerInsights"
    value = var.container_insights ? "enabled" : "disabled"
  }

  tags = {
    Name = "${local.service_full_name}-cluster"
  }
}

# The service uses a capacity provider strategy (FARGATE + optional
# FARGATE_SPOT), so both providers must be associated with the cluster.
resource "aws_ecs_cluster_capacity_providers" "cluster" {
  cluster_name       = aws_ecs_cluster.cluster.name
  capacity_providers = ["FARGATE", "FARGATE_SPOT"]

  default_capacity_provider_strategy {
    capacity_provider = "FARGATE"
    weight            = 1
    base              = 0
  }
}

resource "aws_cloudwatch_log_group" "service" {
  name              = "/ecs/${local.service_full_name}"
  retention_in_days = var.log_retention_in_days

  tags = {
    Name = "${local.service_full_name}-logs"
  }
}

resource "aws_ecr_repository" "registry" {
  name                 = var.registry_name != null ? var.registry_name : "${local.service_full_name}-registry"
  image_tag_mutability = var.registry_tag_mutability

  image_scanning_configuration {
    scan_on_push = var.registry_scan_on_push
  }

  tags = {
    Name = "${local.service_full_name}-registry"
  }
}

# ---------------------------------------------------------------------------
# IAM
# ---------------------------------------------------------------------------

data "aws_iam_policy_document" "ecs_tasks_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

# Execution role: used by the ECS agent to pull the image from ECR, ship logs
# to CloudWatch and resolve `secrets` from SSM before the container starts.
# Equivalent to the App Runner ECR access role.
resource "aws_iam_role" "execution" {
  name               = "${local.service_full_name}-ecs-execution-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_assume.json

  tags = {
    Name = "${local.service_full_name}-ecs-execution-role"
  }
}

resource "aws_iam_role_policy_attachment" "execution_managed" {
  role       = aws_iam_role.execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# Task role: assumed by the application itself at runtime (AWS SDK calls
# from inside the container). Equivalent to the App Runner instance role.
resource "aws_iam_role" "task" {
  name               = "${local.service_full_name}-ecs-task-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_assume.json

  tags = {
    Name = "${local.service_full_name}-ecs-task-role"
  }
}

# Policy to read the SSM parameters referenced in var.ssm_secrets — attached
# to both roles: execution needs it to resolve `secrets` at container start,
# task needs it if the app itself also reads SSM at runtime.
resource "aws_iam_policy" "ssm_access_policy" {
  count       = length(var.ssm_secrets) > 0 ? 1 : 0
  name        = "${local.service_full_name}-ssm-access-policy"
  description = "Allow reading the SSM parameters used as container secrets"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "ssm:GetParameters",
          "ssm:GetParameter"
        ]
        Effect = "Allow"
        Resource = [
          for param_name in values(var.ssm_secrets) :
          "arn:aws:ssm:${var.region}:${data.aws_caller_identity.current.account_id}:parameter${param_name}"
        ]
      }
    ]
  })

  tags = {
    Name = "${local.service_full_name}-ssm-access-policy"
  }
}

resource "aws_iam_role_policy_attachment" "execution_ssm" {
  count      = length(var.ssm_secrets) > 0 ? 1 : 0
  role       = aws_iam_role.execution.name
  policy_arn = aws_iam_policy.ssm_access_policy[0].arn
}

resource "aws_iam_role_policy_attachment" "task_ssm" {
  count      = length(var.ssm_secrets) > 0 ? 1 : 0
  role       = aws_iam_role.task.name
  policy_arn = aws_iam_policy.ssm_access_policy[0].arn
}

# ---------------------------------------------------------------------------
# Task definition
# ---------------------------------------------------------------------------

resource "aws_ecs_task_definition" "service" {
  family                   = local.service_full_name
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.task_cpu
  memory                   = var.task_memory
  execution_role_arn       = aws_iam_role.execution.arn
  task_role_arn            = aws_iam_role.task.arn

  container_definitions = jsonencode([
    {
      name      = local.service_full_name
      image     = "${aws_ecr_repository.registry.repository_url}:${var.image_tag}"
      essential = true
      command   = var.start_command
      portMappings = [
        {
          containerPort = var.container_port
          protocol      = "tcp"
        }
      ]
      environment = [
        for key, value in var.environment_variables : { name = key, value = tostring(value) }
      ]
      secrets = [
        for key, param_name in var.ssm_secrets : {
          name      = key
          valueFrom = "arn:aws:ssm:${var.region}:${data.aws_caller_identity.current.account_id}:parameter${param_name}"
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.service.name
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])

  tags = {
    Name = "${local.service_full_name}-task"
  }
}

# ---------------------------------------------------------------------------
# ECS service
# ---------------------------------------------------------------------------

resource "aws_ecs_service" "service" {
  count = var.create_ecs_service ? 1 : 0

  name                              = local.service_full_name
  cluster                           = aws_ecs_cluster.cluster.id
  task_definition                   = aws_ecs_task_definition.service.arn
  desired_count                     = var.desired_count
  health_check_grace_period_seconds = 30

  # No launch_type: capacity_provider_strategy takes over. Plain on-demand
  # by default; set enable_spot_mix = true to keep an on-demand baseline and
  # add Spot replicas across the AZs, which gets you HA without doubling the
  # on-demand bill (see README).
  capacity_provider_strategy {
    capacity_provider = "FARGATE"
    weight            = 1
    base              = var.desired_count
  }

  dynamic "capacity_provider_strategy" {
    for_each = var.enable_spot_mix ? [1] : []
    content {
      capacity_provider = "FARGATE_SPOT"
      weight            = var.spot_weight
      base              = 0
    }
  }

  network_configuration {
    subnets          = var.public_subnet_ids
    security_groups  = [aws_security_group.task.id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.service.arn
    container_name   = local.service_full_name
    container_port   = var.container_port
  }

  depends_on = [
    aws_lb_listener.https,
    aws_iam_role_policy_attachment.execution_managed,
    aws_ecs_cluster_capacity_providers.cluster,
  ]

  tags = {
    Name = "${local.service_full_name}-ecs-service"
  }

  lifecycle {
    ignore_changes = [desired_count] # left to the autoscaling policy once running
  }
}
