# GCP Compute Engine VM Submodule

This module creates one zonal Compute Engine VM from an [instance template](instance_template/README.md). By default, the VM has a 10 GB balanced persistent boot disk, the latest Debian 13 family image, and one private network interface.

## Usage

Use Terraform 1.3 or later and Google provider 6.40.0. Configure the provider project to match `project.id`, enable the Compute Engine API (`compute.googleapis.com`), and choose an existing subnet in the VM's region.

### Private VM

```hcl
provider "google" {
  project = "my-gcp-project"
  region  = "us-central1"
}

module "vm" {
  source = "./modules/gcp/vm"

  project        = { id = "my-gcp-project", region = "us-central1" }
  name           = "worker"
  zone           = "us-central1-a"
  machine_type   = "e2-medium"
  network_config = { subnet = "workers" }
}

output "worker_self_link" {
  value = module.vm.vm.self_link
}
```

### Through `modules/gcp`

Use the same provider configuration as above. Each entry in the `vms` map takes the same inputs as the VM module and inherits `project` from the parent. The map key identifies the Terraform module instance. The required `name` sets the Compute Engine instance name.

This example creates a VM named `worker-01` with a data disk and a second interface on a separate VPC. Only the second interface has a public IP.

```hcl
module "gcp" {
  source = "./modules/gcp"

  project       = { id = "my-gcp-project", region = "us-central1" }
  activate_apis = ["compute.googleapis.com"]

  vms = {
    worker = {
      name           = "worker-01"
      zone           = "us-central1-a"
      machine_type   = "e2-standard-2"
      network_config = { subnet = "workers" }

      disk = { size_gb = 20, type = "pd-balanced" }
      additional_disks = [
        { name = "data", size = 100, type = "pd-ssd" }
      ]

      additional_network_interfaces = [
        {
          subnet = "operations"
          public_ip = {
            static       = { name = "worker-01-operations-ip" }
            network_tier = "PREMIUM"
          }
        }
      ]

      service_account = {
        email  = "worker@my-gcp-project.iam.gserviceaccount.com"
        scopes = ["cloud-platform"]
      }
    }
  }
}

output "worker_id" {
  value = module.gcp.vms["worker"].id
}
```

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `project` | Project `id` and `region`, both strings | `object` | Required |
| `name` | VM name | `string` | Required |
| `zone` | Zone for the VM and its disks | `string` | Required |
| `machine_type` | Compute Engine machine type | `string` | Required |
| `network_config` | [Primary network interface](#network-interfaces) with optional `public_ip` | `object` | Required |
| `additional_network_interfaces` | Interfaces appended after the primary interface in list order | `list(object)` | `[]` |
| `disk` | Boot disk size in GB and disk type | `object` | `{ size_gb = 10, type = "pd-balanced" }` |
| `image` | Boot image `project`, `family`, or specific `name` | `object` | `{}` |
| `additional_disks` | [Zonal disks](disk/README.md#additional-vm-disks) to create and attach in list order | `list(object)` | `[]` |
| `service_account` | [Service account and OAuth scopes](#service-account-and-iam) | `object` | `null` |
| `iam_roles` | IAM bindings on the VM, each with a unique `role` and a list of `members` | `list(object)` | `[]` |
| `spot` | Use Spot provisioning | `bool` | `false` |
| `scheduling` | [Scheduling overrides](#scheduling) | `object` | `{}` |
| `labels` | VM labels | `map(string)` | `{}` |
| `tags` | Network tags | `list(string)` | `[]` |
| `metadata` | Instance metadata | `map(string)` | `{}` |
| `metadata_startup_script` | Startup script. Omit the `startup-script` metadata key when using this input | `string` | `null` |

### Instance template settings

The VM builds the template's `disks` and `network_interfaces` lists from the inputs above. See the [instance template reference](instance_template/README.md#type-details) for nested fields.

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `template_name` | Fixed template name. Takes precedence over `name_prefix` | `string` | `null` |
| `name_prefix` | Prefix for a generated template name | `string` | `"default-instance-template-"` |
| `project_id` | Template project override | `string` | `project.id` |
| `region` | Template region for resolving regional resources | `string` | `project.region` |
| `description` | Template description | `string` | `null` |
| `instance_description` | VM description | `string` | `null` |
| `min_cpu_platform` | Minimum CPU platform | `string` | `null` |
| `can_ip_forward` | Allow IP forwarding | `bool` | `null` |
| `key_revocation_action_type` | Action on encryption key revocation | `string` | `null` |
| `resource_manager_tags` | Resource Manager tag keys mapped to tag values | `map(string)` | `null` |
| `resource_policies` | Resource policy self-links | `list(string)` | `null` |
| `advanced_machine_features` | CPU, virtualization and UEFI networking settings | `object` | `{ enable_nested_virtualization = false }` |
| `confidential_instance_config` | Confidential VM settings | `object` | `{ enable_confidential_compute = false }` |
| `guest_accelerators` | Accelerator types and counts | `list(object)` | `[]` |
| `network_performance_config` | Network egress bandwidth | `object` | `{ total_egress_bandwidth_tier = "DEFAULT" }` |
| `reservation_affinity` | Compute reservations the VM can consume | `object` | `null` |
| `shielded_instance_config` | Shielded VM settings | `object` | `null` |
| `timeouts` | Template `create` and `delete` timeouts | `object` | `null` |

## Type Details

### Disks and boot image

The boot disk uses `debian-cloud/debian-13` by default. Set `image.project` and `image.family` to select another family, or set `image.name` to pin an image. A nonempty `name` takes precedence over `family`.

Compute Engine deletes the boot disk when you delete the VM. Each additional disk needs a unique `name` suffix. The [disk module](disk/README.md#inputs) creates it in the VM's zone as `<vm-name>-<suffix>`, such as `worker-01-data`. Additional disks default to `auto_delete = false`. Terraform can still destroy them when you remove their configuration.

### Network interfaces

Use `subnet` in both `network_config` and each entry in `additional_network_interfaces`. Additional interfaces follow the primary interface in list order.

```hcl
network_config = {
  subnet             = "workers"
  subnetwork_project = "host-project"
  network_ip         = "10.1.0.11"
  nic_type           = "GVNIC"
  alias_ip_range = [
    { ip_cidr_range = "10.20.0.0/24", subnetwork_range_name = "pods" }
  ]
}
```

| Field | Type | Purpose |
|-------|------|---------|
| `network` | `string` | VPC network name or self-link |
| `subnet` | `string` | Subnet name or self-link |
| `subnetwork_project` | `string` | Project that owns the subnet |
| `network_attachment` | `string` | Network attachment URI on the VM |
| `network_ip` | `string` | Internal IPv4 address |
| `nic_type`, `queue_count` | `string`, `number` | Virtual NIC type and queue count |
| `stack_type` | `string` | IP stack, for example `IPV4_IPV6` |
| `ipv6_address`, `internal_ipv6_prefix_length` | `string`, `number` | Internal IPv6 address and prefix length |
| `alias_ip_range` | `list(object)` | Each range requires `ip_cidr_range` and accepts `subnetwork_range_name` |
| `ipv6_access_config` | `list(object)` | Each entry requires `network_tier` and accepts `external_ipv6`, `external_ipv6_prefix_length`, `name`, and `public_ptr_domain_name` as strings |
| `public_ip` | `object` | External IPv4 configuration described below |

Use `public_ip` for external IPv4. The VM creates the provider's `access_config` block directly, so changing an external IPv4 address or its tier leaves the instance template unchanged. Raw `access_config` is available only on [standalone templates](instance_template/README.md#network_interfaces).

| External IPv4 mode | Interface setting |
|--------------------|-------------------|
| Private | Omit `public_ip` |
| Ephemeral | `public_ip = { ephemeral = true }` |
| Static | `public_ip = { static = { name = "worker-ip" } }` |

Choose exactly one of `static` or `ephemeral = true` when setting `public_ip`.

Give each static address a unique name. The VM uses [`network/ip_address`](../network/ip_address/README.md) to reserve each address in `project.id` and derives the region from `zone`. The `static` object also accepts `address`, `description`, `labels`, and `timeouts`. The `public_ip.network_tier` setting defaults to `STANDARD` and applies to both the interface and its reservation.

### Service account and IAM

Omit `service_account` to leave the service account block out of the template. Set `scopes` with one of these options.

* Supply `email` to attach an existing account.
* Supply `name` without `email` to create an account without a key. Optional `roles` grant project roles to the account. The `sa_iam_bindings` map assigns members to roles on the account itself.
* Supply only `scopes` to use the default Compute Engine service account.

Use `iam_roles` separately to manage who has access to the VM. Each binding manages all members of that role on the instance.

### Scheduling

Set `spot = true` to use Spot defaults. An explicit `scheduling.provisioning_model` takes precedence over `spot`. Individual [scheduling fields](instance_template/README.md#scheduling) override the defaults for the selected model.

| Field | Standard | Spot |
|-------|----------|------|
| `automatic_restart` | `true` | `false` |
| `on_host_maintenance` | `MIGRATE` | `TERMINATE` |
| `instance_termination_action` | Unset | `STOP` |

## Outputs

| Name | Description |
|------|-------------|
| `vm` | The `google_compute_instance_from_template` resource, including `id`, `self_link`, and `network_interface` |

The parent module exposes the same resource as `module.gcp.vms["<map-key>"]`.
