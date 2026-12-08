# GCP Subnet Submodule

This module manages one `google_compute_subnetwork` with Google provider 6.40.0. The parent network module calls it with `for_each` over the `subnets` map and supplies the VPC and project. [Provider reference](https://registry.terraform.io/providers/hashicorp/google/6.40.0/docs/resources/compute_subnetwork)

## Usage

```hcl
module "subnets" {
  source   = "./subnet"
  for_each = var.subnets

  name          = each.key
  project_id    = "my-gcp-project"
  network       = "projects/my-gcp-project/global/networks/main"
  region        = each.value.region
  ip_cidr_range = each.value.ip_cidr_range
}
```

`name` and `network` are required. Set `ip_cidr_range` or `reserved_internal_range` as appropriate for IPv4. If omitted, `project_id` and `region` come from the provider configuration. Use `log_config` to configure VPC Flow Logs. Each entry in `secondary_ip_range` takes a `range_name` and either an `ip_cidr_range` or a `reserved_internal_range`. To clear the secondary ranges, use an empty list with `send_secondary_ip_range_if_empty = true`.

## Type Details

### `log_config`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `aggregation_interval` | `string` | no | How often flow records are aggregated | `"INTERVAL_30_SEC"` |
| `flow_sampling` | `number` | no | Fraction of flow records sampled, from 0 to 1 | `0.5` |
| `metadata` | `string` | no | Metadata mode. Use `INCLUDE_ALL_METADATA`, `EXCLUDE_ALL_METADATA`, or `CUSTOM_METADATA` | `"CUSTOM_METADATA"` |
| `metadata_fields` | `set(string)` | no | Metadata fields to include when `metadata` is `CUSTOM_METADATA` | `["src_instance"]` |
| `filter_expr` | `string` | no | Expression that selects the flows to log | `"true"` |

### `secondary_ip_range[]`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `range_name` | `string` | yes | Name of the secondary range within the subnet | `"pods"` |
| `ip_cidr_range` | `string` | conditional | Secondary IPv4 CIDR. Required when `reserved_internal_range` is omitted | `"10.20.0.0/16"` |
| `reserved_internal_range` | `string` | no | Network Connectivity internal range that supplies the secondary IPv4 CIDR | `"networkconnectivity.googleapis.com/projects/my-gcp-project/locations/global/internalRanges/pods"` |

### `timeouts`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `create` | `string` | no | Timeout for creating the subnet | `"30m"` |
| `update` | `string` | no | Timeout for updating the subnet | `"30m"` |
| `delete` | `string` | no | Timeout for deleting the subnet | `"30m"` |

## Outputs

| Name | Description |
|------|-------------|
| `this` | The subnet resource, including its ID and self-link |

The parent network module exposes subnets by name.
