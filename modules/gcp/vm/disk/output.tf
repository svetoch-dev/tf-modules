output "this" {
  description = "The Compute Engine disk resource, including any sensitive key settings"
  value       = google_compute_disk.main
  sensitive   = true
}

output "name" {
  description = "Name of the disk for use in an instance template"
  value       = google_compute_disk.main.name
}

output "self_link" {
  description = "Self-link of the disk"
  value       = google_compute_disk.main.self_link
}
