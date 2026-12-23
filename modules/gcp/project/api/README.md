# GCP Project API Submodule

This module enables one API in a Google Cloud project using [`google_project_service`](https://registry.terraform.io/providers/hashicorp/google/6.40.0/docs/resources/google_project_service). It requires Terraform 1.3 or later and Google provider 6.40.0.

## Usage

Set `disable_on_destroy = false` to leave the API enabled when Terraform stops managing it.

```hcl
module "compute_api" {
  source = "./modules/gcp/project/api"

  project_id         = "my-gcp-project"
  service            = "compute.googleapis.com"
  disable_on_destroy = false

  timeouts = {
    create = "30m"
    delete = "30m"
  }
}
```

### Through `modules/gcp`

For the default settings, pass a list of service names. Duplicate names are ignored.

```hcl
activate_apis = ["compute.googleapis.com", "pubsub.googleapis.com"]
```

For per-service settings, pass an object. Each entry accepts the [module inputs](#inputs) below. The entry key supplies the service name unless you set `service` explicitly. The project defaults to `project.id`.

```hcl
module "gcp" {
  source = "./modules/gcp"

  project = { id = "my-gcp-project", region = "us-central1" }

  activate_apis = {
    compute = {
      service            = "compute.googleapis.com"
      disable_on_destroy = false
    }
    "pubsub.googleapis.com" = {
      disable_dependent_services = false
      timeouts                   = { create = "30m" }
    }
  }
}
```

Both forms use the resolved service name as the Terraform module key and the `apis` output key. Keep service names unique in the object. Switching from a list to an object preserves resource addresses when the service names stay the same.

**The parent module defaults both disable flags to `true`.** Removing a service from `activate_apis` can disable that API and other APIs that depend on it. Set `disable_on_destroy = false` for services that should remain enabled.

## Inputs

| Name | Description | Type | Standalone default |
|------|-------------|------|--------------------|
| `service` | API service name, such as `compute.googleapis.com` | `string` | Required |
| `project_id` | Project ID. Defaults to the provider project | `string` | `null` |
| `disable_on_destroy` | Disable the API when Terraform destroys the resource | `bool` | `null` (provider default) |
| `disable_dependent_services` | Also disable dependent APIs when disabling this service | `bool` | `null` (provider default) |
| `timeouts` | Optional `create`, `read`, `update`, and `delete` durations, such as `"30m"` | `object` | `null` |

## Outputs

| Name | Description |
|------|-------------|
| `this` | The project service resource, including `id`, `project`, and `service` |

The parent exposes resources by service name, for example `module.gcp.apis["compute.googleapis.com"].id`.
