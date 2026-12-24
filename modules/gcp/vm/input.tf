variable "name" {
  description = "vm name"
  type        = string
}

variable "project" {
  description = "Project configuration"
  type = object(
    {
      id     = string,
      region = string,
    }
  )
}

variable "machine_type" {
  description = "vm machine type https://cloud.google.com/compute/docs/machine-resource"
  type        = string
}

variable "disk" {
  description = "Boot disk size and type"
  type = object(
    {
      size_gb = number,
      type    = string,
    }
  )
  default = {
    size_gb = 10,
    type    = "pd-balanced",
  }
}

variable "network_config" {
  description = "Primary VM network interface. Use subnet for the subnet name or self-link and public_ip for external IPv4."
  type = object(
    {
      internal_ipv6_prefix_length = optional(number),
      ipv6_address                = optional(string),
      network                     = optional(string),
      network_attachment          = optional(string),
      network_ip                  = optional(string),
      nic_type                    = optional(string),
      queue_count                 = optional(number),
      stack_type                  = optional(string),
      subnet                      = optional(string),
      subnetwork_project          = optional(string),
      public_ip = optional(
        object(
          {
            static = optional(
              object(
                {
                  name        = string,
                  description = optional(string, ""),
                  address     = optional(string),
                  labels = optional(
                    map(string)
                  ),
                  timeouts = optional(
                    object(
                      {
                        create = optional(string),
                        update = optional(string),
                        delete = optional(string),
                      }
                    )
                  ),
                }
              )
            ),
            ephemeral    = optional(bool, false),
            network_tier = optional(string, "STANDARD"),
          }
        )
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
              external_ipv6               = optional(string),
              external_ipv6_prefix_length = optional(string),
              name                        = optional(string),
              network_tier                = string,
              public_ptr_domain_name      = optional(string),
            }
          )
        ),
        []
      ),
    }
  )
  nullable = false
}

variable "zone" {
  description = "zone where the vm should run"
  type        = string
}

variable "image" {
  description = "Boot image. Defaults to the latest debian-cloud/debian-13 family image. An explicit name takes precedence over family."
  type = object(
    {
      name    = optional(string, ""),
      project = optional(string),
      family  = optional(string),
    }
  )
  default  = {}
  nullable = false
}

variable "metadata" {
  description = "vm metadata"
  type        = map(string)
  default     = {}
}

variable "service_account" {
  description = "Supply an existing email, a name to create an account, or only scopes to use the default account"
  type = object(
    {
      name = optional(string),
      scopes = optional(
        list(string),
        []
      ),
      email       = optional(string),
      description = optional(string, ""),
      roles = optional(
        list(string),
        []
      ),
      sa_iam_bindings = optional(
        map(
          list(string)
        ),
        {}
      ),
    }
  )
  default = null
}

variable "tags" {
  description = "vm tags"
  type        = list(string)
  default     = []
}

variable "labels" {
  description = "Labels to assign to the VM"
  type        = map(string)
  default     = {}
}

variable "iam_roles" {
  description = "Iam roles for the vm"
  type = list(
    object(
      {
        role    = string,
        members = list(string),
      }
    )
  )
  default = []
}

variable "additional_disks" {
  description = "Zonal disks to create and attach in list order, keyed by their name suffix"
  type = list(
    object(
      {
        name        = string,
        auto_delete = optional(bool, false),
        description = optional(string),
        type        = optional(string),
        size        = optional(number),
        labels = optional(
          map(string)
        ),
        access_mode               = optional(string),
        architecture              = optional(string),
        physical_block_size_bytes = optional(number),
        provisioned_iops          = optional(number),
        provisioned_throughput    = optional(number),
        storage_pool              = optional(string),
        licenses = optional(
          list(string)
        ),
        image                                 = optional(string),
        snapshot                              = optional(string),
        source_disk                           = optional(string),
        source_instant_snapshot               = optional(string),
        source_storage_object                 = optional(string),
        enable_confidential_compute           = optional(bool),
        create_snapshot_before_destroy        = optional(bool),
        create_snapshot_before_destroy_prefix = optional(string),
        async_primary_disk = optional(
          object(
            {
              disk = string,
            }
          )
        ),
        disk_encryption_key = optional(
          object(
            {
              kms_key_self_link       = optional(string),
              kms_key_service_account = optional(string),
              raw_key                 = optional(string),
              rsa_encrypted_key       = optional(string),
            }
          )
        ),
        source_image_encryption_key = optional(
          object(
            {
              kms_key_self_link       = optional(string),
              kms_key_service_account = optional(string),
              raw_key                 = optional(string),
            }
          )
        ),
        source_snapshot_encryption_key = optional(
          object(
            {
              kms_key_self_link       = optional(string),
              kms_key_service_account = optional(string),
              raw_key                 = optional(string),
            }
          )
        ),
        guest_os_features = optional(
          set(
            object(
              {
                type = string,
              }
            )
          )
        ),
        params = optional(
          object(
            {
              resource_manager_tags = optional(
                map(string)
              ),
            }
          )
        ),
        timeouts = optional(
          object(
            {
              create = optional(string),
              delete = optional(string),
              update = optional(string),
            }
          )
        ),
      }
    )
  )
  default  = []
  nullable = false
}

variable "spot" {
  description = "Use Spot scheduling unless scheduling.provisioning_model overrides it"
  type        = bool
  default     = false
  nullable    = false
}

variable "template_name" {
  description = "Fixed template name. Conflicts with name_prefix"
  type        = string
  default     = null
}

variable "name_prefix" {
  description = "Prefix for a generated template name. Defaults to default-instance-template- when template_name is omitted"
  type        = string
  default     = null
}

variable "project_id" {
  description = "Template project ID. Defaults to project.id"
  type        = string
  default     = null
}

variable "region" {
  description = "Template region. Defaults to project.region"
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

variable "additional_network_interfaces" {
  description = "Interfaces attached after the primary interface in list order. Use subnet for the subnet name or self-link and public_ip for external IPv4."
  type = list(
    object(
      {
        internal_ipv6_prefix_length = optional(number),
        ipv6_address                = optional(string),
        network                     = optional(string),
        network_attachment          = optional(string),
        network_ip                  = optional(string),
        nic_type                    = optional(string),
        queue_count                 = optional(number),
        stack_type                  = optional(string),
        subnet                      = optional(string),
        subnetwork_project          = optional(string),
        public_ip = optional(
          object(
            {
              static = optional(
                object(
                  {
                    name        = string,
                    description = optional(string, ""),
                    address     = optional(string),
                    labels = optional(
                      map(string)
                    ),
                    timeouts = optional(
                      object(
                        {
                          create = optional(string),
                          update = optional(string),
                          delete = optional(string),
                        }
                      )
                    ),
                  }
                )
              ),
              ephemeral    = optional(bool, false),
              network_tier = optional(string, "STANDARD"),
            }
          )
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
                external_ipv6               = optional(string),
                external_ipv6_prefix_length = optional(string),
                name                        = optional(string),
                network_tier                = string,
                public_ptr_domain_name      = optional(string),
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
  default  = {}
  nullable = false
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
  default = {
    enable_nested_virtualization = false,
  }
  nullable = false
}

variable "confidential_instance_config" {
  description = "Confidential VM settings"
  type = object(
    {
      confidential_instance_type  = optional(string),
      enable_confidential_compute = optional(bool),
    }
  )
  default = {
    enable_confidential_compute = false,
  }
  nullable = false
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
  default = {
    total_egress_bandwidth_tier = "DEFAULT",
  }
  nullable = false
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
