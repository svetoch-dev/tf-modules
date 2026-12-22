variable "name" {
  description = "vm name"
  type        = string
}

variable "project" {
  description = "Project configuration"
  type = object({
    id     = string
    region = string
  })
}

variable "machine_type" {
  description = "vm machine type https://cloud.google.com/compute/docs/machine-resource"
  type        = string
}

variable "disk" {
  description = "vm disk definition"
  type = object(
    {
      size_gb = number,
      type    = string
    }
  )
  default = {
    size_gb = 10,
    type    = "pd-balanced",
  }
}

variable "network_config" {
  description = "Network config of the vm"
  type = object(
    {
      subnet = string
      public_ip = optional(
        object(
          {
            static = optional(
              object(
                {
                  name        = string
                  description = optional(string, "")
                }
              ),
            )
            ephemeral = optional(bool, false)
            #One of PREMIUM, STANDARD or FIXED_STANDARD.
            network_tier = optional(string, "STANDARD")
          }
        )
      )
    }
  )
}

variable "zone" {
  description = "zone where the vm should run"
  type        = string
}

variable "image" {
  description = "Boot image. Defaults to the latest debian-cloud/debian-13 family image. An explicit name takes precedence over family."
  type = object(
    {
      name    = optional(string, "")
      project = optional(string)
      family  = optional(string)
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
  description = "Service account definition"
  type = object(
    {
      name = optional(string),
      scopes = optional(
        list(string),
        []
      ),
      email       = optional(string),
      description = optional(string, "")
      roles = optional(
        list(string),
        []
      )
      sa_iam_bindings = optional(
        map(
          list(string)
        ),
        {}
      )
    }
  )
}

variable "tags" {
  description = "vm tags"
  type        = list(string)
  default     = []
}

variable "labels" {
  description = "vm lables"
  type        = map(string)
  default     = {}
}

variable "iam_roles" {
  description = "Iam roles for the vm"
  type = list(
    object(
      {
        role    = string
        members = list(string)
      }
    )
  )
  default = []
}

variable "additional_disks" {
  description = "Zonal disks to create and attach in list order, keyed by their name suffix"
  type = list(object({
    name                                  = string
    auto_delete                           = optional(bool, false)
    description                           = optional(string)
    type                                  = optional(string)
    size                                  = optional(number)
    labels                                = optional(map(string))
    access_mode                           = optional(string)
    architecture                          = optional(string)
    physical_block_size_bytes             = optional(number)
    provisioned_iops                      = optional(number)
    provisioned_throughput                = optional(number)
    storage_pool                          = optional(string)
    licenses                              = optional(list(string))
    image                                 = optional(string)
    snapshot                              = optional(string)
    source_disk                           = optional(string)
    source_instant_snapshot               = optional(string)
    source_storage_object                 = optional(string)
    enable_confidential_compute           = optional(bool)
    create_snapshot_before_destroy        = optional(bool)
    create_snapshot_before_destroy_prefix = optional(string)
    async_primary_disk = optional(object({
      disk = string
    }))
    disk_encryption_key = optional(object({
      kms_key_self_link       = optional(string)
      kms_key_service_account = optional(string)
      raw_key                 = optional(string)
      rsa_encrypted_key       = optional(string)
    }))
    source_image_encryption_key = optional(object({
      kms_key_self_link       = optional(string)
      kms_key_service_account = optional(string)
      raw_key                 = optional(string)
    }))
    source_snapshot_encryption_key = optional(object({
      kms_key_self_link       = optional(string)
      kms_key_service_account = optional(string)
      raw_key                 = optional(string)
    }))
    guest_os_features = optional(set(object({
      type = string
    })))
    params = optional(object({
      resource_manager_tags = optional(map(string))
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      update = optional(string)
    }))
  }))
  default  = []
  nullable = false
}

variable "spot" {
  description = "Spot instance type"
  type        = bool
  default     = false
}
