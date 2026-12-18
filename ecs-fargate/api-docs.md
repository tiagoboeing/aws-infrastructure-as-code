## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.0 |
| <a name="requirement_null"></a> [null](#requirement\_null) | ~> 3.2 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | ~> 6.0 |
| <a name="provider_null"></a> [null](#provider\_null) | ~> 3.2 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_acm_certificate.certificate](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate) | resource |
| [aws_acm_certificate_validation.certificate_validation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate_validation) | resource |
| [aws_appautoscaling_policy.cpu](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/appautoscaling_policy) | resource |
| [aws_appautoscaling_target.service](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/appautoscaling_target) | resource |
| [aws_cloudfront_distribution.cloudfront](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_distribution) | resource |
| [aws_cloudfront_response_headers_policy.response_headers_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_response_headers_policy) | resource |
| [aws_cloudwatch_log_group.service](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_group) | resource |
| [aws_ecr_repository.registry](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecr_repository) | resource |
| [aws_ecs_cluster.cluster](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_cluster) | resource |
| [aws_ecs_cluster_capacity_providers.cluster](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_cluster_capacity_providers) | resource |
| [aws_ecs_service.service](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_service) | resource |
| [aws_ecs_task_definition.service](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_task_definition) | resource |
| [aws_iam_policy.ssm_access_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_role.execution](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.task](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy_attachment.execution_managed](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.execution_ssm](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.task_ssm](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_lb.service](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb) | resource |
| [aws_lb_listener.http_redirect](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener) | resource |
| [aws_lb_listener.https](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener) | resource |
| [aws_lb_target_group.service](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_target_group) | resource |
| [aws_resourcegroups_group.service](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/resourcegroups_group) | resource |
| [aws_route53_record.certificate_records](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.domain_record](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.origin](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_security_group.alb](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [aws_security_group.task](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [aws_security_group_rule.task_to_private_endpoint](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group_rule) | resource |
| [aws_vpc_security_group_ingress_rule.alb_http_public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_ingress_rule) | resource |
| [aws_vpc_security_group_ingress_rule.alb_https_from_cloudfront](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_ingress_rule) | resource |
| [aws_vpc_security_group_ingress_rule.alb_https_public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_ingress_rule) | resource |
| [null_resource.repoint_existing_cloudfront_origin](https://registry.terraform.io/providers/hashicorp/null/latest/docs/resources/resource) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_cloudfront_cache_policy.managed_caching_disabled](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/cloudfront_cache_policy) | data source |
| [aws_cloudfront_origin_request_policy.managed_all_viewer_except_host_header](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/cloudfront_origin_request_policy) | data source |
| [aws_ec2_managed_prefix_list.cloudfront_origin_facing](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/ec2_managed_prefix_list) | data source |
| [aws_iam_policy_document.ecs_tasks_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_route53_zone.domain_zone](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/route53_zone) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_api_domain"></a> [api\_domain](#input\_api\_domain) | Domain name for the CloudFront distribution in front of the ALB | `string` | n/a | yes |
| <a name="input_autoscaling_max_size"></a> [autoscaling\_max\_size](#input\_autoscaling\_max\_size) | n/a | `number` | `5` | no |
| <a name="input_autoscaling_min_size"></a> [autoscaling\_min\_size](#input\_autoscaling\_min\_size) | n/a | `number` | `1` | no |
| <a name="input_autoscaling_target_cpu"></a> [autoscaling\_target\_cpu](#input\_autoscaling\_target\_cpu) | Target average CPU utilization (%) for the ECS service scaling policy | `number` | `70` | no |
| <a name="input_cloudfront_allowed_methods"></a> [cloudfront\_allowed\_methods](#input\_cloudfront\_allowed\_methods) | CloudFront | `list(string)` | <pre>[<br>  "GET",<br>  "HEAD",<br>  "OPTIONS",<br>  "PUT",<br>  "POST",<br>  "PATCH",<br>  "DELETE"<br>]</pre> | no |
| <a name="input_cloudfront_cached_methods"></a> [cloudfront\_cached\_methods](#input\_cloudfront\_cached\_methods) | n/a | `list(string)` | <pre>[<br>  "HEAD",<br>  "GET",<br>  "OPTIONS"<br>]</pre> | no |
| <a name="input_cloudfront_default_root_object"></a> [cloudfront\_default\_root\_object](#input\_cloudfront\_default\_root\_object) | n/a | `string` | `null` | no |
| <a name="input_cloudfront_http_version"></a> [cloudfront\_http\_version](#input\_cloudfront\_http\_version) | n/a | `string` | `"http2and3"` | no |
| <a name="input_container_insights"></a> [container\_insights](#input\_container\_insights) | Enable CloudWatch Container Insights on the cluster (extra CloudWatch cost) | `bool` | `true` | no |
| <a name="input_container_port"></a> [container\_port](#input\_container\_port) | Port the container listens on | `number` | `3000` | no |
| <a name="input_cors_allow_credentials"></a> [cors\_allow\_credentials](#input\_cors\_allow\_credentials) | Response headers policy (CORS) | `bool` | `true` | no |
| <a name="input_cors_allow_headers"></a> [cors\_allow\_headers](#input\_cors\_allow\_headers) | n/a | `list(string)` | <pre>[<br>  "Authorization",<br>  "Access-Control-Allow-Origin",<br>  "x-request-id",<br>  "x-amzn-trace-id",<br>  "Content-Type"<br>]</pre> | no |
| <a name="input_cors_allow_methods"></a> [cors\_allow\_methods](#input\_cors\_allow\_methods) | n/a | `list(string)` | <pre>[<br>  "GET",<br>  "POST",<br>  "PUT",<br>  "PATCH",<br>  "HEAD",<br>  "DELETE",<br>  "OPTIONS"<br>]</pre> | no |
| <a name="input_cors_allow_origins"></a> [cors\_allow\_origins](#input\_cors\_allow\_origins) | n/a | `list(string)` | `[]` | no |
| <a name="input_cors_expose_headers"></a> [cors\_expose\_headers](#input\_cors\_expose\_headers) | n/a | `list(string)` | <pre>[<br>  "Access-Control-Allow-Credentials",<br>  "Access-Control-Allow-Origin",<br>  "Access-Control-Allow-Headers"<br>]</pre> | no |
| <a name="input_cors_max_age_seconds"></a> [cors\_max\_age\_seconds](#input\_cors\_max\_age\_seconds) | n/a | `number` | `600` | no |
| <a name="input_create_ecs_service"></a> [create\_ecs\_service](#input\_create\_ecs\_service) | Set to true to create the ECS service. Set to false to skip it (useful when you need to push an image to ECR first). | `bool` | `false` | no |
| <a name="input_desired_count"></a> [desired\_count](#input\_desired\_count) | Baseline number of on-demand (FARGATE) tasks always running | `number` | `1` | no |
| <a name="input_enable_spot_mix"></a> [enable\_spot\_mix](#input\_enable\_spot\_mix) | When true, adds FARGATE\_SPOT capacity alongside the on-demand baseline for cheaper multi-AZ redundancy (1 on-demand + N spot instead of N on-demand) | `bool` | `false` | no |
| <a name="input_environment_variables"></a> [environment\_variables](#input\_environment\_variables) | Environment variables for the container | `map(string)` | `{}` | no |
| <a name="input_existing_cloudfront_distribution_id"></a> [existing\_cloudfront\_distribution\_id](#input\_existing\_cloudfront\_distribution\_id) | ID of a CloudFront distribution that already fronts this domain (e.g. the one created by the app-runner/ stack). When set, its origin is repointed to the new ALB in place (zero DNS change), and no new distribution, alias or Route53 record is created. When null, a new distribution + Route53 record is created. | `string` | `null` | no |
| <a name="input_image_tag"></a> [image\_tag](#input\_image\_tag) | n/a | `string` | `"latest"` | no |
| <a name="input_log_retention_in_days"></a> [log\_retention\_in\_days](#input\_log\_retention\_in\_days) | CloudWatch log retention for the container logs | `number` | `30` | no |
| <a name="input_origin_domain"></a> [origin\_domain](#input\_origin\_domain) | Hostname CloudFront uses to reach the ALB over HTTPS. It is added to the certificate and gets a Route53 alias to the ALB, so the TLS certificate matches. Defaults to origin-<api\_domain> | `string` | `null` | no |
| <a name="input_private_endpoint_access"></a> [private\_endpoint\_access](#input\_private\_endpoint\_access) | Private endpoints in the VPC the tasks must reach (e.g. a database over PrivateLink). Key = a friendly name; a rule is added to each endpoint security group allowing the task security group on the given port. | <pre>map(object({<br>    security_group_id = string<br>    port              = number<br>  }))</pre> | `{}` | no |
| <a name="input_public_subnet_ids"></a> [public\_subnet\_ids](#input\_public\_subnet\_ids) | Public subnets (route to an Internet Gateway, no NAT) spread across at least 2 AZs. ALB and Fargate tasks are placed here. | `list(string)` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | AWS region where the resources will be created | `string` | `"us-east-1"` | no |
| <a name="input_registry_name"></a> [registry\_name](#input\_registry\_name) | ECR repository name. Defaults to <service\_name>-<stage>-registry | `string` | `null` | no |
| <a name="input_registry_scan_on_push"></a> [registry\_scan\_on\_push](#input\_registry\_scan\_on\_push) | n/a | `bool` | `true` | no |
| <a name="input_registry_tag_mutability"></a> [registry\_tag\_mutability](#input\_registry\_tag\_mutability) | n/a | `string` | `"MUTABLE"` | no |
| <a name="input_restrict_alb_to_cloudfront"></a> [restrict\_alb\_to\_cloudfront](#input\_restrict\_alb\_to\_cloudfront) | Only allow CloudFront (AWS managed origin-facing prefix list) to reach the ALB. Set to false to expose the ALB to the internet (e.g. no CloudFront in front of it). | `bool` | `true` | no |
| <a name="input_route53_private_zone"></a> [route53\_private\_zone](#input\_route53\_private\_zone) | Route53 / ACM | `bool` | `false` | no |
| <a name="input_route53_zone_domain"></a> [route53\_zone\_domain](#input\_route53\_zone\_domain) | Route53 zone domain (base domain) | `string` | `""` | no |
| <a name="input_service_healthcheck_healthy_threshold"></a> [service\_healthcheck\_healthy\_threshold](#input\_service\_healthcheck\_healthy\_threshold) | n/a | `number` | `2` | no |
| <a name="input_service_healthcheck_interval"></a> [service\_healthcheck\_interval](#input\_service\_healthcheck\_interval) | n/a | `number` | `20` | no |
| <a name="input_service_healthcheck_path"></a> [service\_healthcheck\_path](#input\_service\_healthcheck\_path) | Health check path used by the ALB target group | `string` | `"/"` | no |
| <a name="input_service_healthcheck_timeout"></a> [service\_healthcheck\_timeout](#input\_service\_healthcheck\_timeout) | n/a | `number` | `10` | no |
| <a name="input_service_healthcheck_unhealthy_threshold"></a> [service\_healthcheck\_unhealthy\_threshold](#input\_service\_healthcheck\_unhealthy\_threshold) | n/a | `number` | `5` | no |
| <a name="input_service_name"></a> [service\_name](#input\_service\_name) | Service name | `string` | `"cluster"` | no |
| <a name="input_spot_weight"></a> [spot\_weight](#input\_spot\_weight) | Relative weight given to FARGATE\_SPOT when enable\_spot\_mix is true | `number` | `1` | no |
| <a name="input_ssm_secrets"></a> [ssm\_secrets](#input\_ssm\_secrets) | Map of environment variable names to SSM parameter names for secrets | `map(string)` | `{}` | no |
| <a name="input_stage"></a> [stage](#input\_stage) | Stage (e.g. dev, test, prod) | `string` | `"dev"` | no |
| <a name="input_start_command"></a> [start\_command](#input\_start\_command) | Container entrypoint override (optional) | `list(string)` | `null` | no |
| <a name="input_task_cpu"></a> [task\_cpu](#input\_task\_cpu) | Fargate task-level CPU units | `string` | `"512"` | no |
| <a name="input_task_memory"></a> [task\_memory](#input\_task\_memory) | Fargate task-level memory in MB | `string` | `"1024"` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | Existing VPC id where the ALB and the Fargate tasks are placed | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_alb_arn"></a> [alb\_arn](#output\_alb\_arn) | n/a |
| <a name="output_alb_dns_name"></a> [alb\_dns\_name](#output\_alb\_dns\_name) | n/a |
| <a name="output_cloudfront_domain_name"></a> [cloudfront\_domain\_name](#output\_cloudfront\_domain\_name) | null when the stack reuses an existing distribution (Path A) or the service is not created yet |
| <a name="output_ecr_repository_arn"></a> [ecr\_repository\_arn](#output\_ecr\_repository\_arn) | n/a |
| <a name="output_ecr_repository_name"></a> [ecr\_repository\_name](#output\_ecr\_repository\_name) | n/a |
| <a name="output_ecr_repository_url"></a> [ecr\_repository\_url](#output\_ecr\_repository\_url) | n/a |
| <a name="output_ecs_cluster_name"></a> [ecs\_cluster\_name](#output\_ecs\_cluster\_name) | n/a |
| <a name="output_ecs_service_name"></a> [ecs\_service\_name](#output\_ecs\_service\_name) | n/a |
| <a name="output_origin_domain"></a> [origin\_domain](#output\_origin\_domain) | Hostname CloudFront uses as origin (Route53 alias to the ALB, covered by the certificate) |
| <a name="output_target_group_arn"></a> [target\_group\_arn](#output\_target\_group\_arn) | n/a |
| <a name="output_task_definition_arn"></a> [task\_definition\_arn](#output\_task\_definition\_arn) | n/a |
