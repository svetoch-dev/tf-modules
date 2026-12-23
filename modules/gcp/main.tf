/* apis */

locals {
  # Resolve names separately so settings can contain values unknown until apply.
  api_keys = try(
    { for service in toset(var.activate_apis) : service => null },
    { for key, api in var.activate_apis : coalesce(try(api.service, null), key) => key }
  )
}

module "enable_apis" {
  source = "./project/api"
  for_each = {
    for service, key in local.api_keys : service => key == null ? null : var.activate_apis[key]
  }

  project_id                 = coalesce(try(each.value.project_id, null), var.project.id)
  service                    = each.key
  disable_on_destroy         = coalesce(try(each.value.disable_on_destroy, null), true)
  disable_dependent_services = coalesce(try(each.value.disable_dependent_services, null), true)
  timeouts                   = try(each.value.timeouts, null)
}


/* network */

module "network" {
  for_each = {
    for network_name, network_obj in var.networks :
    network_name => network_obj
    if network_obj != null
  }
  source = "./network"

  vpc = merge(
    each.value.vpc,
    {
      project_id = var.project.id
    }
  )
  subnets        = each.value.subnets
  routers        = each.value.routers
  ip_addresses   = each.value.ip_addresses
  nat_gws        = each.value.nat_gws
  firewall_rules = each.value.firewall_rules

  depends_on = [module.enable_apis]
}


module "k8s" {
  source = "./k8s"

  for_each = {
    for k8s_name, k8s_obj in var.k8s :
    k8s_name => k8s_obj
    if k8s_obj != null && k8s_obj.enabled
  }
  project_id                                 = var.project.id
  name                                       = try(each.value.name, each.key)
  location                                   = each.value.location
  node_locations                             = try(each.value.node_locations, [])
  network                                    = try(each.value.network, null)
  subnetwork                                 = try(each.value.subnetwork, null)
  min_master_version                         = try(each.value.min_master_version, null)
  description                                = try(each.value.description, null)
  deletion_protection                        = try(each.value.deletion_protection, true)
  resource_labels                            = try(each.value.resource_labels, {})
  networking_mode                            = try(each.value.networking_mode, "VPC_NATIVE")
  remove_default_node_pool                   = try(each.value.remove_default_node_pool, true)
  ip_allocation_policy                       = each.value.ip_allocation_policy
  private_cluster_config                     = try(each.value.private_cluster_config, {})
  master_authorized_networks_config          = try(each.value.master_authorized_networks_config, {})
  release_channel                            = try(each.value.release_channel, "STABLE")
  workload_identity_config_pool              = try(each.value.workload_identity_config_pool, "${var.project.id}.svc.id.goog")
  addons_config                              = try(each.value.addons_config, {})
  logging_config_enable_components           = try(each.value.logging_config_enable_components, [])
  monitoring_config                          = try(each.value.monitoring_config, {})
  maintenance_policy                         = try(each.value.maintenance_policy, null)
  network_policy                             = try(each.value.network_policy, null)
  database_encryption                        = try(each.value.database_encryption, {})
  binary_authorization_evaluation_mode       = try(each.value.binary_authorization_evaluation_mode, "DISABLED")
  cluster_autoscaling                        = try(each.value.cluster_autoscaling, null)
  master_auth_issue_client_certificate       = try(each.value.master_auth_issue_client_certificate, false)
  authenticator_groups_config_security_group = try(each.value.authenticator_groups_config_security_group, null)
  confidential_nodes                         = try(each.value.confidential_nodes, null)
  cost_management_config_enabled             = try(each.value.cost_management_config_enabled, null)
  enable_shielded_nodes                      = try(each.value.enable_shielded_nodes, false)
  enable_tpu                                 = try(each.value.enable_tpu, false)
  initial_node_count                         = try(each.value.initial_node_count, 1)
  vertical_pod_autoscaling_enabled           = try(each.value.vertical_pod_autoscaling_enabled, true)
  default_snat_status_enabled                = try(each.value.default_snat_status_enabled, true)
  dns_config                                 = try(each.value.dns_config, null)
  gateway_api_config_channel                 = try(each.value.gateway_api_config_channel, null)
  identity_service_config_enabled            = try(each.value.identity_service_config_enabled, false)
  control_plane_endpoints_config             = try(each.value.control_plane_endpoints_config, {})
  timeouts                                   = try(each.value.timeouts, {})
  node_pools                                 = each.value.node_pools

