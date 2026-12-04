variable "name" {
  description = "The name of the Redis instance"
  type        = string
}

variable "memory_size_gb" {
  description = "Redis memory size in GiB"
  type        = number
}

variable "project_id" {
  description = "The project ID for the instance"
  type        = string
  default     = null
}

variable "region" {
  description = "The region for the instance"
  type        = string
  default     = null
}

variable "location_id" {
  description = "The primary zone for the instance"
  type        = string
  default     = null
}

variable "alternative_location_id" {
  description = "The secondary zone for a STANDARD_HA instance"
  type        = string
  default     = null
}

variable "display_name" {
  description = "The display name of the instance"
  type        = string
  default     = null
}

variable "tier" {
  description = "The service tier of the instance"
  type        = string
  nullable    = false
}

variable "redis_version" {
  description = "The Redis software version"
  type        = string
  nullable    = false
}

variable "redis_configs" {
  description = "Redis configuration parameters"
  type        = map(string)
  default     = null
}

variable "auth_enabled" {
  description = "Whether to enable Redis AUTH"
  type        = bool
  default     = false
}

variable "auth_network" {
  description = "The authorized VPC network when authorized_network is unset"
  type        = string
  nullable    = false
}

variable "authorized_network" {
  description = "The full resource name of the authorized VPC network"
  type        = string
  default     = null
}

variable "connect_mode" {
  description = "The network connection mode for the instance"
  type        = string
  default     = null
}

variable "reserved_ip_range" {
  description = "The reserved CIDR block or allocated range name for the instance"
  type        = string
  default     = null
}

variable "secondary_ip_range" {
  description = "The additional CIDR block or allocated range name for read replicas"
  type        = string
  default     = null
}

variable "transit_encryption_mode" {
  description = "The TLS mode of the instance"
  type        = string
  default     = null
}

variable "customer_managed_key" {
  description = "The Cloud KMS key resource name for encryption at rest"
  type        = string
  default     = null
}

variable "read_replicas_mode" {
  description = "Whether to enable read replicas"
  type        = string
  default     = null
}

variable "replica_count" {
  description = "The number of replica nodes"
  type        = number
  default     = null
}

variable "labels" {
  description = "Labels to merge with the module's default labels"
  type        = map(string)
  default     = {}
}

variable "maintenance_version" {
  description = "The maintenance version to apply through a self-service update"
  type        = string
  default     = null
}

variable "maintenance_policy" {
  description = "The weekly maintenance policy for the instance"
  type = object(
    {
      description = optional(string)
      weekly_maintenance_window = optional(
        list(
          object(
            {
              day = string
              start_time = object(
                {
                  hours   = optional(number)
                  minutes = optional(number)
                  seconds = optional(number)
                  nanos   = optional(number)
                }
              )
            }
          )
        ),
        []
      )
    }
  )
  default = null
}

variable "persistence_config" {
  description = "The RDB snapshot configuration for the instance"
  type = object(
    {
      persistence_mode        = optional(string)
      rdb_snapshot_period     = optional(string)
      rdb_snapshot_start_time = optional(string)
    }
  )
  default = null
}

variable "timeouts" {
  description = "Timeouts for instance operations"
  type = object(
    {
      create = optional(string)
      update = optional(string)
      delete = optional(string)
    }
  )
  default = null
}
