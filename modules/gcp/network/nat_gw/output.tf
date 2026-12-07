output "this" {
  description = "The Cloud NAT gateway resource"
  value       = google_compute_router_nat.main
}

output "name" {
  description = "The name of the Cloud NAT gateway"
  value       = var.name
}

output "nat_ip_allocate_option" {
  description = "The public NAT IP allocation mode"
  value       = local.nat_ip_allocate_option
}

output "region" {
  description = "The region of the Cloud NAT gateway"
  value       = google_compute_router_nat.main.region
}

output "router_name" {
  description = "The Cloud Router configured with the gateway"
  value       = var.router_name
}