  depends_on = [
    module.enable_apis,
    module.network,
    module.iam,
  ]
}

/* identity platform */

module "identity_platform" {
  source = "./identity_platform"
  count  = var.identity_platform == null ? 0 : 1

  project_id                 = var.project.id
  authorized_domains         = var.identity_platform.authorized_domains
  autodelete_anonymous_users = var.identity_platform.autodelete_anonymous_users
  sign_in                    = var.identity_platform.sign_in
  sms_region_config          = var.identity_platform.sms_region_config
  blocking_functions         = var.identity_platform.blocking_functions
  client                     = var.identity_platform.client
  mfa                        = var.identity_platform.mfa
  monitoring                 = var.identity_platform.monitoring
  multi_tenant               = var.identity_platform.multi_tenant
  quota                      = var.identity_platform.quota
  timeouts                   = var.identity_platform.timeouts

  depends_on = [
    module.enable_apis,
  ]
}

/* recaptcha */

module "recaptcha" {
  source = "./recaptcha"
  for_each = {
    for recaptcha_name, recaptcha_obj in var.recaptcha :
    recaptcha_name => recaptcha_obj
    if recaptcha_obj != null
  }
  project_id       = var.project.id
  display_name     = try(each.value.display_name, each.key)
  labels           = try(each.value.labels, {})
  android_settings = try(each.value.android_settings, null)
  ios_settings     = try(each.value.ios_settings, null)
  web_settings     = try(each.value.web_settings, null)
  testing_options  = try(each.value.testing_options, null)
  waf_settings     = try(each.value.waf_settings, null)
  timeouts         = try(each.value.timeouts, null)

  depends_on = [
    module.enable_apis,
  ]
}

/* cloudsql */

module "cloudsql_postgres" {
  source = "./cloudsql/postgresql"
  for_each = {
    for cloudsql_postgres_name, cloudsql_postgres_obj in var.cloudsql_postgres :
    cloudsql_postgres_name => cloudsql_postgres_obj
    if cloudsql_postgres_obj != null
  }
  project_id          = var.project.id
  name                = each.key
  database_version    = each.value.postgresql_version
  zone                = each.value.zone
  disk_size           = each.value.settings.disk_size
  disk_type           = each.value.settings.disk_type
  tier                = each.value.settings.tier
  region              = each.value.region
  availability_type   = each.value.settings.availability_type
  deletion_protection = each.value.deletion_protection
  iam_users           = each.value.iam_users
  user_name           = each.value.user.name
  edition             = try(each.value.edition, "ENTERPRISE")
  enable_default_db   = try(each.value.enable_default_db, false)
  user_labels = merge(
    each.value.user_labels,
    {
      resource_type = "cloudsql_database",
      database_name = each.key,
    },
  )

  insights_config = try(each.value.insights_config, null)

  maintenance_window_day          = each.value.maintenance.window_day
  maintenance_window_hour         = each.value.maintenance.window_hour
  maintenance_window_update_track = each.value.maintenance.window_update_track

  backup_configuration = each.value.backup_configuration

  database_flags = each.value.database_flags

  ip_configuration = {
    ipv4_enabled        = true
    private_network     = each.value.network.network_id
    require_ssl         = false
    authorized_networks = each.value.network.authorized_networks
    allocated_ip_range  = each.value.network.allocated_ip_range
  }
  depends_on = [
    module.enable_apis,
    module.network
  ]
}


/* GCS */

module "gcs" {
  source = "./gcs"
  for_each = {
    for gcs_name, gcs_obj in var.gcs :
    gcs_name => gcs_obj
    if gcs_obj != null
  }
  name               = try(each.value.name, each.key)
  location           = each.value.location
  bucket_policy_only = try(each.value.bucket_policy_only, false)
  storage_class      = try(each.value.storage_class, "STANDARD")
  iam_roles = [
    {
      role    = "roles/storage.objectAdmin"
      members = try(each.value.admins, [])
    },
    {
      role    = "roles/storage.objectCreator"
      members = try(each.value.creators, [])
    },
    {
      role    = "roles/storage.objectViewer"
      members = try(each.value.viewers, [])
    },
    {
      role    = "roles/storage.objectUser"
      members = try(each.value.users, [])
    }
  ]
  force_destroy        = try(each.value.force_destroy, false)
  soft_delete_duration = try(each.value.soft_delete_duration, 604800)
  versioning           = try(each.value.versioning, false)
  lifecycle_rules      = try(each.value.lifecycle_rules, [])
  cors                 = try(each.value.cors, [])
  logging              = try(each.value.logging, null)
  website              = try(each.value.website, null)
  pubsub_notifications = try(each.value.pubsub_notifications, {})
  labels = try(
    each.value.labels,
    {
      resource_type = "gcs_bucket",
      bucket_name   = try(each.value.name, each.key),
      name          = try(each.value.name, each.key),
    }
  )
  depends_on = [
    module.enable_apis,
    module.iam,
  ]
}

