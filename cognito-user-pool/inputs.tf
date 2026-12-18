variable "stage" {
  default     = "dev"
  type        = string
  description = "Stage (dev, test, prod)"
}

variable "pool_name" {
  type        = string
  description = "The name of the user pool"
}

variable "route53_private_zone" {
  default = false
  type    = bool
}

variable "domain" {
  description = "Custom domain name to use on the user pool"
  type        = string
}

variable "logout_urls" {
  type        = list(string)
  description = "List of allowed logout URLs"
  default     = []
}

variable "callback_urls" {
  type        = list(string)
  description = "List of allowed callback URLs"
  default     = []
}

# Identity provider settings
variable "linkedin_credentials" {
  description = "Linkedin OIDC settings"
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "google_credentials" {
  description = "Google OAuth settings"
  type        = map(string)
  default     = {}
  sensitive   = true
}

# Custom domain
variable "route53_zone_domain" {
  default     = ""
  type        = string
  description = "Route53 zone domain (base domain)"
}

# Groups
variable "user_groups" {
  type        = list(map(string))
  description = "List of user groups"
  default     = [{ name = "Admins", description = "Admin users" }]
}

# Managed Login
variable "managed_login_version" {
  type        = number
  description = "Login page version: 1 = Hosted UI (classic), 2 = Managed Login (new UI with branding designer)"
  default     = 2

  validation {
    condition     = contains([1, 2], var.managed_login_version)
    error_message = "managed_login_version must be 1 (Hosted UI classic) or 2 (Managed Login)."
  }
}

variable "managed_login_settings_path" {
  type        = string
  description = "Path to a JSON file with Managed Login branding settings (exported from the Cognito branding designer). Empty uses Cognito defaults"
  default     = ""
}

variable "managed_login_assets" {
  type = list(object({
    category   = string # e.g. PAGE_HEADER_LOGO, FORM_LOGO, FAVICON_ICO, PAGE_BACKGROUND
    color_mode = string # LIGHT, DARK or DYNAMIC
    path       = string # local file: .png, .jpg, .jpeg, .svg, .webp or .ico
  }))
  description = "Images used by the Managed Login page (logos, favicon, backgrounds)"
  default     = []

  validation {
    condition = alltrue([
      for a in var.managed_login_assets : contains(["LIGHT", "DARK", "DYNAMIC"], a.color_mode)
    ])
    error_message = "color_mode must be LIGHT, DARK or DYNAMIC."
  }

  validation {
    condition = alltrue([
      for a in var.managed_login_assets : can(regex("(?i)\\.(png|jpe?g|svg|webp|ico)$", a.path))
    ])
    error_message = "Asset path must end with .png, .jpg, .jpeg, .svg, .webp or .ico."
  }
}
