# GCP Subnet Submodule

This module manages one `google_compute_subnetwork` with Google provider 6.40.0. The parent network module calls it with `for_each` over the `subnets` map and supplies the VPC and project. [Provider reference](https://registry.terraform.io/providers/hashicorp/google/6.40.0/docs/resources/compute_subnetwork)

## Usage

```hcl
module "subnets" {
  source   = "./subnet"
  for_each = var.subnets

  name          = each.key
  project_id    = "my-gcp-project"
  network       = "projects/my-gcp-project/global/networks/main"
  region        = each.value.region
  ip_cidr_range = each.value.ip_cidr_range
}
```

`name` and `network` are required. Set `ip_cidr_range` or `reserved_internal_range` as appropriate for IPv4. If omitted, `project_id` and `region` come from the provider configuration. Use `log_config` to configure VPC Flow Logs. Each entry in `secondary_ip_range` takes a `range_name` and either an `ip_cidr_range` or a `reserved_internal_range`. To clear the secondary ranges, use an empty list with `send_secondary_ip_range_if_empty = true`.

The `this` output exposes the subnet resource, including its ID and self-link. The parent network module exposes subnets by name.

## Upgrading existing networks

Terraform moves existing local `module.subnet` instances to `module.subnets` automatically on upgrade.

If you are upgrading directly from the upstream subnet module, move each subnet's Terraform state before applying. For a network module instance at `module.network["main"]` and a subnet named `apps` in `us-central1`, run:

```sh
terraform state mv \
  'module.network["main"].module.subnets.google_compute_subnetwork.subnetwork["us-central1/apps"]' \
  'module.network["main"].module.subnets["us-central1/apps"].google_compute_subnetwork.this'
```

Use the module prefix and `region/name` key shown by `terraform state list` for each subnet. Run `terraform plan` after the moves and confirm the upgrade does not propose subnet recreation.