/* gar */

locals {
  gar_cleanup_defaults = {
    for name, repo in var.gars : name => {
      delete-old = {
        action = "DELETE"
        condition = {
          older_than = "30d"
        }
      }
      keep-recent = {
        action = "KEEP"
        most_recent_versions = {
          keep_count = 10
        }
      }
    }
    if(
      repo != null &&
      try(repo.format, "DOCKER") == "DOCKER" &&
      try(repo.mode, "STANDARD_REPOSITORY") == "STANDARD_REPOSITORY"
    )
  }
}

module "gars" {
  source = "./gar"
  for_each = {
    for gar_name, gar_obj in var.gars :
    gar_name => gar_obj
    if gar_obj != null
  }
  repository_id          = each.key
  location               = each.value.location
  description            = try(each.value.description, "")
  format                 = try(each.value.format, "DOCKER")
  mode                   = try(each.value.mode, "STANDARD_REPOSITORY")
  readers                = try(each.value.readers, [])
  writers                = try(each.value.writers, [])
  virtual_repository     = try(each.value.virtual_repository, null)
  remote_repository      = try(each.value.remote_repository, null)
  cleanup_policies       = try(each.value.cleanup_policies, local.gar_cleanup_defaults[each.key], {})
  cleanup_policy_dry_run = try(each.value.cleanup_policy_dry_run, false)
  depends_on = [
    module.enable_apis,
    module.iam,
  ]
}

/* IAM */

module "iam" {
  source           = "./iam"
  custom_roles     = var.iam.custom_roles
  service_accounts = var.iam.service_accounts
  roles            = var.iam.roles
  project_id       = var.project.id
  depends_on = [
    module.enable_apis,
  ]
}

/* dns */

module "dns" {
  source = "./dns"
  for_each = {
    for dns_zone_name, dns_zone_obj in var.dns_zones :
    dns_zone_name => dns_zone_obj
    if dns_zone_obj != null
  }
  zone    = each.value.zone
  records = each.value.records
  depends_on = [
    module.enable_apis,
  ]
}


/* Memorystore */

module "redis" {
  source = "./memorystore_redis"
  for_each = {
    for redis_instance_name, redis_instance_obj in var.redis_instances :
    redis_instance_name => redis_instance_obj
    if redis_instance_obj != null
  }
  name                    = each.value.name
  memory_size_gb          = each.value.memory_size_gb
  project_id              = try(each.value.project_id, null)
  region                  = try(each.value.region, null)
  location_id             = try(each.value.location_id, null)
  alternative_location_id = try(each.value.alternative_location_id, null)
  display_name            = try(each.value.display_name, null)
  tier                    = each.value.tier
  redis_version           = each.value.redis_version
  redis_configs           = try(each.value.redis_configs, null)
  auth_enabled            = try(each.value.auth_enabled, false)
  auth_network            = each.value.auth_network
  authorized_network      = try(each.value.authorized_network, null)
  connect_mode            = try(each.value.connect_mode, null)
  reserved_ip_range       = try(each.value.reserved_ip_range, null)
  secondary_ip_range      = try(each.value.secondary_ip_range, null)
  transit_encryption_mode = try(each.value.transit_encryption_mode, null)
  customer_managed_key    = try(each.value.customer_managed_key, null)
  read_replicas_mode      = try(each.value.read_replicas_mode, null)
  replica_count           = try(each.value.replica_count, null)
  labels                  = try(each.value.labels, {})
  maintenance_version     = try(each.value.maintenance_version, null)
  maintenance_policy      = try(each.value.maintenance_policy, null)
  persistence_config      = try(each.value.persistence_config, null)
  timeouts                = try(each.value.timeouts, null)

  depends_on = [
    module.enable_apis,
  ]
}

