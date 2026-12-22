locals {
  rbac = {
    service_accounts = {
      external-dns = {
        namespace = "external-dns"
        name      = "external-dns"
      }
      fluent = {
        namespace = "fluent"
        name      = "fluent"
      }
      vedrosa = {
        namespace = "vedro"
        name      = "vedrosa"
      }
    }
  }
}
