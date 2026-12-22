# GCP Identity Platform Submodule

This module manages one [`google_identity_platform_config`](https://registry.terraform.io/providers/hashicorp/google/6.40.0/docs/resources/identity_platform_config) per project. It requires Terraform 1.3 or later and Google provider 6.40.0.

## Usage

Enable the Identity Toolkit API (`identitytoolkit.googleapis.com`) in the project before using the submodule directly.

```hcl
module "identity_platform" {
  source = "./identity_platform"

  project_id         = "my-gcp-project"
  authorized_domains = ["app.example.com", "my-gcp-project.firebaseapp.com"]

  sign_in = {
    email = {
      enabled           = true
      password_required = true
    }
  }

  mfa = {
    state = "ENABLED"
    provider_configs = [
      {
        state = "ENABLED"
        totp_provider_config = {
          adjacent_intervals = 1
        }
      }
    ]
  }
}
```

### Through `modules/gcp`

The parent module uses `project.id` and waits for API activation. Include the Identity Toolkit API in `activate_apis` if Terraform should enable it. Omit `identity_platform` or set it to `null` to leave the configuration unmanaged. An empty object (`{}`) enables management with provider defaults.

```hcl
module "gcp" {
  source = "./modules/gcp"

  project = {
    id     = "my-gcp-project"
    region = "us-central1"
  }

  activate_apis = ["identitytoolkit.googleapis.com"]

  identity_platform = {
    sign_in = {
      email = {
        enabled           = true
        password_required = true
      }
    }

    monitoring = {
      request_logging = { enabled = true }
    }
  }
}
```

### Existing projects

Identity Platform initializes the configuration once per project. Removing the resource from Terraform management leaves the configuration in Google Cloud. To adopt an existing configuration, import it at the address matching your module call and review the plan.

```sh
# Direct submodule
terraform import module.identity_platform.google_identity_platform_config.main projects/my-gcp-project/config

# Through modules/gcp
terraform import 'module.gcp.module.identity_platform[0].google_identity_platform_config.main' projects/my-gcp-project/config
```

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `project_id` | Project ID. Defaults to the provider project | `string` | `null` |
| `authorized_domains` | Domains authorized for OAuth redirects | `list(string)` | `null` |
| `autodelete_anonymous_users` | Automatically delete anonymous users after 30 days | `bool` | `null` |
| `sign_in` | Local sign-in methods and email address sharing | `object` | `null` |
| `sms_region_config` | Regions that can receive verification SMS messages | `object` | `null` |
| `blocking_functions` | Functions that run before account creation or sign-in | `object` | `null` |
| `client` | Restrictions on self-service account operations | `object` | `null` |
| `mfa` | Multi-factor authentication policy and second factors | `object` | `null` |
| `monitoring` | Request logging settings | `object` | `null` |
| `multi_tenant` | Tenant support and default parent for tenant projects | `object` | `null` |
| `quota` | Temporary sign-up quota override | `object` | `null` |
| `timeouts` | Operation timeout overrides | `object` | `null` |

## Type Details

Dotted fields belong to nested objects. Required fields apply when you supply their containing object.

### `sign_in`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `allow_duplicate_emails` | `bool` | no | Allow multiple accounts to share an email address | `false` |
| `anonymous.enabled` | `bool` | yes | Enable anonymous sign-in | `true` |
| `email.enabled` | `bool` | yes | Enable email sign-in | `true` |
| `email.password_required` | `bool` | no | Require a password. Set to `false` to also allow email links | `true` |
| `phone_number.enabled` | `bool` | yes | Enable phone number sign-in | `true` |
| `phone_number.test_phone_numbers` | `map(string)` | no | Map fictional phone numbers to test verification codes | `{ "+16505550123" = "012345" }` |

### `sms_region_config`

Choose exactly one policy object. Use two-letter region codes for the destination phone numbers.

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `allow_by_default.disallowed_regions` | `list(string)` | no | Block these regions and allow all others | `["GB"]` |
| `allowlist_only.allowed_regions` | `list(string)` | no | Allow only these regions | `["US", "CA"]` |

### `blocking_functions`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `triggers` | `set(object)` | yes | At least one event and function URI pair | `[{ event_type = "beforeSignIn", function_uri = module.function.uri }]` |
| `forward_inbound_credentials.access_token` | `bool` | no | Forward the OAuth access token | `false` |
| `forward_inbound_credentials.id_token` | `bool` | no | Forward the OIDC ID token | `false` |
| `forward_inbound_credentials.refresh_token` | `bool` | no | Forward the OAuth refresh token | `false` |

### `blocking_functions.triggers[]`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `event_type` | `string` | yes | Event to intercept, either `beforeCreate` or `beforeSignIn` | `"beforeSignIn"` |
| `function_uri` | `string` | yes | HTTP trigger URI of the Cloud Function | `"https://us-central1-my-gcp-project.cloudfunctions.net/before-sign-in"` |

### `client`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `permissions.disabled_user_deletion` | `bool` | no | Prevent users from deleting their own accounts | `true` |
| `permissions.disabled_user_signup` | `bool` | no | Prevent users from registering new accounts | `false` |

### `mfa`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `state` | `string` | no | Project policy, one of `DISABLED`, `ENABLED`, or `MANDATORY` | `"ENABLED"` |
| `enabled_providers` | `list(string)` | no | Use `PHONE_SMS` for SMS verification | `["PHONE_SMS"]` |
| `provider_configs` | `list(object)` | no | Second factors with additional settings. Defaults to `[]` | `[{ state = "ENABLED", totp_provider_config = { adjacent_intervals = 1 } }]` |

### `mfa.provider_configs[]`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `state` | `string` | no | Factor policy, one of `DISABLED`, `ENABLED`, or `MANDATORY` | `"ENABLED"` |
| `totp_provider_config.adjacent_intervals` | `number` | no | Adjacent time intervals accepted when verifying a time-based one-time password | `1` |

### `monitoring`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `request_logging.enabled` | `bool` | no | Send request logs to Cloud Logging | `true` |

### `multi_tenant`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `allow_tenants` | `bool` | no | Allow tenants in the project | `true` |
| `default_tenant_location` | `string` | no | Parent folder or organization for tenant projects | `"folders/123"` |

### `quota.sign_up_quota_config`

Supply all three fields together for a temporary quota override.

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `quota` | `number` | yes | Sign-ups per IP address per hour in this project, from 1 to 1000 | `100` |
| `quota_duration` | `string` | yes | Duration in seconds with an `s` suffix | `"7200s"` |
| `start_time` | `string` | yes | RFC 3339 timestamp when the override starts | `"2030-01-01T00:00:00Z"` |

### `timeouts`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `create` | `string` | no | Timeout for creating the configuration | `"30m"` |
| `update` | `string` | no | Timeout for updating the configuration | `"30m"` |
| `delete` | `string` | no | Timeout for the Terraform delete operation | `"30m"` |

## Outputs

| Name | Description |
|------|-------------|
| `this` | The full `google_identity_platform_config` resource. Marked sensitive because it can contain the client API key |

The parent module exposes the same sensitive value as `module.gcp.identity_platform`, or `null` when unmanaged.
