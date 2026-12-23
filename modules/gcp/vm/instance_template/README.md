# GCP Compute Engine Instance Template Submodule

This module manages one global [`google_compute_instance_template`](https://registry.terraform.io/providers/hashicorp/google/6.40.0/docs/resources/compute_instance_template.html). It requires Terraform 1.3 or later and Google provider 6.40.0.

## Usage

Enable the Compute Engine API (`compute.googleapis.com`) in the target project. The following example creates a template with a private network interface and a boot disk initialized from an image family.

```hcl
module "instance_template" {
  source = "./modules/gcp/vm/instance_template"

  project_id   = "my-gcp-project"
  region       = "us-central1"
  name_prefix  = "worker-"
  machine_type = "e2-medium"

  disks = [
    {
      boot         = true
      source_image = "debian-cloud/debian-13"
      disk_type    = "pd-balanced"
      disk_size_gb = 20
    }
  ]

  network_interfaces = [{ subnetwork = "workers" }]

  service_account = {
    email  = "worker@my-gcp-project.iam.gserviceaccount.com"
    scopes = ["cloud-platform"]
  }
}
```

Use `nonsensitive(module.instance_template.this.self_link)` to reference the template from a VM or instance group. This removes the sensitive marking only from the self-link.

Changing a template requires replacement. The module sets `create_before_destroy = true` so Terraform creates the replacement first. Use `name_prefix` or omit both naming inputs to generate unique names. If you set a fixed `name`, change it when replacing the template to avoid a name collision.

### Through `modules/gcp`

Use `instance_templates` to create standalone templates. Each entry takes the inputs below except `project_id`, which comes from `project.id`. The region defaults to `project.region`. If you omit both naming inputs, the map key followed by a hyphen becomes the name prefix.

```hcl
module "gcp" {
  source = "./modules/gcp"

  project = {
    id     = "my-gcp-project"
    region = "us-central1"
  }

  activate_apis = ["compute.googleapis.com"]

  instance_templates = {
    worker = {
      machine_type       = "e2-medium"
      disks              = [{ boot = true, source_image = "debian-cloud/debian-13" }]
      network_interfaces = [{ subnetwork = "workers" }]

      scheduling = {
        provisioning_model          = "SPOT"
        preemptible                 = true
        automatic_restart           = false
        on_host_maintenance         = "TERMINATE"
        instance_termination_action = "STOP"
      }
    }
  }
}
```

The parent exposes the resources as the sensitive map `module.gcp.instance_templates`. The map defaults to `{}`. Each entry in `vms` continues to create its own template independently.

### Template settings on a VM

Pass template settings directly to `modules/gcp/vm` or to an entry in `modules/gcp`'s `vms` map. The full `disks` and `network_interfaces` lists are available only on standalone templates. This VM has a private primary interface and a static public IP on its operations interface.

```hcl
module "vm" {
  source = "./modules/gcp/vm"

  project        = { id = "my-gcp-project", region = "us-central1" }
  name           = "worker"
  zone           = "us-central1-a"
  machine_type   = "n2-standard-4"
  network_config = { subnet = "workers" }

  additional_network_interfaces = [
    {
      subnetwork = "operations"
      public_ip = {
        static = {
          name        = "worker-operations-ip"
          description = "Operations interface for worker"
          labels      = { team = "operations" }
        }
        network_tier = "PREMIUM"
      }
    }
  ]

  advanced_machine_features = {
    enable_nested_virtualization = true
  }
}
```

| VM input | How the VM uses it |
|----------|--------------------|
| `template_name`, `name_prefix` | `name` names the VM. Set `template_name` for a fixed template name or `name_prefix` for a generated one. The default prefix is `default-instance-template-` |
| `project_id`, `region` | Override the template project and region. Defaults come from `project.id` and `project.region` |
| `disk`, `image`, `additional_disks` | The VM builds its boot disk from `disk` and `image`, then attaches [`additional_disks`](../disk/README.md#additional-vm-disks) in list order |
| `network_config` | Required primary interface. Set `subnet` and optionally `public_ip` for a static or ephemeral external IPv4 address |
| `additional_network_interfaces` | Interfaces appended after the primary interface in list order. Defaults to `[]`. Each entry accepts `public_ip` and the [template interface fields](#network_interfaces), including `subnetwork` |
| `service_account` | Supply an existing `email`, a `name` to create an account, or only `scopes` to use the default account. Omit the input to omit the block |
| `scheduling` | Explicit fields override the VM scheduling defaults. `provisioning_model` takes precedence over `spot` |
| `advanced_machine_features` | Defaults to `{ enable_nested_virtualization = false }` |
| `confidential_instance_config` | Defaults to `{ enable_confidential_compute = false }` |
| `network_performance_config` | Defaults to `{ total_egress_bandwidth_tier = "DEFAULT" }` |

### Public IPs on VM interfaces

The primary `network_config` and each `additional_network_interfaces` entry accept the same `public_ip` object.

* Set `public_ip = { static = { name = "worker-operations-ip" } }` to reserve an external IPv4 address through [`network/ip_address`](../../network/ip_address/README.md). Each reservation needs a unique name and uses the VM's project and the region of its zone.
* Under `static`, optionally set `address`, `description`, `labels`, and [`timeouts`](../../network/ip_address/README.md#timeouts). Omit `address` for automatic allocation. The description defaults to an empty string.
* Set `public_ip = { ephemeral = true }` to have Compute Engine assign an address without a reservation.
* Set `public_ip.network_tier` to choose the network tier. It defaults to `STANDARD` and applies to both the interface and any reservation.

On an additional interface, use `access_config` instead of `public_ip` to supply an existing address. Omit both for a private interface.

### Existing VM deployments

The VM inherits all network interfaces from its template, including the primary public IP settings. If you already set `network_config.public_ip`, review the plan for template and VM replacements before applying.

For existing static addresses, keep the current `network_tier` and move each reservation to its new Terraform state address before applying. For example, for a VM called `module.vm` and a reservation named `worker-ip`, run

```sh
terraform state mv 'module.vm.google_compute_address.public_ip["worker-ip"]' 'module.vm.module.public_ip["worker-ip"].google_compute_address.this'
```

Omit `image` in `modules/gcp/vm` or a `vms` entry to use the latest [Debian 13 image](https://docs.cloud.google.com/compute/docs/images) from `debian-cloud/debian-13`. To retain the previous default, set `image = { project = "rocky-linux-cloud", family = "rocky-linux-9-optimized-gcp" }`.

`modules/gcp/vm` now uses this local module with the stable Google provider. It keeps the previous resource address (`module.template.google_compute_instance_template.tpl`) and generated name prefix. Run `terraform init` and review `terraform plan` after upgrading. The VM wrapper now forwards `labels`, which can trigger replacement if you already supplied them.

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `machine_type` | Machine type, for example `e2-medium` | `string` | Required |
| `disks` | At least one disk, in attachment order | `list(object)` | Required |
| `name` | Fixed template name. Conflicts with `name_prefix` | `string` | `null` |
| `name_prefix` | Prefix for a generated name | `string` | `null` |
| `project_id` | Project ID. Defaults to the provider project | `string` | `null` |
| `region` | Region for resolving regional resources such as subnetworks | `string` | `null` |
| `description` | Template description | `string` | `null` |
| `instance_description` | Description assigned to instances | `string` | `null` |
| `min_cpu_platform` | Minimum CPU platform | `string` | `null` |
| `can_ip_forward` | Allow instances to forward IP packets | `bool` | `null` |
| `key_revocation_action_type` | Action on key revocation, either `STOP` or `NONE` | `string` | `null` |
| `labels` | Instance labels | `map(string)` | `null` |
| `metadata` | Instance metadata | `map(string)` | `null` |
| `metadata_startup_script` | Startup script. Omit the `startup-script` metadata key when using this input | `string` | `null` |
| `resource_manager_tags` | Map of `tagKeys/ID` to `tagValues/ID` | `map(string)` | `null` |
| `resource_policies` | Instance resource policy self-links | `list(string)` | `null` |
| `tags` | Network tags | `set(string)` | `null` |
| `network_interfaces` | Network interfaces in attachment order | `list(object)` | `[]` |
| `service_account` | Service account and OAuth scopes | `object` | `null` |
| `scheduling` | Provisioning, placement, maintenance and termination settings | `object` | `null` |
| `advanced_machine_features` | CPU, virtualization and UEFI networking settings | `object` | `null` |
| `confidential_instance_config` | Confidential VM settings | `object` | `null` |
| `guest_accelerators` | Accelerators to attach | `list(object)` | `[]` |
| `network_performance_config` | Network egress bandwidth | `object` | `null` |
| `reservation_affinity` | Reservations that instances can consume | `object` | `null` |
| `shielded_instance_config` | Shielded VM settings | `object` | `null` |
| `timeouts` | Operation timeout overrides | `object` | `null` |

## Type Details

Dotted fields belong to nested objects. Required fields apply when you supply the containing object. Repeated nested blocks default to empty collections.

### `disks[]`

| Field | Type | Description |
|-------|------|-------------|
| `boot` | `bool` | Use this disk to boot the VM |
| `auto_delete` | `bool` | Delete the disk when the VM is deleted |
| `source` | `string` | Name of an existing disk to attach |
| `source_image` | `string` | Image or image family to initialize a new disk |
| `source_snapshot` | `string` | Snapshot to restore to a new disk |
| `disk_name` | `string` | Name for a new disk |
| `device_name` | `string` | Device name visible to the guest |
| `disk_size_gb` | `number` | Disk size in GB |
| `disk_type` | `string` | Disk product such as `pd-balanced` or `local-ssd` |
| `type` | `string` | `PERSISTENT` or `SCRATCH` |
| `architecture` | `string` | Image architecture, either `ARM64` or `X86_64` |
| `guest_os_features` | `list(string)` | Guest operating system features for a bootable image |
| `interface` | `string` | Disk interface such as `SCSI` or `NVME` |
| `mode` | `string` | `READ_WRITE` or `READ_ONLY`. Boot disks require `READ_WRITE` |
| `provisioned_iops` | `number` | Provisioned I/O operations per second |
| `provisioned_throughput` | `number` | Provisioned throughput in MB/s |
| `labels` | `map(string)` | Disk labels |
| `resource_manager_tags` | `map(string)` | Resource Manager tags for the disk |
| `resource_policies` | `list(string)` | Disk resource policy names or IDs |
| `disk_encryption_key` | `object` | Cloud KMS settings for the disk |
| `source_image_encryption_key` | `object` | Key for decrypting the source image |
| `source_snapshot_encryption_key` | `object` | Key for decrypting the source snapshot |

### Disk encryption keys

All three encryption objects accept the KMS fields. Only the two source objects accept `raw_key` and `rsa_encrypted_key`. Choose one key representation per source. Terraform state can contain supplied keys even when outputs are marked sensitive.

| Field | Type | Description |
|-------|------|-------------|
| `kms_key_self_link` | `string` | Cloud KMS key self-link |
| `kms_key_service_account` | `string` | Service account for the KMS request |
| `raw_key` | `string` | Base64-encoded customer-supplied key |
| `rsa_encrypted_key` | `string` | Base64-encoded RSA-wrapped key |

### `network_interfaces[]`

Supply a `network` or `subnetwork` for each interface. Omit `access_config` for a private interface or use `access_config = [{}]` for an ephemeral external IPv4 address.

| Field | Type | Description |
|-------|------|-------------|
| `network` | `string` | Network name or self-link |
| `subnetwork` | `string` | Subnet name or self-link |
| `subnetwork_project` | `string` | Project that owns the subnet |
| `network_ip` | `string` | Internal IPv4 address |
| `ipv6_address` | `string` | Internal IPv6 address |
| `internal_ipv6_prefix_length` | `number` | Prefix length for the internal IPv6 range |
| `nic_type` | `string` | Virtual network adapter type, for example `GVNIC` |
| `queue_count` | `number` | Receive and transmit queue count |
| `stack_type` | `string` | IP stack, for example `IPV4_IPV6` |
| `access_config` | `list(object)` | External IPv4 configurations |
| `ipv6_access_config` | `list(object)` | External IPv6 configurations |
| `alias_ip_range` | `list(object)` | Alias IP ranges |

### Network interface blocks

| Field | Type | Required | Description |
|-------|------|:--------:|-------------|
| `access_config[].nat_ip` | `string` | no | Reserved external IPv4 address |
| `access_config[].network_tier` | `string` | no | Network service tier for IPv4 |
| `ipv6_access_config[].network_tier` | `string` | yes | Use `PREMIUM` for IPv6 |
| `alias_ip_range[].ip_cidr_range` | `string` | yes | CIDR range or prefix length to allocate |
| `alias_ip_range[].subnetwork_range_name` | `string` | no | Secondary range name. Omit for the primary range |

### `scheduling`

| Field | Type | Description |
|-------|------|-------------|
| `automatic_restart` | `bool` | Restart after a Compute Engine termination |
| `availability_domain` | `number` | Availability domain for placement |
| `instance_termination_action` | `string` | Action at termination, either `STOP` or `DELETE` |
| `min_node_cpus` | `number` | Minimum CPU count on the host node |
| `on_host_maintenance` | `string` | Maintenance policy, for example `MIGRATE` or `TERMINATE` |
| `preemptible` | `bool` | Allow Compute Engine to preempt the instance |
| `provisioning_model` | `string` | Provisioning model, for example `STANDARD` or `SPOT` |
| `termination_time` | `string` | RFC 3339 timestamp for termination |
| `local_ssd_recovery_timeout` | `list(object)` | Time to wait for Local SSD recovery |
| `max_run_duration` | `object` | Maximum runtime before termination |
| `node_affinities` | `set(object)` | Placement rules for sole-tenant nodes |
| `on_instance_stop_action.discard_local_ssd` | `bool` | Discard Local SSD contents when stopping |

### Scheduling durations and affinity rules

| Field | Type | Required | Description |
|-------|------|:--------:|-------------|
| `max_run_duration.seconds`, `local_ssd_recovery_timeout[].seconds` | `number` | yes | Whole seconds |
| `max_run_duration.nanos`, `local_ssd_recovery_timeout[].nanos` | `number` | no | Additional nanoseconds |
| `node_affinities[].key` | `string` | yes | Node label key |
| `node_affinities[].operator` | `string` | yes | Match operator, either `IN` or `NOT_IN` |
| `node_affinities[].values` | `set(string)` | yes | Label values for the rule |

### `advanced_machine_features`

| Field | Type | Description |
|-------|------|-------------|
| `enable_nested_virtualization` | `bool` | Enable virtualization inside the guest |
| `enable_uefi_networking` | `bool` | Enable UEFI networking |
| `performance_monitoring_unit` | `string` | CPU performance monitoring level |
| `threads_per_core` | `number` | Threads per physical core |
| `turbo_mode` | `string` | Turbo frequency mode |
| `visible_core_count` | `number` | Physical cores exposed to the guest |

### Service accounts, accelerators and reservations

| Field | Type | Required | Description |
|-------|------|:--------:|-------------|
| `service_account.email` | `string` | no | Service account email. Omit to use the default Compute Engine account |
| `service_account.scopes` | `set(string)` | yes | OAuth scope URLs or short names |
| `guest_accelerators[].type` | `string` | yes | Accelerator type |
| `guest_accelerators[].count` | `number` | yes | Number of cards |
| `network_performance_config.total_egress_bandwidth_tier` | `string` | yes | `DEFAULT` or `TIER_1` |
| `reservation_affinity.type` | `string` | yes | `ANY_RESERVATION`, `NO_RESERVATION` or `SPECIFIC_RESERVATION` |
| `reservation_affinity.specific_reservation.key` | `string` | yes | Use `compute.googleapis.com/reservation-name` to select by name |
| `reservation_affinity.specific_reservation.values` | `list(string)` | yes | Reservation selector values |

### Confidential and Shielded VMs

| Field | Type | Description |
|-------|------|-------------|
| `confidential_instance_config.confidential_instance_type` | `string` | Confidential computing technology |
| `confidential_instance_config.enable_confidential_compute` | `bool` | Enable confidential computing |
| `shielded_instance_config.enable_integrity_monitoring` | `bool` | Check boot measurements against the integrity baseline |
| `shielded_instance_config.enable_secure_boot` | `bool` | Verify boot component signatures |
| `shielded_instance_config.enable_vtpm` | `bool` | Enable the virtual trusted platform module |

### `timeouts`

| Field | Type | Description |
|-------|------|-------------|
| `create` | `string` | Creation timeout, for example `"30m"` |
| `delete` | `string` | Deletion timeout, for example `"30m"` |

## Outputs

| Name | Description |
|------|-------------|
| `this` | Full `google_compute_instance_template` resource, marked sensitive because disk settings can contain keys |
