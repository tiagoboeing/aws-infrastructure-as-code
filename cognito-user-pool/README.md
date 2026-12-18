# Cognito User Pool

![Terraform](https://img.shields.io/badge/terraform-%235835CC.svg?style=for-the-badge&logo=terraform&logoColor=white)

AWS Cognito User Pool in Infrastructure as Code with Terraform. Include Identity Providers settings, just need to configure OAuth credentials.

**See [API Docs](./api-docs.md) for reference.**

This stack uses the following AWS services:

- Cognito User Pool

| Resource                    | Supported?                                         |
| --------------------------- | -------------------------------------------------- |
| Cognito native domain       | Yes. [Read this section.](#cognito-self-hosted-ui) |
| Custom domain + Certificate | Yes                                                |
| Managed Login + branding    | Yes. [Read this section.](#managed-login-branding) |

## Pricing

In most cases, the price will be near to zero. Cognito have a free tier until 50k users. See [Cognito pricing](https://aws.amazon.com/cognito/pricing/) to learn more.

## Preconfigured providers

| Provider                                                                                                           | Provider type | Variable                                                          |
| ------------------------------------------------------------------------------------------------------------------ | ------------- | ----------------------------------------------------------------- |
| ![Google](https://img.shields.io/badge/google-4285F4?style=for-the-badge&logo=google&logoColor=white)              | Google        | `google_credentials   = { client_id = "", client_secret = "" }`   |
| ![LinkedIn](https://img.shields.io/badge/linkedin-%230077B5.svg?style=for-the-badge&logo=linkedin&logoColor=white) | OIDC          | `linkedin_credentials   = { client_id = "", client_secret = "" }` |
| Login via form                                                                                                     | Cognito       |                                                                   |

> The identity will be configured only if `client_id` is defined.

## Supported variables

Create a `.tfvars` file and configure the following variables:

```tf
pool_name = "resume-dev"
stage     = "dev"
route53_zone_domain = "domain.com"
domain    = "auth.domain.com"

# Client apps
logout_urls   = ["https://..."]
callback_urls = ["https://..."]

# Identity provider settings
linkedin_credentials = { client_id = "<your-client-id>", client_secret = "<your-secret>" }
google_credentials   = { client_id = "<your-client-id>", client_secret = "<your-secret>" }

# User groups
user_groups = [{  name = "super-admins", description = "Super admin users" }]

# Managed Login (optional, see "Managed Login branding" section)
managed_login_version       = 2
managed_login_settings_path = "./branding/settings.json"
managed_login_assets = [
  { category = "PAGE_HEADER_LOGO", color_mode = "LIGHT", path = "./branding/logo.png" },
  { category = "FAVICON_ICO", color_mode = "DYNAMIC", path = "./branding/favicon.ico" }
]
```

## Usage

Configure the variable creating a `.tfvars` file and pass all the OAuth credentials to configure the identity providers.

To deploy this stack, run the following commands:

```sh
terraform init
terraform plan
terraform apply
```

> It can take a few minutes to deploy.

### Client apps

Create client apps inside [`cognito_user_pool_client.tf`](./cognito_user_pool_client.tf) file. This file contains some examples and there isn't any variable to dynamic configure because each client app can have different settings. If you need to create more than one client app, just copy and paste the example and change the name.

There are two preconfigured client apps: `api` - used to authenticate the API and supports Identity Providers - and `login-via-form` - used to authenticate using Cognito credentials (as login/phone/password).

### Cognito self-hosted UI

If you don't want to use a custom domain Cognito have a Self Hosted UI with a subdomain for it.

Just remove the `certificate.tf` file and remove all lines bellow `# Custom domain` comment inside the [`cognito_user_pool_domain.tf`](./cognito_user_pool_domain.tf) file:

> Don't forget to unset `domain` variable if is set.

### Managed Login branding

[Managed Login](https://docs.aws.amazon.com/cognito/latest/developerguide/cognito-user-pools-managed-login.html) is the new Cognito login page (passwordless, passkeys and a visual branding designer). This stack enables it by default (`managed_login_version = 2`) and attaches a branding style to the `api` client app.

| Scenario                                  | What to set                                     | Result                                           |
| ----------------------------------------- | ----------------------------------------------- | ------------------------------------------------ |
| Default Cognito look                      | nothing                                         | `use_cognito_provided_values = true`             |
| Only your logo/favicon                    | `managed_login_assets`                          | Default style + your images                      |
| Full custom style versioned as code       | `managed_login_settings_path` (+ assets)        | Colors, fonts and layout from your JSON          |
| Keep the classic Hosted UI                | `managed_login_version = 1`                     | No branding resource is created                  |

**Recommended workflow** to keep the style as code:

1. Apply the stack once with the defaults.
2. Open the Cognito console → your user pool → **Branding → Managed login** and design the page visually.
3. Export the style settings JSON (console, or `aws cognito-idp describe-managed-login-branding-by-client --user-pool-id <id> --client-id <id> --return-merged-resources`, copying the `Settings` field) into `branding/settings.json`.
4. Set `managed_login_settings_path = "./branding/settings.json"` and apply again. From now on the page only changes through code review.

Supported asset categories include `PAGE_HEADER_LOGO`, `PAGE_BACKGROUND`, `PAGE_FOOTER_LOGO`, `FORM_LOGO`, `FORM_BACKGROUND`, `FAVICON_ICO`, `FAVICON_SVG` and others. See [AssetType](https://docs.aws.amazon.com/cognito-user-identity-pools/latest/APIReference/API_AssetType.html). The file extension (`.png`, `.jpg`, `.svg`, `.webp`, `.ico`) is detected from `path`.

> Requires the AWS provider `~> 6.0` (native `aws_cognito_managed_login_branding`). If you are upgrading from an older version of this stack, run `terraform init -upgrade`.
>
> Each client app can have only one branding style. To brand more client apps, duplicate the resource in [`cognito_managed_login.tf`](./cognito_managed_login.tf) pointing to the other client.
