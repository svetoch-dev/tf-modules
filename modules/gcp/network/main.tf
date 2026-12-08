module "vpc" {
  source                  = "./vpc"
  project_id              = var.vpc.project_id
  network_name            = var.vpc.name
  description             = var.vpc.description
  routing_mode            = var.vpc.routing_mode
  peering                 = var.vpc.peering
  auto_create_subnetworks = var.vpc.auto_create_subnetworks
}

moved {
  from = module.subnet
  to   = module.subnets
}

module "subnets" {
  source = "./subnet"
  for_each = {
    for subnet_name, subnet in var.subnets :
    "${subnet.region}/${subnet_name}" => merge(subnet, { name = subnet_name })
  }
  name                             = each.value.name
  network                          = module.vpc.network_name
  project_id                       = module.vpc.project_id
  region                           = each.value.region
  description                      = each.value.description
  ip_cidr_range                    = each.value.ip_cidr_range
  reserved_internal_range          = each.value.reserved_internal_range
  purpose                          = each.value.purpose
  role                             = each.value.role
  stack_type                       = each.value.stack_type
  ipv6_access_type                 = each.value.ipv6_access_type
  external_ipv6_prefix             = each.value.external_ipv6_prefix
  ip_collection                    = each.value.ip_collection
  private_ip_google_access         = each.value.private_ip_google_access
  private_ipv6_google_access       = each.value.private_ipv6_google_access
  enable_flow_logs                 = each.value.enable_flow_logs
  log_config                       = each.value.log_config
  secondary_ip_range               = each.value.secondary_ip_range
  send_secondary_ip_range_if_empty = each.value.send_secondary_ip_range_if_empty
  timeouts                         = each.value.timeouts
}

resource "google_vpc_access_connector" "cloudrun_connector" {
  for_each = {
    for subnet_name, subnet_obj in var.subnets :
    subnet_name => subnet_obj
    if subnet_obj.cloudrun_connector != null
  }
  name = each.key
  subnet {
    name = module.subnets["${each.value.region}/${each.key}"].this.name
  }
  machine_type  = each.value.cloudrun_connector.machine_type
  min_instances = each.value.cloudrun_connector.min_instances
  max_instances = each.value.cloudrun_connector.max_instances
  region        = each.value.region
  project       = var.vpc.project_id
}

module "cloud_routers" {
  source   = "./router"
  for_each = toset(keys(var.routers))

  name                          = each.key
  project_id                    = module.vpc.project_id
  region                        = var.routers[each.key].region
  network                       = module.vpc.network_self_link
  description                   = var.routers[each.key].description
  encrypted_interconnect_router = var.routers[each.key].encrypted_interconnect_router
  bgp                           = var.routers[each.key].bgp
  md5_authentication_keys       = var.routers[each.key].md5_authentication_keys
  timeouts                      = var.routers[each.key].timeouts
  depends_on                    = [module.subnets]
}

module "ip_address" {
  source = "./ip_address"
  for_each = {
    for ip_address in var.ip_addresses :
    ip_address.name => ip_address
  }

  name               = each.key
  project_id         = each.value.project_id
  region             = each.value.region
  description        = each.value.description
  address            = each.value.address
  address_type       = each.value.address_type
  ip_version         = each.value.ip_version
  ipv6_endpoint_type = each.value.ipv6_endpoint_type
  network            = each.value.network
  network_tier       = each.value.network_tier
  prefix_length      = each.value.prefix_length
  purpose            = each.value.purpose
  subnetwork         = each.value.subnetwork
  labels             = each.value.labels
  timeouts           = each.value.timeouts
  depends_on         = [module.vpc, module.subnets]
}

module "cloud_nats" {
  source   = "./nat_gw"
  for_each = var.nat_gws

  name                                 = each.key
  router_name                          = each.value.router_name
  project_id                           = module.vpc.project_id
  region                               = each.value.region
  type                                 = each.value.type
  nat_ip_allocate_option               = each.value.nat_ip_allocate_option
  auto_network_tier                    = each.value.auto_network_tier
  endpoint_types                       = each.value.endpoint_types
  min_ports_per_vm                     = each.value.min_ports_per_vm
  max_ports_per_vm                     = each.value.max_ports_per_vm
  enable_dynamic_port_allocation       = each.value.enable_dynamic_port_allocation
  enable_endpoint_independent_mapping  = each.value.enable_endpoint_independent_mapping
  icmp_idle_timeout_sec                = each.value.icmp_idle_timeout_sec
  tcp_established_idle_timeout_sec     = each.value.tcp_established_idle_timeout_sec
  tcp_transitory_idle_timeout_sec      = each.value.tcp_transitory_idle_timeout_sec
  tcp_time_wait_timeout_sec            = each.value.tcp_time_wait_timeout_sec
  udp_idle_timeout_sec                 = each.value.udp_idle_timeout_sec
  source_subnetwork_ip_ranges_to_nat   = each.value.source_subnetwork_ip_ranges_to_nat
  source_subnetwork_ip_ranges_to_nat64 = each.value.source_subnetwork_ip_ranges_to_nat64

  subnetworks = [
    for subnetwork in each.value.subnetworks :
    {
      name                     = module.subnets["${each.value.region}/${subnetwork.name}"].this.id
      source_ip_ranges_to_nat  = subnetwork.source_ip_ranges_to_nat
      secondary_ip_range_names = subnetwork.secondary_ip_range_names
    }
  ]
  nat64_subnetworks = [
    for subnet_name in each.value.nat64_subnetworks :
    module.subnets["${each.value.region}/${subnet_name}"].this.self_link
  ]
  nat_ips = concat(
    each.value.nat_ips,
    [for ip_address in each.value.ip_address_names : module.ip_address[ip_address].this.self_link],
  )
  drain_nat_ips   = each.value.drain_nat_ips
  initial_nat_ips = each.value.initial_nat_ips

  log_config = each.value.log_config != null ? each.value.log_config : (
    each.value.log_config_enable ? { enable = true, filter = each.value.log_config_filter } : null
  )
  rules      = each.value.rules
  timeouts   = each.value.timeouts
  depends_on = [module.cloud_routers]
}

module "google_services_peering" {
  source = "./google-services-peering"
  vpc = {
    project_id = module.vpc.project_id
    self_link  = module.vpc.network_self_link
    name       = module.vpc.network_name
  }
  peering_net = {
    prefix_length = 16
  }
  depends_on = [
    module.subnets
  ]
}

module "firewall_rules" {
  source  = "./firewall-rules"
  network = module.vpc.network_name
  rules   = var.firewall_rules
}
