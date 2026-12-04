resource "google_redis_instance" "redis-instance" {
  name                    = var.name
  memory_size_gb          = var.memory_size_gb
  project                 = var.project_id
  region                  = var.region
  location_id             = var.location_id
  alternative_location_id = var.alternative_location_id
  display_name            = var.display_name
  tier                    = var.tier
  redis_version           = var.redis_version
  redis_configs           = var.redis_configs
  auth_enabled            = var.auth_enabled
  authorized_network      = var.authorized_network != null ? var.authorized_network : var.auth_network
  connect_mode            = var.connect_mode
  reserved_ip_range       = var.reserved_ip_range
  secondary_ip_range      = var.secondary_ip_range
  transit_encryption_mode = var.transit_encryption_mode
  customer_managed_key    = var.customer_managed_key
  read_replicas_mode      = var.read_replicas_mode
  replica_count           = var.replica_count
  maintenance_version     = var.maintenance_version

  labels = merge(
    {
      resource_type = "redis_instance"
      instance_name = var.name
    },
    var.labels,
  )

  dynamic "maintenance_policy" {
    for_each = var.maintenance_policy != null ? [var.maintenance_policy] : []
    content {
      description = maintenance_policy.value.description

      dynamic "weekly_maintenance_window" {
        for_each = maintenance_policy.value.weekly_maintenance_window
        content {
          day = weekly_maintenance_window.value.day

          start_time {
            hours   = weekly_maintenance_window.value.start_time.hours
            minutes = weekly_maintenance_window.value.start_time.minutes
            seconds = weekly_maintenance_window.value.start_time.seconds
            nanos   = weekly_maintenance_window.value.start_time.nanos
          }
        }
      }
    }
  }

  dynamic "persistence_config" {
    for_each = var.persistence_config != null ? [var.persistence_config] : []
    content {
      persistence_mode        = persistence_config.value.persistence_mode
      rdb_snapshot_period     = persistence_config.value.rdb_snapshot_period
      rdb_snapshot_start_time = persistence_config.value.rdb_snapshot_start_time
    }
  }

  dynamic "timeouts" {
    for_each = var.timeouts != null ? [var.timeouts] : []
    content {
      create = timeouts.value.create
      update = timeouts.value.update
      delete = timeouts.value.delete
    }
  }
}
