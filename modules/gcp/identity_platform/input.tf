variable "project_id" {
  description = "The project ID for the Identity Platform configuration"
  type        = string
  default     = null
}

variable "authorized_domains" {
  description = "Domains authorized for OAuth redirects"
  type        = list(string)
  default     = null
}

variable "autodelete_anonymous_users" {
  description = "Whether to automatically delete anonymous users after 30 days"
  type        = bool
  default     = null
}

variable "sign_in" {
  description = "Local sign-in methods and email address sharing settings"
  type = object(
    {
      allow_duplicate_emails = optional(bool)
      anonymous = optional(
        object(
          {
            enabled = bool
          }
        )
      )
      email = optional(
        object(
          {
            enabled           = bool
            password_required = optional(bool)
          }
        )
      )
      phone_number = optional(
        object(
          {
            enabled            = bool
            test_phone_numbers = optional(map(string))
          }
        )
      )
    }
  )
  default = null
}

variable "sms_region_config" {
  description = "Regional restrictions on verification SMS messages"
  type = object(
    {
      allow_by_default = optional(
        object(
          {
            disallowed_regions = optional(list(string))
          }
        )
      )
      allowlist_only = optional(
        object(
          {
            allowed_regions = optional(list(string))
          }
        )
      )
    }
  )
  default = null

  validation {
    condition = var.sms_region_config == null ? true : (
      (var.sms_region_config.allow_by_default != null) != (var.sms_region_config.allowlist_only != null)
    )
    error_message = "Set exactly one of allow_by_default or allowlist_only in sms_region_config."
  }
}

variable "blocking_functions" {
  description = "Functions to invoke before user creation or sign-in and the credentials to forward"
  type = object(
    {
      triggers = set(
        object(
          {
            event_type   = string
            function_uri = string
          }
        )
      )
      forward_inbound_credentials = optional(
        object(
          {
            access_token  = optional(bool)
            id_token      = optional(bool)
            refresh_token = optional(bool)
          }
        )
      )
    }
  )
  default = null
}

variable "client" {
  description = "Restrictions on user account creation and deletion through client APIs"
  type = object(
    {
      permissions = optional(
        object(
          {
            disabled_user_deletion = optional(bool)
            disabled_user_signup   = optional(bool)
          }
        )
      )
    }
  )
  default = null
}

variable "mfa" {
  description = "Multi-factor authentication policy and second factors"
  type = object(
    {
      state             = optional(string)
      enabled_providers = optional(list(string))
      provider_configs = optional(
        list(
          object(
            {
              state = optional(string)
              totp_provider_config = optional(
                object(
                  {
                    adjacent_intervals = optional(number)
                  }
                )
              )
            }
          )
        ), []
      )
    }
  )
  default = null
}

variable "monitoring" {
  description = "Request logging settings for Identity Platform"
  type = object(
    {
      request_logging = optional(
        object(
          {
            enabled = optional(bool)
          }
        )
      )
    }
  )
  default = null
}

variable "multi_tenant" {
  description = "Tenant support and default parent for tenant projects"
  type = object(
    {
      allow_tenants           = optional(bool)
      default_tenant_location = optional(string)
    }
  )
  default = null
}

variable "quota" {
  description = "Temporary override for the hourly sign-up quota per IP address"
  type = object(
    {
      sign_up_quota_config = optional(
        object(
          {
            quota          = number
            quota_duration = string
            start_time     = string
          }
        )
      )
    }
  )
  default = null
}

variable "timeouts" {
  description = "Timeouts for Identity Platform configuration operations"
  type = object(
    {
      create = optional(string)
      update = optional(string)
      delete = optional(string)
    }
  )
  default = null
}
