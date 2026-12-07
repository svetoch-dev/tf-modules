# GCP Cloud NAT Gateway Submodule

This module manages one `google_compute_router_nat` on an existing Cloud Router with Google provider 6.40.0. The parent network module calls it with `for_each` over the `nat_gws` map. [Provider reference](https://registry.terraform.io/providers/hashicorp/google/6.40.0/docs/resources/compute_router_nat)

## Usage

```hcl
module "nat_gw" {
  source = "./nat_gw"

  name        = "main-nat"
  router_name = "main-router"
  project_id  = "my-gcp-project"
  region      = "us-central1"

  log_config = {
    enable = true
    filter = "ERRORS_ONLY"
  }
}
```

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `name` | Gateway name. An empty string generates a name with the prefix `cloud-nat-` | `string` | `""` |
| `router_name` | Existing Cloud Router name or self-link | `string` | Required |
| `project_id` | Project ID. Defaults to the provider project | `string` | `null` |
| `region` | Region. Defaults to the provider region | `string` | `null` |
| `type` | `PUBLIC` or `PRIVATE`. The provider defaults to `PUBLIC` | `string` | `null` |
| `nat_ip_allocate_option` | `AUTO_ONLY` or `MANUAL_ONLY` for public NAT. The module uses manual allocation when `nat_ips` is nonempty or `initial_nat_ips` is set | `string` | `null` |
| `auto_network_tier` | Network tier for automatically allocated public IPs, `STANDARD` or `PREMIUM` | `string` | `null` |
| `endpoint_types` | Endpoint types served by the gateway | `list(string)` | `null` |
| `nat_ips` | Static external IP address self-links | `list(string)` | `[]` |
| `drain_nat_ips` | Previously assigned external IP address self-links to drain | `list(string)` | `[]` |
| `initial_nat_ips` | Initial external IP address self-links for use with a `RouterNatAddress` resource. Leave `nat_ips` and `drain_nat_ips` empty when setting it | `list(string)` | `null` |
| `source_subnetwork_ip_ranges_to_nat` | Source subnet selection mode | `string` | `"ALL_SUBNETWORKS_ALL_IP_RANGES"` |
| `source_subnetwork_ip_ranges_to_nat64` | NAT64 subnet selection mode | `string` | `null` |
| `subnetworks` | Subnet selections. Each entry takes a subnet self-link as `name`, a set of `source_ip_ranges_to_nat`, and optional `secondary_ip_range_names` | `list(object)` | `[]` |
| `nat64_subnetworks` | Subnet self-links for `LIST_OF_IPV6_SUBNETWORKS` | `list(string)` | `[]` |
| `min_ports_per_vm` | Minimum allocated ports per VM | `number` | `64` |
| `max_ports_per_vm` | Maximum allocated ports per VM with dynamic port allocation | `number` | `null` |
| `enable_dynamic_port_allocation` | Enables dynamic port allocation | `bool` | `false` |
| `enable_endpoint_independent_mapping` | Enables endpoint-independent mapping | `bool` | `false` |
| `icmp_idle_timeout_sec`, `udp_idle_timeout_sec` | Idle timeouts in seconds | `number` | `null` |
| `tcp_established_idle_timeout_sec`, `tcp_transitory_idle_timeout_sec`, `tcp_time_wait_timeout_sec` | TCP timeouts in seconds | `number` | `null` |
| `log_config` | Logging configuration with `enable` and `filter` fields | `object` | `null` |
| `rules` | NAT rules with a `rule_number`, CEL `match`, optional `description`, and optional `action` | `list(object)` | `[]` |
| `timeouts` | Optional `create`, `update`, and `delete` durations | `object` | `null` |

A rule's `action` accepts `source_nat_active_ips` and `source_nat_drain_ips` for public NAT, or `source_nat_active_ranges` and `source_nat_drain_ranges` for private NAT.

In the parent network module, `subnetworks[].name` and `nat64_subnetworks` refer to subnet keys in the gateway's region. `ip_address_names` resolves addresses from the network module and combines them with any explicit `nat_ips`. An explicit `log_config` takes precedence over `log_config_enable` and `log_config_filter`.

## Upgrading existing networks

Existing gateways keep their Terraform addresses, such as `module.network["main"].module.cloud_nats["main-nat"].google_compute_router_nat.main`. The parent `nats` output continues to expose `name`, `nat_ip_allocate_option`, `region`, `router_name`, and the IP addresses resolved from `ip_address_names` in `ips`.
