locals {
  # Branding only exists on the new Managed Login (version 2). Hosted UI classic (version 1) uses CSS customization instead.
  managed_login_enabled = var.managed_login_version == 2

  managed_login_has_custom_settings = var.managed_login_settings_path != ""
  managed_login_has_assets          = length(var.managed_login_assets) > 0

  # When nothing custom is provided, fall back to the Cognito default style.
  managed_login_use_cognito_defaults = !local.managed_login_has_custom_settings && !local.managed_login_has_assets

  # File extension -> Cognito asset extension (ICO, JPEG, PNG, SVG, WEBP)
  managed_login_extension_map = {
    ico  = "ICO"
    jpg  = "JPEG"
    jpeg = "JPEG"
    png  = "PNG"
    svg  = "SVG"
    webp = "WEBP"
  }
}

# Managed Login branding (style) attached to the API client app.
# Design the page in the Cognito console "Branding designer", export the settings JSON
# and point `managed_login_settings_path` to it to keep the look versioned as code.
resource "aws_cognito_managed_login_branding" "api" {
  count = local.managed_login_enabled ? 1 : 0

  user_pool_id = aws_cognito_user_pool.pool.id
  client_id    = aws_cognito_user_pool_client.api.id

  use_cognito_provided_values = local.managed_login_use_cognito_defaults ? true : null

  settings = local.managed_login_use_cognito_defaults ? null : (
    local.managed_login_has_custom_settings ? file(var.managed_login_settings_path) : jsonencode({})
  )

  dynamic "asset" {
    for_each = var.managed_login_assets

    content {
      category   = asset.value.category
      color_mode = asset.value.color_mode
      extension  = local.managed_login_extension_map[lower(regex("[^.]+$", asset.value.path))]
      bytes      = filebase64(asset.value.path)
    }
  }

  depends_on = [aws_cognito_user_pool_domain.main]
}
