locals {
  public_ip        = var.network_config.public_ip
  create_static_ip = local.public_ip == null ? false : !local.public_ip.ephemeral
  primary_access_config = [
    for ip in local.public_ip[*] : {
      nat_ip       = ip.ephemeral ? null : google_compute_address.public_ip[ip.static.name].address
      network_tier = ip.network_tier
    }
  ]

  create_service_account = var.service_account == null ? false : var.service_account.name != null && var.service_account.email == null

  image_project = coalesce(var.image.project, "debian-cloud")
  image_name    = coalesce(var.image.name, var.image.family, "debian-13")

  spot        = var.scheduling.provisioning_model == null ? var.spot : var.scheduling.provisioning_model == "SPOT"
  preemptible = coalesce(var.scheduling.preemptible, local.spot)
}

module "template" {
  source = "./instance_template"

  project_id                   = coalesce(var.project_id, var.project.id)
  region                       = coalesce(var.region, var.project.region)
  name                         = var.template_name
  name_prefix                  = var.template_name == null ? coalesce(var.name_prefix, "default-instance-template-") : var.name_prefix
  description                  = var.description
  instance_description         = var.instance_description
  machine_type                 = var.machine_type
  min_cpu_platform             = var.min_cpu_platform
  can_ip_forward               = var.can_ip_forward
  key_revocation_action_type   = var.key_revocation_action_type
  metadata                     = var.metadata
  metadata_startup_script      = var.metadata_startup_script
  tags                         = var.tags
  labels                       = var.labels
  resource_manager_tags        = var.resource_manager_tags
  resource_policies            = var.resource_policies
  advanced_machine_features    = var.advanced_machine_features
  confidential_instance_config = var.confidential_instance_config
  guest_accelerators           = var.guest_accelerators
  network_performance_config   = var.network_performance_config
  reservation_affinity         = var.reservation_affinity
  shielded_instance_config     = var.shielded_instance_config
  timeouts                     = var.timeouts

  disks = concat(
    [
      {
        boot         = true
        auto_delete  = true
        source_image = "${local.image_project}/${local.image_name}"
        disk_size_gb = var.disk.size_gb
        disk_type    = var.disk.type
        type         = "PERSISTENT"
      }
    ],
    [
      for disk in var.additional_disks : {
        source      = module.disks[disk.name].name
        auto_delete = disk.auto_delete
        type        = "PERSISTENT"
      }
    ]
  )

  network_interfaces = concat(
    [
      {
        subnetwork    = var.network_config.subnet
        access_config = local.primary_access_config
      }
    ],
    var.additional_network_interfaces
  )

  service_account = var.service_account == null ? null : {
    email  = local.create_service_account ? module.service_account[0].service_account.email : var.service_account.email
    scopes = var.service_account.scopes
  }

  scheduling = merge(var.scheduling, {
    automatic_restart           = coalesce(var.scheduling.automatic_restart, !local.spot)
    instance_termination_action = local.spot ? coalesce(var.scheduling.instance_termination_action, "STOP") : var.scheduling.instance_termination_action
    on_host_maintenance         = coalesce(var.scheduling.on_host_maintenance, local.spot ? "TERMINATE" : "MIGRATE")
    provisioning_model          = local.spot ? "SPOT" : var.scheduling.provisioning_model
  })
}

module "service_account" {
  source          = "../iam/service_account"
  count           = local.create_service_account ? 1 : 0
  name            = var.service_account.name
  project_id      = var.project.id
  description     = var.service_account.description
  roles           = var.service_account.roles
  sa_iam_bindings = var.service_account.sa_iam_bindings
  generate_key    = false
}

resource "google_compute_instance_from_template" "this" {
  name                     = var.name
  zone                     = var.zone
  source_instance_template = nonsensitive(module.template.this.self_link)
}

resource "google_compute_address" "public_ip" {
  for_each = local.create_static_ip == false ? {} : {
    "${local.public_ip.static.name}" = local.public_ip.static
  }
  name        = each.value.name
  region      = replace(var.zone, "/-[a-z]$/", "")
  description = each.value.description
}

resource "google_compute_instance_iam_binding" "this" {
  for_each = {
    for iam_role_obj in var.iam_roles :
    iam_role_obj.role => iam_role_obj
  }
  instance_name = google_compute_instance_from_template.this.name
  role          = each.value.role
  members       = each.value.members
}

module "disks" {
  source   = "./disk"
  for_each = { for disk in var.additional_disks : disk.name => disk }

  name                                  = "${var.name}-${each.key}"
  project_id                            = var.project.id
  zone                                  = var.zone
  description                           = each.value.description
  type                                  = each.value.type
  size                                  = each.value.size
  labels                                = each.value.labels
  access_mode                           = each.value.access_mode
  architecture                          = each.value.architecture
  physical_block_size_bytes             = each.value.physical_block_size_bytes
  provisioned_iops                      = each.value.provisioned_iops
  provisioned_throughput                = each.value.provisioned_throughput
  storage_pool                          = each.value.storage_pool
  licenses                              = each.value.licenses
  image                                 = each.value.image
  snapshot                              = each.value.snapshot
  source_disk                           = each.value.source_disk
  source_instant_snapshot               = each.value.source_instant_snapshot
  source_storage_object                 = each.value.source_storage_object
  enable_confidential_compute           = each.value.enable_confidential_compute
  create_snapshot_before_destroy        = each.value.create_snapshot_before_destroy
  create_snapshot_before_destroy_prefix = each.value.create_snapshot_before_destroy_prefix
  async_primary_disk                    = each.value.async_primary_disk
  disk_encryption_key                   = each.value.disk_encryption_key
  source_image_encryption_key           = each.value.source_image_encryption_key
  source_snapshot_encryption_key        = each.value.source_snapshot_encryption_key
  guest_os_features                     = each.value.guest_os_features
  params                                = each.value.params
  timeouts                              = each.value.timeouts
}
