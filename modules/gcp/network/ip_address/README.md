# GCP Regional IP Address Submodule

This module manages one regional static address reservation (`google_compute_address`) with Google provider 6.40.0. The parent network module uses `for_each` to reserve one address per `ip_addresses` entry, keyed by address name. [Provider reference](https://registry.terraform.io/providers/hashicorp/google/6.40.0/docs/resources/compute_address)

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
| `timeouts` | Optional `create`, `update`, and `delete` durations | `object` | `null` |

The `this` output exposes the reservation, including `address` and `self_link`. In the parent network module, Cloud NAT can still reference reservations by name through `nat_gws[].ip_address_names`.

## Upgrading existing networks

Move each existing address reservation to its new state address before applying this upgrade. This example moves `nat-public-ip` in the `main` network.

```sh
terraform state mv \
  'module.network["main"].google_compute_address.ip_addresses["nat-public-ip"]' \
  'module.network["main"].module.ip_address["nat-public-ip"].google_compute_address.this'
```

Use the module prefix and address key shown by `terraform state list`. After the moves, check that `terraform plan` preserves the existing reservations.
