output "this" {
  description = "The instance template resource, including any sensitive disk settings"
  value       = google_compute_instance_template.this
  sensitive   = true
}
