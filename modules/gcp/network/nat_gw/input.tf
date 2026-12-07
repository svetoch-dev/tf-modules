variable "name" {
  description = "The name of the Cloud NAT gateway"
  type        = string
  nullable    = false
}

variable "router_name" {
  description = "The name or self-link of the existing Cloud Router"
  type        = string
  nullable    = false
}

variable "project_id" {
  description = "The project ID for the Cloud NAT gateway"
  type        = string
  default     = null
}

variable "region" {
  description = "The region for the Cloud NAT gateway"
  type        = string
  default     = null
}

variable "type" {
  description = "The NAT type, PUBLIC or PRIVATE"
  type        = string
  default     = null
}

variable "nat_ip_allocate_option" {
  description = "The public NAT IP allocation mode, AUTO_ONLY or MANUAL_ONLY"
  type        = string
  default     = null
}

variable "auto_network_tier" {
  description = "The network tier for automatically allocated NAT IPs"
  type        = string
  default     = null
}

variable "endpoint_types" {
  description = "The endpoint types supported by the gateway"
  type        = list(string)
  default     = null
}

variable "nat_ips" {
  description = "The self-links of static external IP addresses assigned to the gateway"
  type        = list(string)
  default     = []
  nullable    = false
}

variable "drain_nat_ips" {
  description = "The self-links of previously assigned NAT IP addresses to drain"
  type        = list(string)
  default     = []
  nullable    = false
}

variable "initial_nat_ips" {
  description = "The initial external IP address self-links when a RouterNatAddress resource manages the addresses"
  type        = list(string)
  default     = null
}

variable "source_subnetwork_ip_ranges_to_nat" {
  description = "The subnet range selection mode for NAT"
  type        = string
  default     = "ALL_SUBNETWORKS_ALL_IP_RANGES"
  nullable    = false
}

variable "source_subnetwork_ip_ranges_to_nat64" {
  description = "The IPv6 subnet selection mode for NAT64"
  type        = string
  default     = null
}

variable "min_ports_per_vm" {
  description = "The minimum number of NAT ports allocated per VM"
  type        = number
  default     = 64
}

variable "max_ports_per_vm" {
  description = "The maximum number of NAT ports per VM when dynamic allocation is enabled"
  type        = number
  default     = null
}

variable "enable_dynamic_port_allocation" {
  description = "Whether to enable dynamic port allocation"
  type        = bool
  default     = false
  nullable    = false
}

variable "enable_endpoint_independent_mapping" {
  description = "Whether to enable endpoint independent mapping"
  type        = bool
  default     = false
}

variable "icmp_idle_timeout_sec" {
  description = "ICMP connection idle timeout in seconds"
  type        = number
  default     = null
}

variable "tcp_established_idle_timeout_sec" {
  description = "Established TCP connection idle timeout in seconds"
  type        = number
  default     = null
}

variable "tcp_transitory_idle_timeout_sec" {
  description = "Transitory TCP connection idle timeout in seconds"
  type        = number
  default     = null
}

variable "tcp_time_wait_timeout_sec" {
  description = "TCP TIME_WAIT timeout in seconds"
  type        = number
  default     = null
}

variable "udp_idle_timeout_sec" {
  description = "UDP connection idle timeout in seconds"
  type        = number
  default     = null
}

variable "subnetworks" {
  description = "The subnetworks and source ranges to NAT. Set secondary_ip_range_names only when source_ip_ranges_to_nat includes LIST_OF_SECONDARY_IP_RANGES."
  type = list(
    object(
      {
        name                     = string
        source_ip_ranges_to_nat  = set(string)
        secondary_ip_range_names = optional(set(string))
      }
    )
  )
  default  = []
  nullable = false
}

variable "nat64_subnetworks" {
  description = "The self-links of the subnetworks that use NAT64"
  type        = list(string)
  default     = []
  nullable    = false
}

variable "log_config" {
  description = "The Cloud NAT logging configuration"
  type = object(
    {
      enable = bool
      filter = string
    }
  )
  default = null
}

variable "rules" {
  description = "The rules for translating matching egress traffic"
  type = list(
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
  )
  default  = []
  nullable = false
}

variable "timeouts" {
  description = "Timeouts for Cloud NAT operations"
  type = object(
    {
      create = optional(string)
      update = optional(string)
      delete = optional(string)
    }
  )
  default = null
}
