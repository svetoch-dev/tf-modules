resource "google_compute_address" "this" {
  name               = var.name
  project            = var.project_id
  region             = var.region
  description        = var.description
  address            = var.address
  address_type       = var.address_type
  ip_version         = var.ip_version
  ipv6_endpoint_type = var.ipv6_endpoint_type
  network            = var.network
  network_tier       = var.network_tier
  prefix_length      = var.prefix_length
  purpose            = var.purpose
  subnetwork         = var.subnetwork
  labels             = var.labels

  dynamic "timeouts" {
    for_each = var.timeouts != null ? [var.timeouts] : []
    content {
      create = timeouts.value.create
      update = timeouts.value.update
      delete = timeouts.value.delete
    }
  }
}
