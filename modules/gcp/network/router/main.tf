resource "google_compute_router" "router" {
  name                          = var.name
  network                       = var.network
  project                       = var.project_id
  region                        = var.region
  description                   = var.description
  encrypted_interconnect_router = var.encrypted_interconnect_router

  dynamic "bgp" {
    for_each = var.bgp != null ? [var.bgp] : []
    content {
      asn                = bgp.value.asn
      advertise_mode     = bgp.value.advertise_mode
      advertised_groups  = bgp.value.advertised_groups
      identifier_range   = bgp.value.identifier_range
      keepalive_interval = bgp.value.keepalive_interval

      dynamic "advertised_ip_ranges" {
        for_each = bgp.value.advertised_ip_ranges
        content {
          range       = advertised_ip_ranges.value.range
          description = advertised_ip_ranges.value.description
        }
      }
    }
  }

  dynamic "md5_authentication_keys" {
    for_each = var.md5_authentication_keys
    content {
      name = md5_authentication_keys.value.name
      key  = md5_authentication_keys.value.key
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
