locals {
  gcp_buckets = {
    format("%s-logs-%s", var.company.name, var.env.short_name) = {
      #force_destroy should be oposite to deletion_protection 
      force_destroy        = var.env.cloud.buckets.deletion_protection ? false : true
      storage_class        = "STANDARD"
      location             = var.env.cloud.location.region
      bucket_policy_only   = true
      soft_delete_duration = 0
      admins = [
        "serviceAccount:fluent@${var.env.cloud.id}.iam.gserviceaccount.com"
      ]
      viewers = [
      ]
      creators = var.env.initial_start ? [] : [
        "serviceAccount:service-${data.google_project.project.number}@gcp-sa-logging.iam.gserviceaccount.com"
      ]
      lifecycle_rules = [{
        action = {
          type = "Delete"
        },
        condition = {
          age = "1"
        }
      }]
    }
  }
}
