variable "service" {
  description = "Service name of the API to enable, such as compute.googleapis.com"
  type        = string
  nullable    = false
}

variable "project_id" {
  description = "Project ID where the API should be enabled. Defaults to the provider project"
  type        = string
  default     = null
}

variable "disable_on_destroy" {
  description = "Whether to disable the API when Terraform destroys the resource"
  type        = bool
  default     = null
}

variable "disable_dependent_services" {
  description = "Whether to also disable services that depend on this API when disabling it"
  type        = bool
  default     = null
}

variable "timeouts" {
  description = "Timeout overrides for project service operations"
  type = object(
    {
      create = optional(string),
      read   = optional(string),
      update = optional(string),
      delete = optional(string),
    }
  )
  default = null
}
