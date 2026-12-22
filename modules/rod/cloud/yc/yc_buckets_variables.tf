locals {
  yc_buckets = {
    format("%s-logs-%s", var.company.name, var.env.short_name) = {
      #force_destroy should be oposite to deletion_protection 
      force_destroy = var.env.cloud.buckets.deletion_protection ? false : true
      storage_class = "STANDARD"
      admins = [
        "serviceAccount:${module.yc.iam.service_accounts["fluent"].id}"
      ]
      lifecycle_rules = [{
        enabled = true
        expiration = {
          days = 1
        }
      }]
    }
  }
}
