variable "name" {
  description = "The name of the Cloud Router"
  type        = string
  nullable    = false
}

variable "network" {
  description = "The VPC network name, ID, or self-link"
  type        = string
  nullable    = false
}

variable "project_id" {
  description = "The project ID for the Cloud Router"
  type        = string
  default     = null
}

variable "region" {
  description = "The region for the Cloud Router"
  type        = string
  default     = null
}

variable "description" {
  description = "The description of the Cloud Router"
  type        = string
  default     = null
}

variable "encrypted_interconnect_router" {
  description = "Whether the router is dedicated to encrypted Interconnect attachments"
  type        = bool
  default     = false
}

variable "bgp" {
  description = "The BGP settings for the Cloud Router"
  type = object(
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
  default = null
}

variable "md5_authentication_keys" {
  description = "The named MD5 authentication keys for BGP peers"
  type = list(
    object(
      {
        name = string
        key  = string
      }
    )
  )
  default   = []
  nullable  = false
  sensitive = true
}

variable "timeouts" {
  description = "Timeouts for Cloud Router operations"
  type = object(
    {
      create = optional(string)
      update = optional(string)
      delete = optional(string)
    }
  )
  default = null
}
