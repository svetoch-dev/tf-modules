# GCP Cloud NAT Gateway Submodule

This module manages one `google_compute_router_nat` on an existing Cloud Router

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
| `name` | Cloud NAT gateway name | `string` | Required |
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
| `subnetworks` | IPv4 subnet and source range selections | `list(object)` | `[]` |
| `nat64_subnetworks` | Subnet self-links for `LIST_OF_IPV6_SUBNETWORKS` | `list(string)` | `[]` |
| `min_ports_per_vm` | Minimum allocated ports per VM | `number` | `64` |
| `max_ports_per_vm` | Maximum allocated ports per VM with dynamic port allocation | `number` | `null` |
| `enable_dynamic_port_allocation` | Enables dynamic port allocation | `bool` | `false` |
| `enable_endpoint_independent_mapping` | Enables endpoint-independent mapping | `bool` | `false` |
| `icmp_idle_timeout_sec`, `udp_idle_timeout_sec` | Idle timeouts in seconds | `number` | `null` |
| `tcp_established_idle_timeout_sec`, `tcp_transitory_idle_timeout_sec`, `tcp_time_wait_timeout_sec` | TCP timeouts in seconds | `number` | `null` |
| `log_config` | Logging configuration | `object` | `null` |
| `rules` | Rules for translating matching egress traffic | `list(object)` | `[]` |
| `timeouts` | Timeout overrides for Cloud NAT operations | `object` | `null` |

## Type Details

### `subnetworks[]`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `name` | `string` | yes | Self-link of the subnet to NAT | `module.subnet.this.self_link` |
| `source_ip_ranges_to_nat` | `set(string)` | yes | Source ranges to translate. Use `ALL_IP_RANGES`, `PRIMARY_IP_RANGE`, or `LIST_OF_SECONDARY_IP_RANGES` | `["LIST_OF_SECONDARY_IP_RANGES"]` |
| `secondary_ip_range_names` | `set(string)` | no | Named secondary ranges to translate. The module passes this value directly to the provider. Set it only when `source_ip_ranges_to_nat` includes `LIST_OF_SECONDARY_IP_RANGES` | `["pods"]` |

### `log_config`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `enable` | `bool` | yes | Whether to export Cloud NAT logs | `true` |
| `filter` | `string` | yes | Events to log. Use `ERRORS_ONLY`, `TRANSLATIONS_ONLY`, or `ALL` | `"ERRORS_ONLY"` |

### `rules[]`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `rule_number` | `number` | yes | Unique number for the rule within the gateway | `100` |
| `description` | `string` | no | Description of the rule | `"Dedicated egress address"` |
| `match` | `string` | yes | CEL expression that selects traffic for the rule | `"destination.ip == '203.0.113.10'"` |
| `action` | `object` | no | Source addresses or ranges applied to matching traffic | `{ source_nat_active_ips = [module.ip_address.this.self_link] }` |

### `rules[].action`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `source_nat_active_ips` | `set(string)` | no | Static external IP address self-links used by a public NAT rule | `[module.ip_address.this.self_link]` |
| `source_nat_drain_ips` | `set(string)` | no | Previously assigned external IP address self-links to drain during an update | `[module.previous_ip.this.self_link]` |
| `source_nat_active_ranges` | `set(string)` | no | Self-links of `PRIVATE_NAT` subnets used as source ranges by a private NAT rule | `[module.private_nat_subnet.this.self_link]` |
| `source_nat_drain_ranges` | `set(string)` | no | Previously active private NAT source range subnet self-links to drain during an update | `[module.previous_private_nat_subnet.this.self_link]` |

### `timeouts`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `create` | `string` | no | Timeout for creating the gateway | `"30m"` |
| `update` | `string` | no | Timeout for updating the gateway | `"30m"` |
| `delete` | `string` | no | Timeout for deleting the gateway | `"30m"` |

## Outputs

| Name | Description |
|------|-------------|
| `this` | The Cloud NAT gateway resource (`google_compute_router_nat`) |
| `name` | Cloud NAT gateway name |
| `nat_ip_allocate_option` | Public NAT IP allocation mode, `AUTO_ONLY` or `MANUAL_ONLY` |
| `region` | Cloud NAT gateway region |
| `router_name` | Cloud Router associated with the gateway |