/* cloudrun */

module "cloudrun_services" {
  source = "./cloudrun_service"
  for_each = {
    for cloudrun_services_name, cloudrun_services_obj in var.cloudrun_services :
    cloudrun_services_name => cloudrun_services_obj
    if cloudrun_services_obj != null
  }
  name       = each.value.name
  project_id = var.project.id
  location   = each.value.location
  labels = try(
    each.value.labels,
    null
  )
  request_timeout       = try(each.value.request_timeout, "300s")
  max_instance_requests = try(each.value.max_instance_requests, 80)
  deletion_protection   = try(each.value.deletion_protection, true)
  execution_environment = try(
    each.value.execution_environment,
    "EXECUTION_ENVIRONMENT_GEN2"
  )

  ingress = try(each.value.ingress, "INGRESS_TRAFFIC_ALL")
  members = try(
    each.value.members,
    [
      "allUsers"
    ]
  )
  neg_enabled     = try(each.value.neg_enabled, false)
  container       = each.value.container
  scaling         = each.value.scaling
  service_account = each.value.service_account
  vpc_access      = try(each.value.vpc_access, null)
  volumes         = try(each.value.volumes, {})
  domains         = try(each.value.domains, {})

  depends_on = [
    module.enable_apis,
    module.iam,
  ]
}

module "cloudrun_jobs" {
  source = "./cloudrun_job"
  for_each = {
    for cloudrun_jobs_name, cloudrun_jobs_obj in var.cloudrun_jobs :
    cloudrun_jobs_name => cloudrun_jobs_obj
    if cloudrun_jobs_obj != null
  }
  name        = each.value.name
  project_id  = var.project.id
  location    = each.value.location
  parallelism = try(each.value.parallelism, 1)
  timeout     = try(each.value.timeout, null)
  max_retries = try(each.value.max_retries, 3)
  labels = try(
    each.value.labels,
    null
  )
  execution_environment = try(
    each.value.execution_environment,
    "EXECUTION_ENVIRONMENT_GEN2"
  )

  containers      = each.value.containers
  service_account = each.value.service_account
  vpc_access      = try(each.value.vpc_access, null)
  volumes         = try(each.value.volumes, {})

  depends_on = [
    module.enable_apis,
    module.iam,
  ]
}

/* albs */

module "application_lbs" {
  source = "./application_loadbalancer"
  for_each = {
    for application_lb_name, application_lb_obj in var.application_lbs :
    application_lb_name => application_lb_obj
    if application_lb_obj != null
  }
  name         = each.value.name
  backends     = each.value.backends
  http_target  = each.value.http_target
  https_target = each.value.https_target
}

/* kms */

module "kms" {
  source = "./kms"
  for_each = {
    for kms_key_ring_name, kms_key_ring_obj in var.kms_key_rings :
    kms_key_ring_name => kms_key_ring_obj
    if kms_key_ring_obj != null
  }
  key_ring = {
    name     = each.value.name
    location = try(each.value.location, var.project.region)
  }
  keys = each.value.keys

  depends_on = [
    module.iam,
  ]
}

/* cloud tasks */

module "cloud_tasks" {
  source = "./cloud_task"
  for_each = {
    for cloud_task_name, cloud_task_obj in var.cloud_tasks :
    cloud_task_name => cloud_task_obj
    if cloud_task_obj != null
  }
  name          = each.value.name
  location      = each.value.location
  rate_limits   = each.value.rate_limits
  retry_configs = each.value.retry_configs
  iam_bindings  = try(each.value.iam_bindings, {})
  logging = try(each.value.logging,
    {
      enabled = false
    }
  )
}

/* cloud scheduler */

module "cloud_schedules" {
  source = "./cloud_scheduler"
  for_each = {
    for cloud_schedule_name, cloud_schedule_obj in var.cloud_schedules :
    cloud_schedule_name => cloud_schedule_obj
    if cloud_schedule_obj != null
  }
  name             = each.value.name
  schedule         = each.value.schedule
  description      = try(each.value.description, "")
  timezone         = try(each.value.timezone, "Etc/UTC")
  paused           = try(each.value.paused, false)
  attempt_deadline = try(each.value.attempt_deadline, null)
  retry_configs    = try(each.value.retry_configs, null)
  location         = try(each.value.location, null)
  http_target      = each.value.http_target
}

/* firestore */

