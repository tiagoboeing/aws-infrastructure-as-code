# ECS Fargate stack (App Runner alternative, no NAT Gateway)

![Terraform](https://img.shields.io/badge/terraform-%235835CC.svg?style=for-the-badge&logo=terraform&logoColor=white)

Runs a containerized HTTP API on **ECS Fargate** behind an **Application Load Balancer** and **CloudFront**, with ECR, ACM, Route53, SSM secrets and CPU autoscaling. It was built to replace an [App Runner](../app-runner) service while keeping costs low:

- **No NAT Gateway**: tasks run in public subnets with their own public IP for outbound calls.
- **Cheap multi-AZ**: an on-demand baseline plus optional `FARGATE_SPOT` replicas.
- **Zero-DNS migration**: it can repoint the origin of an existing CloudFront distribution (e.g. the one in front of App Runner) to the new ALB.

**See [API Docs](./api-docs.md) for reference.**

```mermaid
---
config:
  layout: fixed
---
flowchart TD
    Users["Users"] --> CloudFront["CloudFront Distribution"]
    CloudFront -->|"HTTPS to origin-api.example.com, origin-facing IPs only"| ALB["Application Load Balancer"]
    ALB --> Service["ECS Service (Fargate + Fargate Spot)"]
    ECR["ECR Repository"] --> TaskDef["Task Definition"]
    SSM["SSM Parameters"] --> TaskDef
    TaskDef --> Service
    Service -->|"public IP, no NAT"| Internet["Third-party APIs"]
    Service -.->|"optional"| Endpoint["Private endpoint (e.g. database PrivateLink)"]
    ACM["ACM Certificate"] --> ALB & CloudFront
    Route53["Route53"] --> CloudFront
    Route53 -->|"origin-api alias"| ALB
```

> [!NOTE]
> This stack **reuses an existing VPC** (it does not create one). You need public subnets (route to an Internet Gateway) in at least 2 AZs.
> Use [`terraform-backend`](../terraform-backend) to create the remote state and copy `backend.tf.example` to `backend.tf`.

## Resources

| Resource | Purpose |
| --- | --- |
| ECS Cluster + capacity providers | `FARGATE` and `FARGATE_SPOT` |
| ECS Service + Task Definition | Container with env vars and secrets from SSM Parameter Store |
| Application Load Balancer | HTTPS listener (TLS 1.3 policy), target group with health check |
| Security groups | ALB only reachable from CloudFront; task only reachable from the ALB |
| Application Auto Scaling | CPU target tracking |
| ECR Repository | Image registry with scan on push |
| CloudFront | Caching disabled (API), CORS response headers policy, HTTP/2 and HTTP/3 |
| ACM + Route53 | One certificate (us-east-1) for the API domain and the origin hostname, DNS validation, alias records |
| CloudWatch Logs + Container Insights | Container logs and metrics |
| Resource Group | Every resource tagged with the service |

## App Runner vs. this stack

App Runner bundles ingress, compute and egress networking into one service. ECS Fargate doesn't: each of those is a resource you own, which is why this stack has more files.

| Concern | App Runner | This stack |
| --- | --- | --- |
| Ingress / load balancer | Built in | `alb.tf`: an ALB (~US$ 16/month base + LCU) |
| Outbound to the internet from a VPC | VPC Connector → **NAT Gateway** (~US$ 33/month + data processed) | Task in a **public subnet with a public IP**: no NAT |
| Private endpoints (database over PrivateLink) | Through the VPC Connector | Same VPC endpoint, allowed by `private_endpoint_access` |
| Scaling | Managed, by concurrent requests | `autoscaling.tf`: CPU target tracking |
| High availability | Managed, no control over AZs | Tasks spread across the subnets/AZs you pass, with optional Spot replicas |

> [!IMPORTANT]
> **Public IPv4 is not free.** Since 2024 AWS charges about US$ 0.005/hour (~US$ 3.60/month) for each public IPv4 address. Each running task and each ALB node has one. With 1 to 3 tasks this is still much cheaper than a NAT Gateway; with dozens of tasks, compare it against a NAT Gateway or IPv6.

The tasks have a public IP but **are not reachable from the internet**: the task security group only accepts traffic from the ALB security group.

## High availability and Fargate Spot

- `desired_count` is the number of **on-demand** tasks always running (the guaranteed floor).
- `enable_spot_mix = true` adds `FARGATE_SPOT` capacity on top of that baseline. Spot costs up to 70% less, and the scheduler spreads the tasks across the AZs of `public_subnet_ids`.
- Only Spot replicas can be interrupted (with a 2-minute warning); the on-demand baseline never is. Make sure the app handles `SIGTERM` and shuts down gracefully.

## Why CloudFront uses `origin-<api_domain>` instead of the ALB DNS name

CloudFront talks to the ALB over HTTPS and, like every HTTPS client, checks that the ALB certificate matches the name it connected to. Because the `Host` header is not forwarded (`AllViewerExceptHostHeader`), that name is the **origin domain**. With the raw ALB DNS name (`xxx.us-east-1.elb.amazonaws.com`) as origin, the check fails against a certificate for `api.example.com`, and CloudFront answers **502**.

So the stack creates `origin-api.example.com` (override with `origin_domain`): a Route53 alias to the ALB, also included in the certificate as a SAN. CloudFront uses it as origin, and traffic stays encrypted all the way to the ALB.

## Security

- `restrict_alb_to_cloudfront = true` (default): the ALB only accepts HTTPS from the AWS managed prefix list `com.amazonaws.global.cloudfront.origin-facing`. Nobody can call the ALB DNS name directly and bypass CloudFront. In this mode port 80 is not opened, because CloudFront talks to the ALB over HTTPS only.
- The ALB drops invalid header fields (`drop_invalid_header_fields`) and uses the `ELBSecurityPolicy-TLS13-1-2-2021-06` policy.
- Secrets are never in the task definition: `ssm_secrets` maps environment variable names to SSM parameter names. The execution role can read **only** those parameters.

> [!TIP]
> The managed prefix list counts as many rules in a security group (one per CIDR). If you hit the "rules per security group" quota, request an increase or set `restrict_alb_to_cloudfront = false` and protect the ALB another way (e.g. a secret header checked by a WAF rule).

## Usage

1. Copy `backend.tf.example` to `backend.tf` and `terraform.tfvars.example` to `terraform.tfvars`, then fill in your values.
2. First apply with `create_ecs_service = false`. This creates the ECR repository, ALB, certificate and cluster, but no service yet (there is no image to run).

   ```sh
   terraform init
   terraform apply
   ```

3. Build and push your image to the repository in the `ecr_repository_url` output, with the tag in `image_tag` (default `latest`).
4. Set `create_ecs_service = true` and apply again.

> [!NOTE]
> `desired_count` is ignored after the service is created (`lifecycle.ignore_changes`), because autoscaling owns it from then on.

## Migrating from App Runner without DNS changes

When the domain is already served by a CloudFront distribution (such as the one created by the [`app-runner`](../app-runner) stack), CloudFront rejects a second distribution with the same alias. Instead of a DNS cutover, set:

```tf
existing_cloudfront_distribution_id = "E1234567890ABC"
```

With that, the stack **does not create** a distribution or the API alias record. After the service is up, [`scripts/repoint-cloudfront-origin.sh`](./scripts/repoint-cloudfront-origin.sh) changes the origin of the existing distribution to `origin-<api_domain>` (the ALB). Requirements: AWS CLI and `jq` on the machine running Terraform, and `cloudfront:GetDistributionConfig` + `cloudfront:UpdateDistribution` permissions. Rolling back is running the script again with the old origin domain.

> [!WARNING]
> That distribution belongs to **another** Terraform state. After the migration, update its origin in that stack too (or move it to this one with `terraform state mv` / `import`). Otherwise the next `apply` there reverts the origin back to App Runner.

## Pricing

Main costs, us-east-1, 1 task of 0.5 vCPU / 1 GB running all month (check the [ECS](https://aws.amazon.com/fargate/pricing/), [ELB](https://aws.amazon.com/elasticloadbalancing/pricing/) and [VPC](https://aws.amazon.com/vpc/pricing/) pricing pages for current values):

- Fargate on-demand: ~US$ 18/month (Spot replicas cost up to 70% less)
- ALB: ~US$ 16/month + LCU
- Public IPv4: ~US$ 3.60/month per task and per ALB node
- CloudFront, ECR, CloudWatch and Route53: usage based, usually low for an API
