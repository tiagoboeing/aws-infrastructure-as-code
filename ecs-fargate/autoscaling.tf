# Application Auto Scaling target for the ECS service's desired count.
# Mirrors App Runner's autoscalling_min_size / autoscalling_max_size, but
# ECS scales on CPU utilization rather than App Runner's concurrency metric.
resource "aws_appautoscaling_target" "service" {
  count = var.create_ecs_service ? 1 : 0

  service_namespace  = "ecs"
  resource_id        = "service/${aws_ecs_cluster.cluster.name}/${aws_ecs_service.service[0].name}"
  scalable_dimension = "ecs:service:DesiredCount"
  min_capacity       = var.autoscaling_min_size
  max_capacity       = var.autoscaling_max_size
}

resource "aws_appautoscaling_policy" "cpu" {
  count = var.create_ecs_service ? 1 : 0

  name               = "${local.service_full_name}-cpu-target-tracking"
  policy_type        = "TargetTrackingScaling"
  service_namespace  = aws_appautoscaling_target.service[0].service_namespace
  resource_id        = aws_appautoscaling_target.service[0].resource_id
  scalable_dimension = aws_appautoscaling_target.service[0].scalable_dimension

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    target_value       = var.autoscaling_target_cpu
    scale_in_cooldown  = 120
    scale_out_cooldown = 60
  }
}
