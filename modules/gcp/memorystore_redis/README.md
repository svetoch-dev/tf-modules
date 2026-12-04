# Memorystore for Redis Submodule

This submodule manages a Memorystore for Redis instance (`google_redis_instance`). It requires Terraform 1.3 or later and uses the Google provider version 6.40.0. [Provider reference](https://registry.terraform.io/providers/hashicorp/google/6.40.0/docs/resources/redis_instance)

## Usage

```hcl
module "redis" {
  source         = "./memorystore_redis"
  project_id     = "my-gcp-project"
  name           = "app-cache"
  region         = "us-central1"
  memory_size_gb = 5
  tier           = "STANDARD_HA"
  redis_version  = "REDIS_7_2"
  auth_network   = "projects/my-gcp-project/global/networks/main"
  auth_enabled   = true

  labels = {
    environment = "production"
  }

  maintenance_policy = {
    weekly_maintenance_window = [{
      day        = "SUNDAY"
      start_time = { hours = 4 }
    }]
  }

  persistence_config = {
    persistence_mode    = "RDB"
    rdb_snapshot_period = "TWELVE_HOURS"
  }
}
```

These inputs are also available on each entry in the parent GCP module's `redis_instances` map.

## Inputs

| Name | Description | Type | Default | Required | Example |
|------|-------------|------|---------|:--------:|---------|
| `name` | Instance name | `string` | n/a | yes | `"app-cache"` |
| `memory_size_gb` | Instance memory in GiB | `number` | n/a | yes | `5` |
| `project_id` | Instance project. Defaults to the provider project | `string` | `null` | no | `"my-gcp-project"` |
| `region` | Instance region. Defaults to the provider region | `string` | `null` | no | `"us-central1"` |
| `location_id` | Primary zone. Memorystore chooses a zone if omitted | `string` | `null` | no | `"us-central1-a"` |
| `alternative_location_id` | Secondary zone for `STANDARD_HA`. Must differ from the primary zone | `string` | `null` | no | `"us-central1-b"` |
| `display_name` | Instance display name | `string` | `null` | no | `"Application cache"` |
| `tier` | Service tier, `BASIC` or `STANDARD_HA` | `string` | n/a | yes | `"STANDARD_HA"` |
| `redis_version` | Redis software version | `string` | n/a | yes | `"REDIS_7_2"` |
| `redis_configs` | Redis configuration parameters | `map(string)` | `null` | no | `{ maxmemory-policy = "allkeys-lru" }` |
| `auth_enabled` | Enables Redis AUTH | `bool` | `false` | no | `true` |
| `auth_network` | Authorized VPC network used when `authorized_network` is unset | `string` | n/a | yes | `"projects/my-gcp-project/global/networks/main"` |
| `authorized_network` | Full resource name of the authorized VPC network. Takes precedence over `auth_network` | `string` | `null` | no | `"projects/my-gcp-project/global/networks/main"` |
| `connect_mode` | `DIRECT_PEERING` or `PRIVATE_SERVICE_ACCESS`. The provider defaults to `DIRECT_PEERING` | `string` | `null` | no | `"PRIVATE_SERVICE_ACCESS"` |
| `reserved_ip_range` | Reserved CIDR block for direct peering or allocated range name for private service access | `string` | `null` | no | `"10.42.0.0/29"` |
| `secondary_ip_range` | Additional replica range. Specify a /28 CIDR for direct peering, an allocated range name for private service access, or `"auto"` | `string` | `null` | no | `"auto"` |
| `transit_encryption_mode` | TLS mode, `SERVER_AUTHENTICATION` or `DISABLED`. The provider defaults to `DISABLED` | `string` | `null` | no | `"SERVER_AUTHENTICATION"` |
| `customer_managed_key` | Cloud KMS key for encryption at rest | `string` | `null` | no | `"projects/my-gcp-project/locations/us-central1/keyRings/redis/cryptoKeys/cache"` |
| `read_replicas_mode` | `READ_REPLICAS_ENABLED` or `READ_REPLICAS_DISABLED`. Memorystore defaults to disabled | `string` | `null` | no | `"READ_REPLICAS_ENABLED"` |
| `replica_count` | Number of replica nodes. Use 0 for `BASIC`, 1 for `STANDARD_HA` without read replicas, or 1 to 5 with read replicas enabled | `number` | `null` | no | `2` |
| `labels` | Labels to merge with `resource_type = "redis_instance"` and `instance_name = var.name`. Supplied keys take precedence | `map(string)` | `{}` | no | `{ environment = "production" }` |
| `maintenance_version` | Version to apply through a self-service maintenance update | `string` | `null` | no | An available maintenance version for the instance |
| `maintenance_policy` | Weekly maintenance policy | `object` | `null` | no | `{ weekly_maintenance_window = [{ day = "SUNDAY", start_time = { hours = 4 } }] }` |
| `persistence_config` | RDB snapshot configuration | `object` | `null` | no | `{ persistence_mode = "RDB", rdb_snapshot_period = "TWELVE_HOURS" }` |
| `timeouts` | Timeouts for instance operations | `object` | `null` | no | `{ create = "30m" }` |

## Type Details

### `maintenance_policy`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `description` | `string` | no | Policy description, up to 512 characters | `"Sunday maintenance"` |
| `weekly_maintenance_window` | `list(object)` | no | Weekly window. Memorystore supports one window per policy | `[{ day = "SUNDAY", start_time = { hours = 4 } }]` |

### `maintenance_policy.weekly_maintenance_window[]`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `day` | `string` | yes | Uppercase day of the week | `"SUNDAY"` |
| `start_time` | `object` | yes | Start time in UTC | `{ hours = 4 }` |

### `maintenance_policy.weekly_maintenance_window[].start_time`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `hours` | `number` | no | Hour of the day, from 0 to 23 | `4` |
| `minutes` | `number` | no | Minute of the hour, from 0 to 59 | `30` |
| `seconds` | `number` | no | Second of the minute, normally from 0 to 59 | `0` |
| `nanos` | `number` | no | Fractional second in nanoseconds, from 0 to 999999999 | `0` |

### `persistence_config`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `persistence_mode` | `string` | no | `RDB` enables snapshots and `DISABLED` disables them | `"RDB"` |
| `rdb_snapshot_period` | `string` | no | Snapshot interval. Use `ONE_HOUR`, `SIX_HOURS`, `TWELVE_HOURS`, or `TWENTY_FOUR_HOURS` | `"TWELVE_HOURS"` |
| `rdb_snapshot_start_time` | `string` | no | Initial snapshot time in RFC3339 UTC. Defaults to the current time | `"2027-01-03T04:00:00Z"` |

### `timeouts`

| Field | Type | Required | Description | Example |
|-------|------|:--------:|-------------|---------|
| `create` | `string` | no | Create timeout. Defaults to 20 minutes | `"30m"` |
| `update` | `string` | no | Update timeout. Defaults to 20 minutes | `"30m"` |
| `delete` | `string` | no | Delete timeout. Defaults to 20 minutes | `"30m"` |

## Outputs

| Name | Description |
|------|-------------|
| `host` | IP address of the Redis endpoint |
| `port` | Port of the Redis endpoint |
| `password` | Sensitive Redis AUTH string, populated when AUTH is enabled |

The parent GCP module's `redis` output is sensitive because it includes each instance's AUTH string.
