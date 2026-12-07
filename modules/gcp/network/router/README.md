# GCP Cloud Router Submodule

This module manages one `google_compute_router` with Google provider 6.40.0. The parent network module calls it with `for_each` over the `routers` map and supplies the VPC and project. Cloud NAT configuration uses the parent network module's `nat_gws` map. [Provider reference](https://registry.terraform.io/providers/hashicorp/google/6.40.0/docs/resources/compute_router)

## Usage

```hcl
module "router" {
  source = "./router"

  name       = "main-router"
  project_id = "my-gcp-project"
  network    = "projects/my-gcp-project/global/networks/main"
  region     = "us-central1"

  bgp = {
    asn               = 64514
    advertise_mode    = "CUSTOM"
    advertised_groups = ["ALL_SUBNETS"]
  }
}
```

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `name` | Cloud Router name | `string` | Required |
| `network` | VPC network name, ID, or self-link | `string` | Required |
| `project_id` | Project ID. Defaults to the provider project | `string` | `null` |
| `region` | Region. Defaults to the provider region | `string` | `null` |
| `description` | Cloud Router description | `string` | `null` |
| `encrypted_interconnect_router` | Dedicates the router to encrypted Interconnect attachments | `bool` | `false` |
| `bgp` | BGP settings | `object` | `null` |
| `md5_authentication_keys` | Named BGP authentication keys. Each entry takes a `name` and a sensitive `key`. Provider 6.40.0 supports one entry | `list(object)` | `[]` |
| `timeouts` | Optional `create`, `update`, and `delete` durations | `object` | `null` |

### BGP settings

| Field | Type | Description |
|-------|------|-------------|
| `asn` | `number` | Required local BGP autonomous system number |
| `advertise_mode` | `string` | `DEFAULT` or `CUSTOM`. The provider defaults to `DEFAULT` |
| `advertised_groups` | `list(string)` | Prefix groups advertised in custom mode. Use `["ALL_SUBNETS"]` to advertise subnet ranges |
| `advertised_ip_ranges` | `list(object)` | Custom prefixes. Each entry takes a CIDR `range` and an optional `description` |
| `identifier_range` | `string` | Link-local IPv4 CIDR used for BGP identifiers |
| `keepalive_interval` | `number` | Seconds between BGP keepalive messages |

The `this` output exposes the router resource and is sensitive because it can contain BGP authentication keys.

## Upgrading existing networks

Existing routers keep their Terraform addresses, such as `module.network["main"].module.cloud_routers["main-router"].google_compute_router.router`.
