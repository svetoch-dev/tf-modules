# GCP v3.0.0 upgrade guide for AI agents

Use this guide in the **consuming Terraform root**. Preserve existing Google Cloud resource IDs and behavior. Separate changes needed for the upgrade from requests to create resources, change operating systems, or alter access.

| Target change | When to act |
|---------------|-------------|
| `gcp-v3.0.0-alpha-1.11` · [Identity Platform](#identity-platform) | Only when adopting an existing configuration. Existing users of the module have no address change. |
| `gcp-v3.0.0-alpha-1.12` · [Project APIs](#project-apis) | For every API managed by the previous Project Factory integration. |
| `gcp-v3.0.0-alpha-1.12` · [VMs](#vm-configuration) | For each VM, including direct calls to `modules/gcp/vm`. Check the template even when the VM has no additional disks or public IP. |
| `gcp-v3.0.0-alpha-1.12` · [Standalone disks and templates](#standalone-disks-and-templates) | Only when adopting independently managed resources. |

The baseline is `gcp-v3.0.0-alpha-1.10`. For earlier sources, also check the intervening [GCP changelog](../CHANGELOG_GCP.md). Verify the target tag or commit exists before changing the source reference.

## Inventory and execution rules

1. Identify each Terraform root, module source and revision, backend, workspace, project ID, provider aliases and variable files. Follow nested wrappers to the GCP or VM call. Work on one state at a time.
2. With the old configuration initialized, run `terraform workspace show` and `terraform state list`. Record the current resource IDs and relevant settings locally. Capture a baseline plan with the project's usual inputs so you can distinguish existing drift from upgrade changes.
3. Update the source revision and adjust inputs as described below. Run `terraform init` and `terraform validate`. The new submodules require Terraform 1.3 or later and pin the Google provider to 6.40.0. Review any lockfile changes.
4. Build a table of exact source address, destination address, resource ID and intended action. Copy prefixes and quoted keys from state. A wrapper such as `module.platform.module.gcp` must appear on both sides. Never infer a map key from a GCP display name.
5. Check every pair against the same state. Preview eligible moves with `terraform state mv -dry-run`. If authorized to change state, confirm a recoverable backend snapshot or protected backup, coordinate with other writers, then repeat the reviewed commands without `-dry-run`. Keep locking enabled. Otherwise, return the commands and mark the moves as pending.

| Source in state | Destination in state | Agent action |
|-----------------|----------------------|--------------|
| Yes | No | Verify that the destination configuration describes the same object, then preview the move. |
| No | Yes | Check the ID. Skip an already completed move. |
| Yes | Yes | Stop and resolve the ownership conflict. Never overwrite either binding. |
| No | No | Skip absent optional resources. If an existing resource is expected, check the workspace, module path and owner before considering import. |

State moves take effect immediately. After an interruption, list state again and resume from the table. Keep raw state, saved plans, secrets and key material out of commits, logs and agent responses.

## Project APIs

Keep the existing `activate_apis` list for a behavior-preserving upgrade. The parent now calls [`project/api`](../modules/gcp/project/api/README.md) once per distinct service. Move each old `project_services` entry, including services provided by a wrapper.

```sh
terraform state mv -dry-run \
  'module.gcp.module.enable_apis.google_project_service.project_services["compute.googleapis.com"]' \
  'module.gcp.module.enable_apis["compute.googleapis.com"].google_project_service.this'
```

The optional object form uses `service` when supplied and otherwise uses the entry key. Both the module instance and `module.gcp.apis` use the resolved service name. For example, `compute = { service = "compute.googleapis.com" }` still uses the key `"compute.googleapis.com"` in state. Keep the same project and service names.

**Both disable flags default to `true` in the parent.** A destroy action can disable the API and dependent services. Stop if a previously managed API shows a create or delete action during a refactor. If the requested change is to stop managing an API while leaving it enabled, first apply `disable_on_destroy = false` for that service in an authorized, separate change. Verify the flag in state before removing the entry.

## VM configuration

Compare each [VM](../modules/gcp/vm/README.md) with the old template and running instance before moving state.

| Check | Preserve during the upgrade |
|-------|-----------------------------|
| Boot image | Keep any explicit `image.project`, `image.name` or `image.family`. A nonempty name takes precedence. An omitted or empty image now selects `debian-cloud/debian-13`. If the old deployment used the Rocky Linux fallback, set `image = { project = "rocky-linux-cloud", family = "rocky-linux-9-optimized-gcp" }`. Check the actual image before changing families. |
| Disks | Keep the VM `name`, `zone`, boot `disk`, and the order, suffixes, sizes, types and `auto_delete` flags in `additional_disks`. A disk named `worker-01-data` can have the state key `"data"`. The boot disk is part of the template and has no separate move. |
| Interfaces | Keep `network_config.subnet` and the existing `public_ip` mode. The VM now inherits all interfaces from the template. Additional interfaces use `additional_network_interfaces` in attachment order. Avoid adding interfaces during the refactor. |
| Static IPv4 | Match `public_ip.static.name`, the reserved address, project and region. Set `public_ip.network_tier` to the reservation's actual tier. The previous reservation omitted the tier, while the new module sends the interface tier, which defaults to `STANDARD`. Flag any mismatch before applying. |
| Template | The provider changes from `google-beta` to `google`. Check provider mappings, the generated prefix `default-instance-template-` and any labels, which now reach the template. Review template replacements even after the state move. A fixed name can collide when Terraform creates the replacement first. |
| Scheduling and access | Retain `spot`, service account email or creation name, scopes and IAM bindings. Check the planned Spot settings against the old template, including `preemptible`. An explicit `scheduling.provisioning_model` overrides `spot`. Omitting `service_account` now omits the template block. |

### VM state moves

For a parent call, replace `module.gcp.module.vms["worker"]` with the exact prefix from state. For a direct call, replace that entire prefix with the VM call address, such as `module.vm`. Keep the VM instance itself at `google_compute_instance_from_template.this`.

**Instance template** — move one per existing VM whose resource still ends in `.tpl`.

```sh
terraform state mv -dry-run \
  'module.gcp.module.vms["worker"].module.template.google_compute_instance_template.tpl' \
  'module.gcp.module.vms["worker"].module.template.google_compute_instance_template.this'
```

**Additional disks** — repeat per disk suffix. The resource inside the new module is named `main`.

```sh
terraform state mv -dry-run \
  'module.gcp.module.vms["worker"].google_compute_disk.disks["data"]' \
  'module.gcp.module.vms["worker"].module.disks["data"].google_compute_disk.main'
```

**Static public IPs** — repeat per VM-owned reservation name. Skip private interfaces, ephemeral IPs and addresses managed elsewhere.

```sh
terraform state mv -dry-run \
  'module.gcp.module.vms["worker"].google_compute_address.public_ip["worker-ip"]' \
  'module.gcp.module.vms["worker"].module.public_ip["worker-ip"].google_compute_address.this'
```

Do not move the VM's service account or instance IAM bindings solely for this upgrade. A state move preserves the resource binding. It cannot prevent replacement caused by different template contents or a changed VM source template.

## Standalone disks and templates

The parent maps `disks` and `instance_templates` default to `{}`. Leave them empty for a VM-only upgrade. VM-owned disks and templates belong under the VM prefix above. Adding the same resources to the standalone maps would create a second owner.

For an explicitly requested transfer of an independent resource, match its project, name, location and configuration first. Use the same state checks as above and the actual source address. The following destinations assume the map key `"archive"` or `"worker"`.

| Resource | Parent destination | Direct call example |
|----------|--------------------|---------------------|
| [Zonal disk](../modules/gcp/vm/disk/README.md) | `module.gcp.module.disks["archive"].google_compute_disk.main` | `module.disk.google_compute_disk.main` |
| [Instance template](../modules/gcp/vm/instance_template/README.md) | `module.gcp.module.instance_templates["worker"].google_compute_instance_template.this` | `module.instance_template.google_compute_instance_template.this` |

Standalone templates accept `disks` and `network_interfaces` directly. Update references to use the child module's `this` output or the parent's sensitive `disks` and `instance_templates` maps. Keep sensitive outputs protected.

## Identity Platform

Skip this section if management is unchanged. For projects without a managed configuration, leaving `identity_platform` omitted or `null` keeps it unmanaged. An empty object enables management. For intentional adoption, enable `identitytoolkit.googleapis.com`, model the existing [Identity Platform settings](../modules/gcp/identity_platform/README.md), and check for an existing state owner.

If Terraform already manages the configuration in this state, move the existing binding to the chosen address. If it exists only in Google Cloud, use **one** authorized import matching the call path and project ID. Identity Platform has one configuration per project.

```sh
# Through modules/gcp
terraform import 'module.gcp.module.identity_platform[0].google_identity_platform_config.main' 'projects/my-gcp-project/config'
```

```sh
# Direct call
terraform import 'module.identity_platform.google_identity_platform_config.main' 'projects/my-gcp-project/config'
```

Review sign-in methods, authorized domains, MFA, tenants and blocking functions for unintended changes. Removing the Terraform resource leaves the project configuration in Google Cloud.

## Verify and report

1. Re-run `terraform state list` and compare resource IDs with the inventory. Each completed move must have exactly one destination and no old binding.
2. Run a full `terraform plan` with the same workspace and variable files as the baseline. If the workflow supports saved plans, set `PLAN_FILE` to a protected path outside the repository and pass `-out="$PLAN_FILE"` to the plan command. This filter reports changed resource addresses and actions without printing resource values.

   ```sh
   terraform show -json "$PLAN_FILE" | jq -r '
     .resource_changes[]?
     | select(.mode == "managed" and .change.actions != ["no-op"])
     | [.address, (.change.actions | join(","))] | @tsv'
   ```

3. Expect unchanged IDs and no infrastructure actions for address-only moves. Investigate every unexpected create, delete or replacement. For VM replacements, identify the triggering fields, downtime, boot disk and data disk deletion risk, and whether an ephemeral address could change. Never apply a plan with unexplained changes.
4. Report the root, workspace, revisions, configuration edits, completed and pending moves or imports, plan counts, and any remaining decisions. State explicitly whether the plan was run and whether anything was applied. Apply only within the operator's authorization.
