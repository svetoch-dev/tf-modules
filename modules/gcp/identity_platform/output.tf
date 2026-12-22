output "this" {
  description = "The Identity Platform configuration resource"
  value       = google_identity_platform_config.main
  sensitive   = true
}
