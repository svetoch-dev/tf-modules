variable "name" {
  description = "The name of the IP address reservation"
  type        = string
  nullable    = false
}

variable "project_id" {
  description = "The project ID for the IP address reservation"
  type        = string
  default     = null
}

variable "region" {
  description = "The region for the IP address reservation"
  type        = string
  default     = null
}

variable "description" {
  description = "The description of the IP address reservation"
  type        = string
  default     = null
}

variable "address" {
  description = "The specific IP address to reserve"
  type        = string
  default     = null
}

variable "address_type" {
  description = "The type of IP address, INTERNAL or EXTERNAL"
  type        = string
  default     = null
}

variable "ip_version" {
  description = "The IP version of the address, IPV4 or IPV6"
  type        = string
  default     = null
}

variable "ipv6_endpoint_type" {
  description = "The endpoint type for an external IPv6 address, VM or NETLB"
  type        = string
  default     = null
}

variable "network" {
  description = "The VPC network for a reservation purpose that uses a network"
  type        = string
  default     = null
}

variable "network_tier" {
  description = "The network service tier for the address"
  type        = string
  default     = null
}

variable "prefix_length" {
  description = "The prefix length when reserving an IP range"
  type        = number
  default     = null
}

variable "purpose" {
  description = "The purpose of the address reservation"
  type        = string
  default     = null
}

variable "subnetwork" {
  description = "The subnetwork from which to reserve the address"
  type        = string
  default     = null
}

variable "labels" {
  description = "Labels for the address reservation"
  type        = map(string)
  default     = null
}

variable "timeouts" {
  description = "Timeouts for IP address operations"
  type = object(
    {
      create = optional(string)
      update = optional(string)
      delete = optional(string)
    }
  )
  default = null
}
