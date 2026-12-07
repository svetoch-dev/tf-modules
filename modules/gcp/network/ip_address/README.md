# GCP Regional IP Address Submodule

This module manages one regional static address reservation (`google_compute_address`).

## Usage

```hcl
module "ip_address" {
  source = "./ip_address"

  name         = "nat-public-ip"
  project_id   = "my-gcp-project"
  region       = "us-central1"
  address_type = "EXTERNAL"
}
```

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `name` | Address reservation name | `string` | Required |
| `project_id` | Project ID. Defaults to the provider project | `string` | `null` |
| `region` | Region. Defaults to the provider region | `string` | `null` |
| `description` | Address reservation description | `string` | `null` |
| `address` | Specific IP address to reserve. Google Cloud allocates one when omitted | `string` | `null` |
| `address_type` | `INTERNAL` or `EXTERNAL`. The provider defaults to `EXTERNAL` | `string` | `null` |
| `ip_version` | `IPV4` or `IPV6`. The provider defaults to `IPV4` | `string` | `null` |
| `ipv6_endpoint_type` | `VM` or `NETLB` for an external IPv6 address | `string` | `null` |
| `network` | VPC network resource link for reservation purposes that use a network | `string` | `null` |
| `network_tier` | Network tier for an external address, `STANDARD` or `PREMIUM` | `string` | `null` |
| `prefix_length` | Prefix length for an address range | `number` | `null` |
| `purpose` | Purpose of the address reservation | `string` | `null` |
| `subnetwork` | Subnet resource link from which to reserve the address | `string` | `null` |
| `labels` | Labels on the address reservation | `map(string)` | `null` |
| `timeouts` | Timeout overrides for address reservation operations | `object` | `null` |

## Type Details

### `timeouts`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `create` | `string` | no | Timeout for reserving the address | `"30m"` |
| `update` | `string` | no | Timeout for updating the reservation | `"30m"` |
| `delete` | `string` | no | Timeout for releasing the reservation | `"30m"` |

## Outputs

| Name | Description |
|------|-------------|
| `this` | The IP address reservation, including `address` and `self_link` |

In the parent network module, Cloud NAT can reference reservations by name through `nat_gws[].ip_address_names`.
