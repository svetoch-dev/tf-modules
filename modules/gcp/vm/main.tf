locals {
  public_ip        = var.network_config.public_ip
  create_static_ip = local.public_ip == null ? false : !local.public_ip.ephemeral
  image_project    = coalesce(var.image.project, "debian-cloud")
  image_name       = coalesce(var.image.name, var.image.family, "debian-13")
}

module "template" {
  source = "./instance_template"

  project_id   = var.project.id
  region       = var.project.region
  name_prefix  = "default-instance-template-"
  machine_type = var.machine_type
  metadata     = var.metadata
  tags         = var.tags
  labels       = var.labels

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

  network_interfaces = [{ subnetwork = var.network_config.subnet }]

  service_account = {
    email  = var.service_account.email != null ? var.service_account.email : module.service_account[0].service_account.email
    scopes = var.service_account.scopes
  }

  scheduling = {
    automatic_restart           = !var.spot
    instance_termination_action = var.spot ? "STOP" : null
    on_host_maintenance         = var.spot ? "TERMINATE" : "MIGRATE"
    preemptible                 = var.spot
    provisioning_model          = var.spot ? "SPOT" : null
  }

  advanced_machine_features    = { enable_nested_virtualization = false }
  confidential_instance_config = { enable_confidential_compute = false }
  network_performance_config   = { total_egress_bandwidth_tier = "DEFAULT" }
}

module "service_account" {
  source          = "../iam/service_account"
  count           = var.service_account.email != null ? 0 : 1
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
  network_interface {
    subnetwork = var.network_config.subnet
    dynamic "access_config" {
      for_each = local.public_ip == null ? {} : { "this" = local.public_ip }
      content {
        nat_ip                 = access_config.value.ephemeral == true ? null : google_compute_address.public_ip[access_config.value.static.name].address
        network_tier           = access_config.value.network_tier
        public_ptr_domain_name = ""
      }
    }
  }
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
