variable "vpc" {
  description = "Vpc description"
  type = object(
    {
      name                    = string
      project_id              = string
      description             = optional(string, "")
      routing_mode            = optional(string, "GLOBAL")
      auto_create_subnetworks = optional(bool, false)
      peering = optional(
        map(
          object(
            {
              name                   = string
              peer_network           = string
              create_reverse_peering = optional(bool, false)
            }
          )
        ),
        {}
      ),
    }
  )
}

variable "subnets" {
  description = "Subnets to create in the VPC, keyed by subnet name"
  type = map(
    object(
      {
        region                           = string
        ip_cidr_range                    = optional(string)
        reserved_internal_range          = optional(string)
        description                      = optional(string)
        purpose                          = optional(string)
        role                             = optional(string)
        stack_type                       = optional(string)
        ipv6_access_type                 = optional(string)
        external_ipv6_prefix             = optional(string)
        ip_collection                    = optional(string)
        private_ip_google_access         = optional(bool, false)
        private_ipv6_google_access       = optional(string)
        enable_flow_logs                 = optional(bool)
        send_secondary_ip_range_if_empty = optional(bool, false)
        log_config = optional(
          object(
            {
              aggregation_interval = optional(string)
              flow_sampling        = optional(number)
              metadata             = optional(string)
              metadata_fields      = optional(set(string))
              filter_expr          = optional(string)
            }
          )
        )
        secondary_ip_range = optional(
          list(
            object(
              {
                range_name              = string
                ip_cidr_range           = optional(string)
                reserved_internal_range = optional(string)
              }
            )
          ),
          []
        )
        timeouts = optional(
          object(
            {
              create = optional(string)
              update = optional(string)
              delete = optional(string)
            }
          )
        )
        cloudrun_connector = optional(
          object(
            {
              machine_type  = string
              min_instances = optional(number, 2)
              max_instances = optional(number, 3)
            }
          )
          ,
        )
      }
    )
  )
}

variable "nat_gws" {
  description = "Cloud NAT gateways to create, keyed by gateway name"
  type = map(
    object(
      {
        router_name                          = string
        region                               = string
        type                                 = optional(string)
        nat_ip_allocate_option               = optional(string)
        auto_network_tier                    = optional(string)
        endpoint_types                       = optional(list(string))
        ip_address_names                     = optional(list(string), [])
        nat_ips                              = optional(list(string), [])
        drain_nat_ips                        = optional(list(string), [])
        initial_nat_ips                      = optional(list(string))
        log_config_enable                    = optional(bool, true)
        log_config_filter                    = optional(string, "ERRORS_ONLY")
        source_subnetwork_ip_ranges_to_nat   = optional(string, "ALL_SUBNETWORKS_ALL_IP_RANGES")
        source_subnetwork_ip_ranges_to_nat64 = optional(string)
        nat64_subnetworks                    = optional(list(string), [])
        min_ports_per_vm                     = optional(number, 64)
        max_ports_per_vm                     = optional(number)
        enable_dynamic_port_allocation       = optional(bool, false)
        enable_endpoint_independent_mapping  = optional(bool, false)
        icmp_idle_timeout_sec                = optional(number)
        tcp_established_idle_timeout_sec     = optional(number)
        tcp_transitory_idle_timeout_sec      = optional(number)
        tcp_time_wait_timeout_sec            = optional(number)
        udp_idle_timeout_sec                 = optional(number)
        log_config = optional(
          object(
            {
              enable = bool
              filter = string
            }
          )
        )
        subnetworks = optional(
          list(
            object(
              {
                name                     = string
                source_ip_ranges_to_nat  = set(string)
                secondary_ip_range_names = optional(set(string))
              }
            )
          ),
          []
        )
        rules = optional(
          list(
            object(
              {
                rule_number = number
                description = optional(string)
                match       = string
                action = optional(
                  object(
                    {
                      source_nat_active_ips    = optional(set(string))
                      source_nat_drain_ips     = optional(set(string))
                      source_nat_active_ranges = optional(set(string))
                      source_nat_drain_ranges  = optional(set(string))
                    }
                  )
                )
              }
            )
          ),
          []
        )
        timeouts = optional(
          object(
            {
              create = optional(string)
              update = optional(string)
              delete = optional(string)
            }
          )
        )
      }
    )
  )
}



variable "routers" {
  description = "Cloud Routers to create in the VPC, keyed by router name"
  type = map(
    object(
      {
        region                        = string
        description                   = optional(string)
        encrypted_interconnect_router = optional(bool, false)
        bgp = optional(
          object(
            {
              asn                = number
              advertise_mode     = optional(string)
              advertised_groups  = optional(list(string))
              identifier_range   = optional(string)
              keepalive_interval = optional(number)
              advertised_ip_ranges = optional(
                list(
                  object(
                    {
                      range       = string
                      description = optional(string)
                    }
                  )
                ),
                []
              )
            }
          )
        )
        md5_authentication_keys = optional(
          list(
            object(
              {
                name = string
                key  = string
              }
            )
          ),
          []
        )
        timeouts = optional(
          object(
            {
              create = optional(string)
              update = optional(string)
              delete = optional(string)
            }
          )
        )
      }
    )
  )
}

variable "ip_addresses" {
  description = "Regional static IP addresses to reserve"
  type = list(
    object(
      {
        name               = string
        project_id         = optional(string)
        region             = optional(string)
        description        = optional(string)
        address            = optional(string)
        address_type       = optional(string)
        ip_version         = optional(string)
        ipv6_endpoint_type = optional(string)
        network            = optional(string)
        network_tier       = optional(string)
        prefix_length      = optional(number)
        purpose            = optional(string)
        subnetwork         = optional(string)
        labels             = optional(map(string))
        timeouts = optional(
          object(
            {
              create = optional(string)
              update = optional(string)
              delete = optional(string)
            }
          )
        )
      }
    )
  )
  default = []
}


variable "firewall_rules" {
  description = "List of firewall rules"
  type        = any
  default     = {}
}
