resource "google_compute_instance_template" "this" {
  name                       = var.name
  name_prefix                = var.name_prefix
  project                    = var.project_id
  region                     = var.region
  description                = var.description
  instance_description       = var.instance_description
  machine_type               = var.machine_type
  min_cpu_platform           = var.min_cpu_platform
  can_ip_forward             = var.can_ip_forward
  key_revocation_action_type = var.key_revocation_action_type
  labels                     = var.labels
  metadata                   = var.metadata
  metadata_startup_script    = var.metadata_startup_script
  resource_manager_tags      = var.resource_manager_tags
  resource_policies          = var.resource_policies
  tags                       = var.tags

  dynamic "disk" {
    for_each = var.disks
    content {
      architecture           = disk.value.architecture
      auto_delete            = disk.value.auto_delete
      boot                   = disk.value.boot
      device_name            = disk.value.device_name
      disk_name              = disk.value.disk_name
      disk_size_gb           = disk.value.disk_size_gb
      disk_type              = disk.value.disk_type
      guest_os_features      = disk.value.guest_os_features
      interface              = disk.value.interface
      labels                 = disk.value.labels
      mode                   = disk.value.mode
      provisioned_iops       = disk.value.provisioned_iops
      provisioned_throughput = disk.value.provisioned_throughput
      resource_manager_tags  = disk.value.resource_manager_tags
      resource_policies      = disk.value.resource_policies
      source                 = disk.value.source
      source_image           = disk.value.source_image
      source_snapshot        = disk.value.source_snapshot
      type                   = disk.value.type

      dynamic "disk_encryption_key" {
        for_each = disk.value.disk_encryption_key != null ? [disk.value.disk_encryption_key] : []
        content {
          kms_key_self_link       = disk_encryption_key.value.kms_key_self_link
          kms_key_service_account = disk_encryption_key.value.kms_key_service_account
        }
      }

      dynamic "source_image_encryption_key" {
        for_each = disk.value.source_image_encryption_key != null ? [disk.value.source_image_encryption_key] : []
        content {
          kms_key_self_link       = source_image_encryption_key.value.kms_key_self_link
          kms_key_service_account = source_image_encryption_key.value.kms_key_service_account
          raw_key                 = source_image_encryption_key.value.raw_key
          rsa_encrypted_key       = source_image_encryption_key.value.rsa_encrypted_key
        }
      }

      dynamic "source_snapshot_encryption_key" {
        for_each = disk.value.source_snapshot_encryption_key != null ? [disk.value.source_snapshot_encryption_key] : []
        content {
          kms_key_self_link       = source_snapshot_encryption_key.value.kms_key_self_link
          kms_key_service_account = source_snapshot_encryption_key.value.kms_key_service_account
          raw_key                 = source_snapshot_encryption_key.value.raw_key
          rsa_encrypted_key       = source_snapshot_encryption_key.value.rsa_encrypted_key
        }
      }
    }
  }

  dynamic "network_interface" {
    for_each = var.network_interfaces
    content {
      internal_ipv6_prefix_length = network_interface.value.internal_ipv6_prefix_length
      ipv6_address                = network_interface.value.ipv6_address
      network                     = network_interface.value.network
      network_ip                  = network_interface.value.network_ip
      nic_type                    = network_interface.value.nic_type
      queue_count                 = network_interface.value.queue_count
      stack_type                  = network_interface.value.stack_type
      subnetwork                  = network_interface.value.subnetwork
      subnetwork_project          = network_interface.value.subnetwork_project

      dynamic "access_config" {
        for_each = network_interface.value.access_config
        content {
          nat_ip       = access_config.value.nat_ip
          network_tier = access_config.value.network_tier
        }
      }

      dynamic "alias_ip_range" {
        for_each = network_interface.value.alias_ip_range
        content {
          ip_cidr_range         = alias_ip_range.value.ip_cidr_range
          subnetwork_range_name = alias_ip_range.value.subnetwork_range_name
        }
      }

      dynamic "ipv6_access_config" {
        for_each = network_interface.value.ipv6_access_config
        content {
          network_tier = ipv6_access_config.value.network_tier
        }
      }
    }
  }

  dynamic "service_account" {
    for_each = var.service_account != null ? [var.service_account] : []
    content {
      email  = service_account.value.email
      scopes = service_account.value.scopes
    }
  }

  dynamic "scheduling" {
    for_each = var.scheduling != null ? [var.scheduling] : []
    content {
      automatic_restart           = scheduling.value.automatic_restart
      availability_domain         = scheduling.value.availability_domain
      instance_termination_action = scheduling.value.instance_termination_action
      min_node_cpus               = scheduling.value.min_node_cpus
      on_host_maintenance         = scheduling.value.on_host_maintenance
      preemptible                 = scheduling.value.preemptible
      provisioning_model          = scheduling.value.provisioning_model
      termination_time            = scheduling.value.termination_time

      dynamic "local_ssd_recovery_timeout" {
        for_each = scheduling.value.local_ssd_recovery_timeout
        content {
          nanos   = local_ssd_recovery_timeout.value.nanos
          seconds = local_ssd_recovery_timeout.value.seconds
        }
      }

      dynamic "max_run_duration" {
        for_each = scheduling.value.max_run_duration != null ? [scheduling.value.max_run_duration] : []
        content {
          nanos   = max_run_duration.value.nanos
          seconds = max_run_duration.value.seconds
        }
      }

      dynamic "node_affinities" {
        for_each = scheduling.value.node_affinities
        content {
          key      = node_affinities.value.key
          operator = node_affinities.value.operator
          values   = node_affinities.value.values
        }
      }

      dynamic "on_instance_stop_action" {
        for_each = scheduling.value.on_instance_stop_action != null ? [scheduling.value.on_instance_stop_action] : []
        content {
          discard_local_ssd = on_instance_stop_action.value.discard_local_ssd
        }
      }
    }
  }

  dynamic "advanced_machine_features" {
    for_each = var.advanced_machine_features != null ? [var.advanced_machine_features] : []
    content {
      enable_nested_virtualization = advanced_machine_features.value.enable_nested_virtualization
      enable_uefi_networking       = advanced_machine_features.value.enable_uefi_networking
      performance_monitoring_unit  = advanced_machine_features.value.performance_monitoring_unit
      threads_per_core             = advanced_machine_features.value.threads_per_core
      turbo_mode                   = advanced_machine_features.value.turbo_mode
      visible_core_count           = advanced_machine_features.value.visible_core_count
    }
  }

  dynamic "confidential_instance_config" {
    for_each = var.confidential_instance_config != null ? [var.confidential_instance_config] : []
    content {
      confidential_instance_type  = confidential_instance_config.value.confidential_instance_type
      enable_confidential_compute = confidential_instance_config.value.enable_confidential_compute
    }
  }

  dynamic "guest_accelerator" {
    for_each = var.guest_accelerators
    content {
      count = guest_accelerator.value.count
      type  = guest_accelerator.value.type
    }
  }

  dynamic "network_performance_config" {
    for_each = var.network_performance_config != null ? [var.network_performance_config] : []
    content {
      total_egress_bandwidth_tier = network_performance_config.value.total_egress_bandwidth_tier
    }
  }

  dynamic "reservation_affinity" {
    for_each = var.reservation_affinity != null ? [var.reservation_affinity] : []
    content {
      type = reservation_affinity.value.type

      dynamic "specific_reservation" {
        for_each = reservation_affinity.value.specific_reservation != null ? [reservation_affinity.value.specific_reservation] : []
        content {
          key    = specific_reservation.value.key
          values = specific_reservation.value.values
        }
      }
    }
  }

  dynamic "shielded_instance_config" {
    for_each = var.shielded_instance_config != null ? [var.shielded_instance_config] : []
    content {
      enable_integrity_monitoring = shielded_instance_config.value.enable_integrity_monitoring
      enable_secure_boot          = shielded_instance_config.value.enable_secure_boot
      enable_vtpm                 = shielded_instance_config.value.enable_vtpm
    }
  }

  dynamic "timeouts" {
    for_each = var.timeouts != null ? [var.timeouts] : []
    content {
      create = timeouts.value.create
      delete = timeouts.value.delete
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}
