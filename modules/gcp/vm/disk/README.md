# GCP Compute Engine Disk Submodule

This module manages one zonal [`google_compute_disk`](https://registry.terraform.io/providers/hashicorp/google/6.40.0/docs/resources/compute_disk). It requires Terraform 1.3 or later and Google provider 6.40.0.

## Usage

Enable the Compute Engine API (`compute.googleapis.com`) in the target project.

```hcl
module "disk" {
  source = "./modules/gcp/vm/disk"

  project_id = "my-gcp-project"
  zone       = "us-central1-a"
  name       = "worker-data"
  type       = "pd-balanced"
  size       = 100
  labels     = { workload = "worker" }

  create_snapshot_before_destroy = true
}
```

### Additional VM disks

Set `additional_disks` on `modules/gcp/vm` or an entry in `modules/gcp`'s `vms` map. The VM calls this module once per unique disk name using `for_each`. It supplies the VM project and zone and prefixes each disk name with the VM name. The template attaches disks in list order after the boot disk.

```hcl
module "vm" {
  source = "./modules/gcp/vm"

  project        = { id = "my-gcp-project", region = "us-central1" }
  name           = "worker"
  zone           = "us-central1-a"
  machine_type   = "e2-medium"
  network_config = { subnet = "workers" }
  service_account = {
    email  = "worker@my-gcp-project.iam.gserviceaccount.com"
    scopes = ["cloud-platform"]
  }

  additional_disks = [
    {
      name        = "logs"
      type        = "pd-balanced"
      size        = 40
      auto_delete = true
    },
    {
      name                           = "data"
      type                           = "pd-ssd"
      size                           = 100
      create_snapshot_before_destroy = true
    }
  ]
}
```

This creates `worker-logs` and `worker-data`. Each entry accepts the disk inputs below except `project_id` and `zone`. The extra `auto_delete` flag controls deletion by Compute Engine when the VM is deleted. It defaults to `false`. Terraform still manages the disks and can destroy them when you remove their configuration. A snapshot before destroy applies only when Terraform deletes the disk itself.

### Standalone disks through `modules/gcp`

Each entry in `disks` uses `project.id` and defaults its name to the map key. Standalone disks have an independent lifecycle and are left unattached. The parent returns a sensitive map of resources as `module.gcp.disks`.

```hcl
module "gcp" {
  source = "./modules/gcp"

  project       = { id = "my-gcp-project", region = "us-central1" }
  activate_apis = ["compute.googleapis.com"]

  disks = {
    archive = {
      zone = "us-central1-a"
      type = "pd-standard"
      size = 500
    }
  }
}
```

## Inputs

For an empty disk, specify `size`. To initialize from existing data, choose a source such as `image`, `snapshot` or `source_disk`. A smaller requested size can force disk replacement.

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `name` | Disk name, unique within the project and zone | `string` | Required |
| `project_id` | Project ID. Defaults to the provider project | `string` | `null` |
| `zone` | Disk zone. Defaults to the provider zone | `string` | `null` |
| `description` | Disk description | `string` | `null` |
| `type` | Disk type name or URL, for example `pd-balanced` | `string` | `null` |
| `size` | Disk capacity in GB | `number` | `null` |
| `labels` | Labels Terraform manages on the disk | `map(string)` | `null` |
| `access_mode` | Disk access mode, for example `READ_WRITE_SINGLE` | `string` | `null` |
| `architecture` | CPU architecture such as `X86_64` or `ARM64` | `string` | `null` |
| `physical_block_size_bytes` | Physical block size in bytes | `number` | `null` |
| `provisioned_iops` | Provisioned I/O operations per second | `number` | `null` |
| `provisioned_throughput` | Provisioned throughput in MiB/s | `number` | `null` |
| `storage_pool` | Storage pool name or URL | `string` | `null` |
| `licenses` | License URIs | `list(string)` | `null` |
| `image` | Image or family, for example `debian-cloud/debian-13` | `string` | `null` |
| `snapshot` | Snapshot name or URL. Use a full URL for a different project | `string` | `null` |
| `source_disk` | Partial or full URL of a disk to clone | `string` | `null` |
| `source_instant_snapshot` | Partial or full URL of an instant snapshot | `string` | `null` |
| `source_storage_object` | Cloud Storage URI of a `.tar.gz` disk image or VMDK file | `string` | `null` |
| `enable_confidential_compute` | Enable confidential computing on supported Hyperdisks. Requires `disk_encryption_key` when enabled | `bool` | `null` |
| `create_snapshot_before_destroy` | Take a snapshot before Terraform destroys the disk | `bool` | `null` |
| `create_snapshot_before_destroy_prefix` | Custom prefix for the final snapshot name | `string` | `null` |
| `async_primary_disk` | Primary disk for asynchronous replication | `object` | `null` |
| `disk_encryption_key` | Encryption settings for the disk | `object` | `null` |
| `source_image_encryption_key` | Key to decrypt the source image | `object` | `null` |
| `source_snapshot_encryption_key` | Key to decrypt the source snapshot | `object` | `null` |
| `guest_os_features` | Guest operating system features for bootable disks | `set(object)` | `[]` |
| `params` | Additional creation parameters | `object` | `null` |
| `timeouts` | Operation timeout overrides | `object` | `null` |

## Type Details

### Encryption keys

`disk_encryption_key`, `source_image_encryption_key` and `source_snapshot_encryption_key` share the following fields. Only `disk_encryption_key` supports `rsa_encrypted_key`. Choose one key representation per object. Terraform marks the inputs sensitive but can still store key material in state.

| Field | Type | Required | Description |
|-------|------|:--------:|-------------|
| `kms_key_self_link` | `string` | no | Cloud KMS key self-link |
| `kms_key_service_account` | `string` | no | Service account for the KMS request |
| `raw_key` | `string` | no | Base64-encoded customer-supplied key |
| `rsa_encrypted_key` | `string` | no | Base64-encoded RSA-wrapped key for the disk |

### Replication, guest features and tags

| Field | Type | Required | Description |
|-------|------|:--------:|-------------|
| `async_primary_disk.disk` | `string` | yes | Primary disk identifier when configuring asynchronous replication |
| `guest_os_features[].type` | `string` | yes | Feature name, for example `UEFI_COMPATIBLE` |
| `params.resource_manager_tags` | `map(string)` | no | Resource Manager tags, for example `{ "tagKeys/123" = "tagValues/456" }` |

### `timeouts`

| Field | Type | Required | Description |
|-------|------|:--------:|-------------|
| `create` | `string` | no | Creation timeout, for example `"30m"` |
| `update` | `string` | no | Update timeout, for example `"30m"` |
| `delete` | `string` | no | Deletion timeout, for example `"30m"` |

## Outputs

| Name | Description |
|------|-------------|
| `this` | Full `google_compute_disk` resource, marked sensitive because it can contain keys |
| `name` | Disk name for instance template attachments |
| `self_link` | Disk self-link |
