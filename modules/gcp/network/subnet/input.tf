variable "name" {
  description = "The name of the subnet"
  type        = string
  nullable    = false
}

variable "network" {
  description = "The VPC network name, ID, or self-link"
  type        = string
  nullable    = false
}

variable "project_id" {
  description = "The project ID for the subnet"
  type        = string
  default     = null
}

variable "region" {
  description = "The region for the subnet"
  type        = string
  default     = null
}

variable "description" {
  description = "The description of the subnet"
  type        = string
  default     = null
}

variable "ip_cidr_range" {
  description = "The primary IPv4 CIDR range of the subnet"
  type        = string
  default     = null
}

variable "reserved_internal_range" {
  description = "The Network Connectivity internal range reserved for the primary IPv4 range"
  type        = string
  default     = null
}

variable "purpose" {
  description = "The purpose of the subnet"
  type        = string
  default     = null
}

variable "role" {
  description = "The role of the subnet for a purpose that supports roles"
  type        = string
  default     = null
}

variable "stack_type" {
  description = "The IP stack type of the subnet"
  type        = string
  default     = null
}

variable "ipv6_access_type" {
  description = "Whether IPv6 addresses are internal or external"
  type        = string
  default     = null
}

variable "external_ipv6_prefix" {
  description = "The external IPv6 prefix for the subnet"
  type        = string
  default     = null
}

variable "ip_collection" {
  description = "The public delegated prefix used to allocate external IPv6 addresses"
  type        = string
  default     = null
}

variable "private_ip_google_access" {
  description = "Whether IPv4 clients can reach Google APIs using internal IP addresses"
  type        = bool
  default     = null
}

variable "private_ipv6_google_access" {
  description = "The Private Google Access mode for IPv6"
  type        = string
  default     = null
}

variable "enable_flow_logs" {
  description = "The deprecated provider toggle for VPC Flow Logs"
  type        = bool
  default     = null
}

variable "log_config" {
  description = "The VPC Flow Logs configuration"
  type = object(
    {
      aggregation_interval = optional(string)
      flow_sampling        = optional(number)
      metadata             = optional(string)
      metadata_fields      = optional(set(string))
      filter_expr          = optional(string)
    }
  )
  default = null
}

variable "secondary_ip_range" {
  description = "The secondary IPv4 ranges for the subnet"
  type = list(
    object(
      {
        range_name              = string
        ip_cidr_range           = optional(string)
        reserved_internal_range = optional(string)
      }
    )
  )
  default  = []
  nullable = false
}

variable "send_secondary_ip_range_if_empty" {
  description = "Whether an empty secondary range list removes existing secondary ranges"
  type        = bool
  default     = false
  nullable    = false
}

variable "timeouts" {
  description = "Timeouts for subnet operations"
  type = object(
    {
      create = optional(string)
      update = optional(string)
      delete = optional(string)
    }
  )
  default = null
}
