locals {
  yc_iam = {
    service_accounts = {
      external-dns = {
        name        = "external-dns-${var.env.short_name}"
        description = "k8s sigs external dns service account"
        roles = [
          "dns.admin"
        ]
        federated_credentials = var.env.initial_start == true ? {} : {
          main = {
            federation_id       = module.yc.k8s_clusters[var.env.short_name].federation.id
            external_subject_id = "system:serviceaccount:external-dns:external-dns"
          }
        }
      },
      fluent = {
        name        = "fluent-${var.env.short_name}"
        description = "service account for fluent"
        federated_credentials = var.env.initial_start == true ? {} : {
          main = {
            federation_id       = module.yc.k8s_clusters[var.env.short_name].federation.id
            external_subject_id = "system:serviceaccount:fluent:fluent"
          }
        }
      }
      vedrosa = {
        name        = "vedrosa-${var.env.short_name}"
        description = "service account for vedro bucket controller"
        roles = [
          "storage.admin",
          "iam.serviceAccounts.admin",
        ]
        cloud_roles = ["resource-manager.viewer"]
        organization_roles = var.env.cloud.organization_id != null && var.env.cloud.organization_id != "" ? [
          "organization-manager.users.viewer"
        ] : []
        federated_credentials = var.env.initial_start == true ? {} : {
          main = {
            federation_id       = module.yc.k8s_clusters[var.env.short_name].federation.id
            external_subject_id = "system:serviceaccount:vedro:vedrosa"
          }
        }
      }
    }
  }
}
