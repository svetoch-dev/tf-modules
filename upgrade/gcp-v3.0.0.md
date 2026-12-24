# GCP v3.0.0 upgrade guide for AI agents

Use this guide in the **consuming Terraform root**. Preserve existing Google Cloud resource IDs and behavior. Separate changes needed for the upgrade from requests to create resources, change operating systems, or alter access.

| Target change | When to act |
|---------------|-------------|
| `gcp-v3.0.0-alpha-1.12` · [Project APIs](#project-apis) | For every API managed by the previous Project Factory integration. |
| `gcp-v3.0.0-alpha-1.12` · [VMs](#vm-configuration) | For each VM, including direct calls to `modules/gcp/vm`. Check the template even when the VM has no additional disks or public IP. |
| `gcp-v3.0.0-alpha-1.12` · [Standalone disks and templates](#standalone-disks-and-templates) | Only when adopting independently managed resources. |

The baseline is `gcp-v3.0.0-alpha-1.11`. For earlier sources, also check the intervening [GCP changelog](../CHANGELOG_GCP.md). Verify the target tag or commit exists before changing the source reference.

## Prepare the migration

Use [Terraform `moved` blocks](https://developer.hashicorp.com/terraform/language/modules/develop/refactoring) for resources already managed in the same state. Write them to `moved.tf` in the consuming root and include them in the upgrade review. Do not execute imperative state changes or edit downloaded module files.

1. Identify each Terraform root, module revision, backend, workspace, project, provider mappings and variable files. Capture a baseline plan through the project's normal workflow. Use a protected state inventory to record the exact resource addresses, IDs and providers. Never include raw state, saved plans or secrets in commits, logs or agent responses.
2. Compare the inventory with the target configuration. Check the [template provider](#template-provider-transition) before selecting the first revision. The new submodules require Terraform 1.3 or later and pin the Google provider to 6.40.0.
3. Build a table of source address, destination address, resource ID and intended action. Copy the full module paths, including wrapper prefixes, from state. For example, replace `module.gcp` with `module.platform.module.gcp` on both sides when that is the actual path.
4. Write one block per distinct address pair. Use literal Terraform addresses with quoted instance keys. A `moved` block cannot iterate over `for_each`, use wildcards or interpolate variables. Reuse an existing move if it already covers the pair. Keep historical blocks so workspaces upgrading later can follow the same path.

| Source in state | Destination in state | Agent action |
|-----------------|----------------------|--------------|
| Yes | No | Verify that the destination describes the same object and add the move. |
| No | Yes | Check the ID. Retain any existing move and skip duplicate work. |
| Yes | Yes | Stop and resolve the ownership conflict. Never overwrite either binding. |
| No | No | Skip absent optional resources. For an expected resource, check the workspace, module path and owner before considering adoption. |

The plan previews moves. Only an authorized apply persists them. Keep the old binding intact until then. If the addresses are in different states, report that a separate transfer is needed.

## Project APIs

Keep the existing `activate_apis` list for a behavior-preserving upgrade. The parent now calls [`project/api`](../modules/gcp/project/api/README.md) once per distinct service. Move each old `project_services` entry, including services provided by a wrapper.

```hcl
moved {
  from = module.gcp.module.enable_apis.google_project_service.project_services["compute.googleapis.com"]
  to   = module.gcp.module.enable_apis["compute.googleapis.com"].google_project_service.this
}
```

The optional object form uses `service` when supplied and otherwise uses the entry key. Both the module instance and `module.gcp.apis` use the resolved service name. For example, `compute = { service = "compute.googleapis.com" }` still uses the key `"compute.googleapis.com"` in state. Keep the same project and service names.

**Both disable flags default to `true` in the parent.** A destroy action can disable the API and dependent services. Stop if a previously managed API shows a create or delete action during a refactor. If the requested change is to stop managing an API while leaving it enabled, first apply `disable_on_destroy = false` for that service in an authorized, separate change. Verify the flag in state before removing the entry.

## VM configuration

Compare each [VM](../modules/gcp/vm/README.md) with the old template and running instance before writing the moves.

| Check | Preserve during the upgrade |
|-------|-----------------------------|
| Boot image | Keep any explicit `image.project`, `image.name` or `image.family`. A nonempty name takes precedence. An omitted or empty image now selects `debian-cloud/debian-13`. If the old deployment used the Rocky Linux fallback, set `image = { project = "rocky-linux-cloud", family = "rocky-linux-9-optimized-gcp" }`. Check the actual image before changing families. |
| Disks | Keep the VM `name`, `zone`, boot `disk`, and the order, suffixes, sizes, types and `auto_delete` flags in `additional_disks`. A disk named `worker-01-data` can have the state key `"data"`. The boot disk is part of the template and has no separate move. |
| Interfaces | Keep `network_config.subnet`. Rename `subnetwork` to `subnet` in each `additional_network_interfaces` entry, preserving values, interface order and `public_ip` settings. Standalone templates still use `network_interfaces[].subnetwork`. The `v0.35.0` release stores IPv4 access settings in the template. When upgrading from that release to VM-level `access_config` overrides, check the plan for template and VM replacements. |
| Static IPv4 | Match `public_ip.static.name`, the reserved address, project and region. Set `public_ip.network_tier` to the reservation's actual tier. The previous reservation omitted the tier, while the new module sends the interface tier, which defaults to `STANDARD`. Flag any mismatch before applying. |
| Template | The provider changes from `google-beta` to `google`. Check provider mappings, the generated prefix `default-instance-template-` and any labels, which now reach the template. Review template replacements even after the state move. A fixed name can collide when Terraform creates the replacement first. |
| Scheduling and access | Retain `spot`, service account email or creation name, scopes and IAM bindings. Check the planned Spot settings against the old template, including `preemptible`. An explicit `scheduling.provisioning_model` overrides `spot`. Omitting `service_account` now omits the template block. |

### Template provider transition

Inspect the provider recorded for each `google_compute_instance_template.tpl` resource. The old upstream module used `hashicorp/google-beta`. The new module uses `hashicorp/google`. With provider 6.40.0, combining that provider switch and the address rename in one plan can produce `Move Resource State Not Supported`.

* If the template already uses `hashicorp/google`, include its rename in the same review as the other moves.
* If the template still uses `hashicorp/google-beta`, split the upgrade into the two revisions below. Keep the existing provider configurations available during the transition. Affected workspaces must complete the first revision before taking the second.

1. **Change the provider at the existing address.** Select an intermediate revision that uses the stable Google provider while retaining `module.template.google_compute_instance_template.tpl`. If needed, prepare a reviewed intermediate revision of the target module with the resource label and output reference in `vm/instance_template` both set to `tpl`. Include the API, disk and IP moves whose destinations exist in this revision. Omit the template rename. Review the plan for replacements. After the authorized apply, verify the template still has the same ID at `.tpl` and its recorded provider is now `hashicorp/google`.
2. **Rename the resource.** Pin the final revision, retain the earlier moves and add the template block below. If the provider did not change in the first stage, stop and report the remaining mismatch.

### VM state moves

Replace `module.gcp.module.vms["worker"]` with the exact prefix from state. For a direct call, replace that entire prefix with the VM call address, such as `module.vm`. Leave `google_compute_instance_from_template.this`, the VM service account and instance IAM bindings at their existing addresses.

**Instance template.** Add this block for each existing VM after checking the [template provider](#template-provider-transition).

```hcl
moved {
  from = module.gcp.module.vms["worker"].module.template.google_compute_instance_template.tpl
  to   = module.gcp.module.vms["worker"].module.template.google_compute_instance_template.this
}
```

**Additional disks.** Repeat per disk suffix. The resource inside the new module is named `main`.

```hcl
moved {
  from = module.gcp.module.vms["worker"].google_compute_disk.disks["data"]
  to   = module.gcp.module.vms["worker"].module.disks["data"].google_compute_disk.main
}
```

**Static public IPs.** Repeat per VM-owned reservation name. Skip private interfaces, ephemeral IPs and addresses managed elsewhere.

```hcl
moved {
  from = module.gcp.module.vms["worker"].google_compute_address.public_ip["worker-ip"]
  to   = module.gcp.module.vms["worker"].module.public_ip["worker-ip"].google_compute_address.this
}
```

A move preserves the resource binding. Terraform can still propose replacement if template contents or the VM's source template change.

## Standalone disks and templates

The parent maps `disks` and `instance_templates` default to `{}`. Leave them empty for a VM-only upgrade. VM-owned disks and templates belong under the VM prefix above. Adding the same resources to the standalone maps would create a second owner.

For an explicitly requested transfer of an independent resource, match its project, name, location and configuration first. Add a `moved` block using the actual source address and the matching destination below. The following destinations assume the map key `"archive"` or `"worker"`.

| Resource | Parent destination | Direct call example |
|----------|--------------------|---------------------|
| [Zonal disk](../modules/gcp/vm/disk/README.md) | `module.gcp.module.disks["archive"].google_compute_disk.main` | `module.disk.google_compute_disk.main` |
| [Instance template](../modules/gcp/vm/instance_template/README.md) | `module.gcp.module.instance_templates["worker"].google_compute_instance_template.this` | `module.instance_template.google_compute_instance_template.this` |

Standalone templates accept `disks` and `network_interfaces` directly. Update references to use the child module's `this` output or the parent's sensitive `disks` and `instance_templates` maps. Keep sensitive outputs protected.

## Verify and report

1. Submit each revision to the consuming project's normal initialization, validation and full plan workflow. Use the same workspace and inputs as the baseline. Review lockfile changes.
2. Match every pending `from` and `to` pair to a move in the plan. In plan JSON, compare `previous_address` with `address` and inspect `change.actions`. An address-only move should show `["no-op"]`. Include these entries even when the summary shows zero changes.
3. Investigate every unexpected create, delete or replacement. For VM replacements, identify the triggering fields, downtime, boot disk and data disk deletion risk, and whether an ephemeral address could change. Stop on unexplained changes.
4. After an authorized apply, verify that each original ID appears only at its destination and the next plan has no pending moves. Until then, report moves as proposed. Keep the blocks in version control.
5. Report the root, workspace, revisions, configuration edits, proposed and completed moves, plan counts, and any remaining decisions. State explicitly whether the plan ran and whether anything was applied.
