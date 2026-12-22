variable "project" {
  description = "Project configuration"
  type = object({
    id     = string
    region = string
  })
}

variable "gcs" {
  description = "A list of gcs buckets more info - https://github.com/terraform-google-modules/terraform-google-cloud-storage"
  type        = any
  default     = {}
}

variable "activate_apis" {
  description = "What apis need to be activated in a gcp project"
  type        = list(string)
  default     = []
}

variable "k8s" {
  description = "GKE clusters and node pools configuration"
  type        = any
  default     = {}
}

variable "identity_platform" {
  description = "Identity Platform configuration for this project. Leave null to skip management."
  type = object(
    {
      authorized_domains         = optional(list(string))
      autodelete_anonymous_users = optional(bool)
      sign_in                    = optional(any)
      sms_region_config          = optional(any)
      blocking_functions         = optional(any)
      client                     = optional(any)
      mfa                        = optional(any)
      monitoring                 = optional(any)
      multi_tenant               = optional(any)
      quota                      = optional(any)
      timeouts                   = optional(any)
    }
  )
  default = null
}

variable "recaptcha" {
  description = "A map of reCAPTCHA Enterprise keys to create in this project"
  type        = any
  default     = {}
}

variable "networks" {
  description = "Networking configuration for this project"
  type        = any
  default     = {}
}

variable "iam" {
  description = "Gcp project iam definition more info in submodule  ./iam"
  type = object(
    {
      custom_roles     = optional(any, {})
      service_accounts = optional(any, {})
      roles            = optional(any, {})
    }
  )
  default = {
    custom_roles     = {}
    service_accounts = {}
    roles            = {}
  }
}

variable "gars" {
  description = "A list of gar registries to create in this project"
  type        = any
  default     = {}
}

variable "gcrs" {
  description = "A list of gcr registries to create in this project"
  type        = any
  default     = {}
}

variable "dns_zones" {
  description = "A list of dns zones to create in this project"
  type        = any
  default     = {}
}

variable "cloudsql_postgres" {
  description = "A list of cloudsql postgres dbs more info"
  type        = any
  default     = {}
}

variable "redis_instances" {
  description = "A list of memorystore redis instances"
  type        = any
  default     = {}
}

variable "cloudrun_services" {
  description = "A list of cloudrun service instances"
  type        = any
  default     = {}
}

variable "application_lbs" {
  description = "A list of application loadbalancers"
  type        = any
  default     = {}
}

variable "kms_key_rings" {
  description = "A list of kms key rings"
  type        = any
  default     = {}
}

variable "cloud_tasks" {
  description = "A list of cloud tasks"
  type        = any
  default     = {}
}

variable "cloud_schedules" {
  description = "A list of cloud schedules"
  type        = any
  default     = {}
}

variable "firestores" {
  description = "A list of firestores"
  type        = any
  default     = {}
}

variable "disks" {
  description = "Standalone zonal Compute Engine disks keyed by disk identifier"
  type        = any
  default     = {}
}

variable "instance_templates" {
  description = "Standalone Compute Engine instance templates keyed by template identifier"
  type        = any
  default     = {}
}

variable "vms" {
  description = "A list of virtual machines"
  type        = any
  default     = {}

  validation {
    condition     = alltrue([for vm in var.vms : try(vm.disks, null) == null])
    error_message = "Use disk and image for the VM boot disk and additional_disks for extra disks. The disks list is only available on standalone instance templates."
  }

  validation {
    condition     = alltrue([for vm in var.vms : try(vm.network_interfaces, null) == null])
    error_message = "Use network_config for the primary VM interface and additional_network_interfaces for extra interfaces. The network_interfaces list is only available on standalone instance templates."
  }
}

variable "pubsubs" {
  description = "A list of pubsub messaging services to create in this project"
  type        = any
  default     = {}
}

variable "monitoring" {
  description = "Gcp project iam definition more info in submodule  ./monitoring"
  type        = any
  default     = {}
}

variable "logging" {
  description = "Logging settings"
  type        = any
  default     = {}
}

variable "alloydbs" {
  description = "Alloydb clusters"
  type        = any
  default     = {}
}

variable "cloudrun_jobs" {
  description = "cloudrun jobs"
  type        = any
  default     = {}
}
