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
  description = "List of API service names or an object of per-API settings. Each service defaults to its object key."
  type        = any
  default     = []
  nullable    = false

  validation {
    condition = try(
      can(keys(var.activate_apis)) ?
      alltrue([for api in var.activate_apis : can(keys(api))]) :
      alltrue([for service in var.activate_apis : service == tostring(service) && trimspace(service) != ""]),
      false
    )
    error_message = "Set activate_apis to a list of service names or an object whose values are API configuration objects."
  }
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
