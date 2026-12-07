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
| `md5_authentication_keys` | Named BGP authentication keys. Provider 6.40.0 supports one entry | `list(object)` | `[]` |
| `timeouts` | Timeout overrides for router operations | `object` | `null` |

## Type Details

### `bgp`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `asn` | `number` | yes | Local BGP autonomous system number | `64514` |
| `advertise_mode` | `string` | no | `DEFAULT` or `CUSTOM`. The provider defaults to `DEFAULT` | `"CUSTOM"` |
| `advertised_groups` | `list(string)` | no | Prefix groups advertised in custom mode. Use `["ALL_SUBNETS"]` to advertise subnet ranges | `["ALL_SUBNETS"]` |
| `advertised_ip_ranges` | `list(object)` | no | Custom prefixes to advertise. Defaults to an empty list | `[{ range = "10.20.0.0/16" }]` |
| `identifier_range` | `string` | no | Link-local IPv4 CIDR used for BGP identifiers | `"169.254.10.0/30"` |
| `keepalive_interval` | `number` | no | Seconds between BGP keepalive messages | `20` |

### `bgp.advertised_ip_ranges[]`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `range` | `string` | yes | CIDR prefix to advertise | `"10.20.0.0/16"` |
| `description` | `string` | no | Description of the advertised prefix | `"Application subnets"` |

### `md5_authentication_keys[]`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `name` | `string` | yes | Key name referenced by the BGP peer | `"peer-auth"` |
| `key` | `string` | yes | Sensitive MD5 authentication key value | `var.bgp_authentication_key` |

### `timeouts`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `create` | `string` | no | Timeout for creating the router | `"30m"` |
| `update` | `string` | no | Timeout for updating the router | `"30m"` |
| `delete` | `string` | no | Timeout for deleting the router | `"30m"` |

## Outputs

| Name | Description |
|------|-------------|
| `this` | The router resource. This output is sensitive because it can contain BGP authentication keys |
