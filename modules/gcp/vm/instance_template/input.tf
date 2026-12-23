variable "name" {
  description = "Fixed template name. Conflicts with name_prefix"
  type        = string
  default     = null
}

variable "name_prefix" {
  description = "Prefix for a generated template name. Omit name when using a prefix"
  type        = string
  default     = null
}

variable "project_id" {
  description = "Project ID. Defaults to the provider project"
  type        = string
  default     = null
}

variable "region" {
  description = "Region for resolving regional resources such as subnetworks"
  type        = string
  default     = null
}

variable "description" {
  description = "Description of the template"
  type        = string
  default     = null
}

variable "instance_description" {
  description = "Description assigned to instances created from the template"
  type        = string
  default     = null
}

variable "machine_type" {
  description = "Machine type for instances created from the template"
  type        = string
  nullable    = false
}

variable "min_cpu_platform" {
  description = "Minimum CPU platform for the instances"
  type        = string
  default     = null
}

variable "can_ip_forward" {
  description = "Whether instances can forward IP packets"
  type        = bool
  default     = null
}

variable "key_revocation_action_type" {
  description = "Action when a customer-managed encryption key is revoked"
  type        = string
  default     = null
}

variable "labels" {
  description = "Labels to assign to instances"
  type        = map(string)
  default     = null
}

variable "metadata" {
  description = "Metadata made available to instances"
  type        = map(string)
  default     = null
}

variable "metadata_startup_script" {
  description = "Startup script. Conflicts with the startup-script metadata key"
  type        = string
  default     = null
}

variable "resource_manager_tags" {
  description = "Resource Manager tag keys mapped to tag values"
  type        = map(string)
  default     = null
}

variable "resource_policies" {
  description = "Resource policy self-links to attach to instances"
  type        = list(string)
  default     = null
}

variable "tags" {
  description = "Network tags to assign to instances"
  type        = set(string)
  default     = null
}

variable "disks" {
  description = "Boot disk and additional disks in attachment order"
  type = list(
    object(
      {
        architecture = optional(string),
        auto_delete  = optional(bool),
        boot         = optional(bool),
        device_name  = optional(string),
        disk_name    = optional(string),
        disk_size_gb = optional(number),
        disk_type    = optional(string),
        guest_os_features = optional(
          list(string)
        ),
        interface = optional(string),
        labels = optional(
          map(string)
        ),
        mode                   = optional(string),
        provisioned_iops       = optional(number),
        provisioned_throughput = optional(number),
        resource_manager_tags = optional(
          map(string)
        ),
        resource_policies = optional(
          list(string)
        ),
        source          = optional(string),
        source_image    = optional(string),
        source_snapshot = optional(string),
        type            = optional(string),
        disk_encryption_key = optional(
          object(
            {
              kms_key_self_link       = optional(string),
              kms_key_service_account = optional(string),
            }
          )
        ),
        source_image_encryption_key = optional(
          object(
            {
              kms_key_self_link       = optional(string),
              kms_key_service_account = optional(string),
              raw_key                 = optional(string),
              rsa_encrypted_key       = optional(string),
            }
          )
        ),
        source_snapshot_encryption_key = optional(
          object(
            {
              kms_key_self_link       = optional(string),
              kms_key_service_account = optional(string),
              raw_key                 = optional(string),
              rsa_encrypted_key       = optional(string),
            }
          )
        ),
      }
    )
  )
  nullable = false

  validation {
    condition     = length(var.disks) > 0
    error_message = "Specify at least one disk for the instance template."
  }
}

variable "network_interfaces" {
  description = "Network interfaces in attachment order"
  type = list(
    object(
      {
        internal_ipv6_prefix_length = optional(number),
        ipv6_address                = optional(string),
        network                     = optional(string),
        network_ip                  = optional(string),
        nic_type                    = optional(string),
        queue_count                 = optional(number),
        stack_type                  = optional(string),
        subnetwork                  = optional(string),
        subnetwork_project          = optional(string),
        access_config = optional(
          list(
            object(
              {
                nat_ip       = optional(string),
                network_tier = optional(string),
              }
            )
          ),
          []
        ),
        alias_ip_range = optional(
          list(
            object(
              {
                ip_cidr_range         = string,
                subnetwork_range_name = optional(string),
              }
            )
          ),
          []
        ),
        ipv6_access_config = optional(
          list(
            object(
              {
                network_tier = string,
              }
            )
          ),
          []
        ),
      }
    )
  )
  default  = []
  nullable = false
}

variable "service_account" {
  description = "Service account and OAuth scopes for the instances"
  type = object(
    {
      email  = optional(string),
      scopes = set(string),
    }
  )
  default = null
}

variable "scheduling" {
  description = "Provisioning, maintenance, placement and termination settings"
  type = object(
    {
      automatic_restart           = optional(bool),
      availability_domain         = optional(number),
      instance_termination_action = optional(string),
      min_node_cpus               = optional(number),
      on_host_maintenance         = optional(string),
      preemptible                 = optional(bool),
      provisioning_model          = optional(string),
      termination_time            = optional(string),
      local_ssd_recovery_timeout = optional(
        list(
          object(
            {
              nanos   = optional(number),
              seconds = number,
            }
          )
        ),
        []
      ),
      max_run_duration = optional(
        object(
          {
            nanos   = optional(number),
            seconds = number,
          }
        )
      ),
      node_affinities = optional(
        set(
          object(
            {
              key      = string,
              operator = string,
              values   = set(string),
            }
          )
        ),
        []
      ),
      on_instance_stop_action = optional(
        object(
          {
            discard_local_ssd = optional(bool),
          }
        )
      ),
    }
  )
  default = null
}

variable "advanced_machine_features" {
  description = "CPU, virtualization and UEFI networking settings"
  type = object(
    {
      enable_nested_virtualization = optional(bool),
      enable_uefi_networking       = optional(bool),
      performance_monitoring_unit  = optional(string),
      threads_per_core             = optional(number),
      turbo_mode                   = optional(string),
      visible_core_count           = optional(number),
    }
  )
  default = null
}

variable "confidential_instance_config" {
  description = "Confidential VM settings"
  type = object(
    {
      confidential_instance_type  = optional(string),
      enable_confidential_compute = optional(bool),
    }
  )
  default = null
}

variable "guest_accelerators" {
  description = "Accelerator types and quantities to attach to instances"
  type = list(
    object(
      {
        count = number,
        type  = string,
      }
    )
  )
  default  = []
  nullable = false
}

variable "network_performance_config" {
  description = "Network egress bandwidth settings"
  type = object(
    {
      total_egress_bandwidth_tier = string,
    }
  )
  default = null
}

variable "reservation_affinity" {
  description = "Reservations that instances can consume"
  type = object(
    {
      type = string,
      specific_reservation = optional(
        object(
          {
            key    = string,
            values = list(string),
          }
        )
      ),
    }
  )
  default = null
}

variable "shielded_instance_config" {
  description = "Shielded VM settings"
  type = object(
    {
      enable_integrity_monitoring = optional(bool),
      enable_secure_boot          = optional(bool),
      enable_vtpm                 = optional(bool),
    }
  )
  default = null
}

variable "timeouts" {
  description = "Timeouts for creating and deleting the template"
  type = object(
    {
      create = optional(string),
      delete = optional(string),
    }
  )
  default = null
}
