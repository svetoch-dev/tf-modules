resource "google_project_service" "this" {
  project                    = var.project_id
  service                    = var.service
  disable_on_destroy         = var.disable_on_destroy
  disable_dependent_services = var.disable_dependent_services

  dynamic "timeouts" {
    for_each = var.timeouts != null ? [var.timeouts] : []
    content {
      create = timeouts.value.create
      read   = timeouts.value.read
      update = timeouts.value.update
      delete = timeouts.value.delete
    }
  }
}