module "firestores" {
  source = "./firestore"
  for_each = {
    for firestore_name, firestore_obj in var.firestores :
    firestore_name => firestore_obj
    if firestore_obj != null
  }
  db                 = each.value.db
  firestore_indecies = try(each.value.firestore_indecies, {})
}

/* disks */

module "disks" {
  source   = "./vm/disk"
  for_each = { for key, disk in var.disks : key => disk if disk != null }

  name                                  = try(each.value.name, each.key)
  project_id                            = var.project.id
  zone                                  = try(each.value.zone, null)
  description                           = try(each.value.description, null)
  type                                  = try(each.value.type, null)
  size                                  = try(each.value.size, null)
  labels                                = try(each.value.labels, null)
  access_mode                           = try(each.value.access_mode, null)
  architecture                          = try(each.value.architecture, null)
  physical_block_size_bytes             = try(each.value.physical_block_size_bytes, null)
  provisioned_iops                      = try(each.value.provisioned_iops, null)
  provisioned_throughput                = try(each.value.provisioned_throughput, null)
  storage_pool                          = try(each.value.storage_pool, null)
  licenses                              = try(each.value.licenses, null)
  image                                 = try(each.value.image, null)
  snapshot                              = try(each.value.snapshot, null)
  source_disk                           = try(each.value.source_disk, null)
  source_instant_snapshot               = try(each.value.source_instant_snapshot, null)
  source_storage_object                 = try(each.value.source_storage_object, null)
  enable_confidential_compute           = try(each.value.enable_confidential_compute, null)
  create_snapshot_before_destroy        = try(each.value.create_snapshot_before_destroy, null)
  create_snapshot_before_destroy_prefix = try(each.value.create_snapshot_before_destroy_prefix, null)
  async_primary_disk                    = try(each.value.async_primary_disk, null)
  disk_encryption_key                   = try(each.value.disk_encryption_key, null)
  source_image_encryption_key           = try(each.value.source_image_encryption_key, null)
  source_snapshot_encryption_key        = try(each.value.source_snapshot_encryption_key, null)
  guest_os_features                     = try(each.value.guest_os_features, null)
  params                                = try(each.value.params, null)
  timeouts                              = try(each.value.timeouts, null)

  depends_on = [module.enable_apis]
}

/* instance templates */

module "instance_templates" {
  source   = "./vm/instance_template"
  for_each = { for key, template in var.instance_templates : key => template if template != null }

  project_id                   = var.project.id
  name                         = try(each.value.name, null)
  name_prefix                  = try(each.value.name_prefix, try(each.value.name, null) == null ? "${each.key}-" : null)
  region                       = try(each.value.region, var.project.region)
  description                  = try(each.value.description, null)
  instance_description         = try(each.value.instance_description, null)
  machine_type                 = each.value.machine_type
  min_cpu_platform             = try(each.value.min_cpu_platform, null)
  can_ip_forward               = try(each.value.can_ip_forward, null)
  key_revocation_action_type   = try(each.value.key_revocation_action_type, null)
  labels                       = try(each.value.labels, null)
  metadata                     = try(each.value.metadata, null)
  metadata_startup_script      = try(each.value.metadata_startup_script, null)
  resource_manager_tags        = try(each.value.resource_manager_tags, null)
  resource_policies            = try(each.value.resource_policies, null)
  tags                         = try(each.value.tags, null)
  disks                        = each.value.disks
  network_interfaces           = try(each.value.network_interfaces, null)
  service_account              = try(each.value.service_account, null)
  scheduling                   = try(each.value.scheduling, null)
  advanced_machine_features    = try(each.value.advanced_machine_features, null)
  confidential_instance_config = try(each.value.confidential_instance_config, null)
  guest_accelerators           = try(each.value.guest_accelerators, null)
  network_performance_config   = try(each.value.network_performance_config, null)
  reservation_affinity         = try(each.value.reservation_affinity, null)
  shielded_instance_config     = try(each.value.shielded_instance_config, null)
  timeouts                     = try(each.value.timeouts, null)

  depends_on = [module.enable_apis]
}

/* vms */

