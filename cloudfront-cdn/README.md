# CloudFront CDN with custom domain

![Terraform](https://img.shields.io/badge/terraform-%235835CC.svg?style=for-the-badge&logo=terraform&logoColor=white)


**[Live example](https://terraform-cdn.tiagoboeing.com/)** | **[API Docs](./api-docs.md)**

> Tested with custom subdomain.

## Stack

- CloudFront
- S3
- Amazon Certificate Manager
  - Custom SSL Certificate
- Route53

## Pricing

In most cases, the price will be near to zero.

The pricing is based on the number of requests and the amount of data transferred (pay-per-use). See [AWS CloudFront Pricing](https://aws.amazon.com/cloudfront/pricing/), [AWS S3 Pricing](https://aws.amazon.com/s3/pricing/) and [AWS Route53 Pricing](https://aws.amazon.com/route53/pricing/).

> Note: The price of Route53 Hosted Zone is not included.

## How to use

Copy `terraform.tfvars.example` to `terraform.tfvars` and change the values to your needs.

```bash
# See the changes
terraform plan

# Apply the changes
terraform apply
```

> This example don't consider Remote State. You can use [Terraform Remote State](https://www.terraform.io/docs/state/remote.html) to store the state file in a remote location.