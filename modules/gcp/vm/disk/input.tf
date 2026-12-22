variable "name" {
  description = "Name of the disk"
  type        = string
  nullable    = false
}

variable "project_id" {
  description = "Project ID. Defaults to the provider project"
  type        = string
  default     = null
}

variable "zone" {
  description = "Zone for the disk. Defaults to the provider zone"
  type        = string
  default     = null
}

variable "description" {
  description = "Description of the disk"
  type        = string
  default     = null
}

variable "type" {
  description = "Disk type name or URL"
  type        = string
  default     = null
}

variable "size" {
  description = "Disk size in GB"
  type        = number
  default     = null
}

variable "labels" {
  description = "Labels to manage on the disk"
  type        = map(string)
  default     = null
}

variable "access_mode" {
  description = "Read and write access mode for the disk"
  type        = string
  default     = null
}

variable "architecture" {
  description = "CPU architecture for the disk"
  type        = string
  default     = null
}

variable "physical_block_size_bytes" {
  description = "Physical block size in bytes"
  type        = number
  default     = null
}

variable "provisioned_iops" {
  description = "Provisioned I/O operations per second"
  type        = number
  default     = null
}

variable "provisioned_throughput" {
  description = "Provisioned disk throughput in MiB/s"
  type        = number
  default     = null
}

variable "storage_pool" {
  description = "Storage pool name or URL"
  type        = string
  default     = null
}

variable "licenses" {
  description = "License URIs for the disk"
  type        = list(string)
  default     = null
}

variable "image" {
  description = "Image or image family to initialize the disk"
  type        = string
  default     = null
}

variable "snapshot" {
  description = "Snapshot to restore to the disk"
  type        = string
  default     = null
}

variable "source_disk" {
  description = "Source disk URL to clone"
  type        = string
  default     = null
}

variable "source_instant_snapshot" {
  description = "Instant snapshot URL to restore"
  type        = string
  default     = null
}

variable "source_storage_object" {
  description = "Cloud Storage URI of a disk image archive or VMDK file"
  type        = string
  default     = null
}

variable "enable_confidential_compute" {
  description = "Enable confidential computing for a supported Hyperdisk"
  type        = bool
  default     = null
}

variable "create_snapshot_before_destroy" {
  description = "Whether Terraform should take a snapshot before destroying the disk"
  type        = bool
  default     = null
}

variable "create_snapshot_before_destroy_prefix" {
  description = "Name prefix for the snapshot created before disk destruction"
  type        = string
  default     = null
}

variable "async_primary_disk" {
  description = "Primary disk for asynchronous replication"
  type = object(
    {
      disk = string,
    }
  )
  default = null
}

variable "disk_encryption_key" {
  description = "Encryption key for the disk"
  type = object(
    {
      kms_key_self_link       = optional(string),
      kms_key_service_account = optional(string),
      raw_key                 = optional(string),
      rsa_encrypted_key       = optional(string),
    }
  )
  default   = null
  sensitive = true
}

variable "source_image_encryption_key" {
  description = "Key for decrypting the source image"
  type = object(
    {
      kms_key_self_link       = optional(string),
      kms_key_service_account = optional(string),
      raw_key                 = optional(string),
    }
  )
  default   = null
  sensitive = true
}

variable "source_snapshot_encryption_key" {
  description = "Key for decrypting the source snapshot"
  type = object(
    {
      kms_key_self_link       = optional(string),
      kms_key_service_account = optional(string),
      raw_key                 = optional(string),
    }
  )
  default   = null
  sensitive = true
}

variable "guest_os_features" {
  description = "Guest operating system features for a bootable disk"
  type = set(
    object(
      {
        type = string,
      }
    )
  )
  default  = []
  nullable = false
}

variable "params" {
  description = "Additional disk creation parameters, including Resource Manager tags"
  type = object(
    {
      resource_manager_tags = optional(
        map(string)
      ),
    }
  )
  default = null
}

variable "timeouts" {
  description = "Timeouts for creating, updating and deleting the disk"
  type = object(
    {
      create = optional(string),
      delete = optional(string),
      update = optional(string),
    }
  )
  default = null
}