module "vms" {
  source       = "./vm"
  for_each     = var.vms
  project      = var.project
  name         = each.value.name
  machine_type = each.value.machine_type
  spot         = try(each.value.spot, false)
  disk = try(
    each.value.disk,
    {
      size_gb = 10,
      type    = "pd-balanced"
    }
  )
  network_config                = each.value.network_config
  additional_network_interfaces = try(each.value.additional_network_interfaces, [])
  zone                          = each.value.zone
  image                         = try(each.value.image, null)
  metadata = try(
    each.value.metadata, {}
  )
  service_account  = try(each.value.service_account, null)
  tags             = try(each.value.tags, [])
  labels           = try(each.value.labels, {})
  iam_roles        = try(each.value.iam_roles, [])
  additional_disks = try(each.value.additional_disks, [])

  template_name                = try(each.value.template_name, null)
  name_prefix                  = try(each.value.name_prefix, null)
  project_id                   = try(each.value.project_id, null)
  region                       = try(each.value.region, null)
  description                  = try(each.value.description, null)
  instance_description         = try(each.value.instance_description, null)
  min_cpu_platform             = try(each.value.min_cpu_platform, null)
  can_ip_forward               = try(each.value.can_ip_forward, null)
  key_revocation_action_type   = try(each.value.key_revocation_action_type, null)
  metadata_startup_script      = try(each.value.metadata_startup_script, null)
  resource_manager_tags        = try(each.value.resource_manager_tags, null)
  resource_policies            = try(each.value.resource_policies, null)
  scheduling                   = try(each.value.scheduling, null)
  advanced_machine_features    = try(each.value.advanced_machine_features, null)
  confidential_instance_config = try(each.value.confidential_instance_config, null)
  guest_accelerators           = try(each.value.guest_accelerators, null)
  network_performance_config   = try(each.value.network_performance_config, null)
  reservation_affinity         = try(each.value.reservation_affinity, null)
  shielded_instance_config     = try(each.value.shielded_instance_config, null)
  timeouts                     = try(each.value.timeouts, null)

  depends_on = [module.enable_apis]
}

/* pubsub */

module "pubsub" {
  source = "./pubsub"
  for_each = {
    for pubsub_name, pubsub_obj in var.pubsubs :
    pubsub_name => pubsub_obj
    if pubsub_obj != null
  }
  name                       = each.key
  message_retention_duration = try(each.value.message_retention_duration, "")
  regions                    = try(each.value.regions, [])
  publishers                 = try(each.value.publishers, [])
  subscribers                = try(each.value.subscribers, [])
  editors                    = try(each.value.editors, [])
  admins                     = try(each.value.admins, [])
  viewers                    = try(each.value.viewers, [])
  subscriptions              = try(each.value.subscriptions, {})
  depends_on = [
    module.enable_apis,
    module.iam,
  ]
}

/* monoitoring */

module "monitoring" {
  source                = "./monitoring"
  log_metrics           = try(var.monitoring.log_metrics, [])
  dashboards            = try(var.monitoring.dashboards, [])
  notification_channels = try(var.monitoring.notification_channels, [])
  alert_policies        = try(var.monitoring.alert_policies, [])
}

/* logging */

module "logging" {
  source     = "./logging"
  project_id = try(var.logging.project_id, var.project.id)
  log_bucket = try(var.logging.log_bucket, {})
  log_router = try(var.logging.log_router, {})
  log_audit  = try(var.logging.log_audit, {})
  depends_on = [
    module.gcs,
    module.pubsub,
  ]
}

/* allydb */
module "alloydbs" {
  source = "./alloydb"
  for_each = {
    for alloydb_name, alloydb_obj in var.alloydbs :
    alloydb_name => alloydb_obj
    if alloydb_obj != null
  }
  name                             = each.value.name
  region                           = each.value.region
  database_version                 = each.value.database_version
  initial_user                     = try(each.value.initial_user, null)
  cluster_type                     = try(each.value.cluster_type, "PRIMARY")
  project_id                       = try(each.value.project_id, var.project.id)
  subscription_type                = try(each.value.subscription_type, "STANDARD")
  deletion_policy                  = try(each.value.deletion_policy, "DEFAULT")
  labels                           = try(each.value.labels, {})
  annotations                      = try(each.value.annotations, {})
  encryption_config                = try(each.value.encryption_config, null)
  network_config                   = try(each.value.network_config, null)
  restore_continuous_backup_source = try(each.value.restore_continuous_backup_source, null)
  continuous_backup_config         = try(each.value.continuous_backup_config, null)
  instances                        = try(each.value.instances, {})
  users                            = try(each.value.users, {})
}
