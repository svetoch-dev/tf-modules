resource "random_string" "name_suffix" {
  length  = 6
  upper   = false
  special = false
}

locals {
  name = var.name != "" ? var.name : "cloud-nat-${random_string.name_suffix.result}"
  default_nat_ip_allocate_option = var.type == "PRIVATE" ? null : (
    length(var.nat_ips) > 0 || var.initial_nat_ips != null ? "MANUAL_ONLY" : "AUTO_ONLY"
  )
  nat_ip_allocate_option = var.nat_ip_allocate_option != null ? var.nat_ip_allocate_option : local.default_nat_ip_allocate_option
}

resource "google_compute_router_nat" "main" {
  name                                 = local.name
  project                              = var.project_id
  region                               = var.region
  router                               = var.router_name
  type                                 = var.type
  nat_ip_allocate_option               = local.nat_ip_allocate_option
  auto_network_tier                    = var.auto_network_tier
  endpoint_types                       = var.endpoint_types
  nat_ips                              = var.initial_nat_ips != null && length(var.nat_ips) == 0 ? null : var.nat_ips
  drain_nat_ips                        = var.initial_nat_ips != null && length(var.drain_nat_ips) == 0 ? null : var.drain_nat_ips
  initial_nat_ips                      = var.initial_nat_ips
  source_subnetwork_ip_ranges_to_nat   = var.source_subnetwork_ip_ranges_to_nat
  source_subnetwork_ip_ranges_to_nat64 = var.source_subnetwork_ip_ranges_to_nat64
  min_ports_per_vm                     = var.min_ports_per_vm
  max_ports_per_vm                     = var.enable_dynamic_port_allocation ? var.max_ports_per_vm : null
  enable_dynamic_port_allocation       = var.enable_dynamic_port_allocation
  enable_endpoint_independent_mapping  = var.enable_endpoint_independent_mapping
  icmp_idle_timeout_sec                = var.icmp_idle_timeout_sec
  tcp_established_idle_timeout_sec     = var.tcp_established_idle_timeout_sec
  tcp_transitory_idle_timeout_sec      = var.tcp_transitory_idle_timeout_sec
  tcp_time_wait_timeout_sec            = var.tcp_time_wait_timeout_sec
  udp_idle_timeout_sec                 = var.udp_idle_timeout_sec

  dynamic "subnetwork" {
    for_each = var.subnetworks
    content {
      name                     = subnetwork.value.name
      source_ip_ranges_to_nat  = subnetwork.value.source_ip_ranges_to_nat
      secondary_ip_range_names = contains(subnetwork.value.source_ip_ranges_to_nat, "LIST_OF_SECONDARY_IP_RANGES") ? subnetwork.value.secondary_ip_range_names : []
    }
  }

  dynamic "nat64_subnetwork" {
    for_each = var.nat64_subnetworks
    content {
      name = nat64_subnetwork.value
    }
  }

  dynamic "log_config" {
    for_each = var.log_config != null ? [var.log_config] : []
    content {
      enable = log_config.value.enable
      filter = log_config.value.filter
    }
  }

  dynamic "rules" {
    for_each = var.rules
    content {
      rule_number = rules.value.rule_number
      description = rules.value.description
      match       = rules.value.match

      dynamic "action" {
        for_each = rules.value.action != null ? [rules.value.action] : []
        content {
          source_nat_active_ips    = action.value.source_nat_active_ips
          source_nat_drain_ips     = action.value.source_nat_drain_ips
          source_nat_active_ranges = action.value.source_nat_active_ranges
          source_nat_drain_ranges  = action.value.source_nat_drain_ranges
        }
      }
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
