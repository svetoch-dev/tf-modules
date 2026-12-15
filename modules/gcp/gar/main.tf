locals {
  endpoint = lookup(
    {
      DOCKER  = "${var.location}-docker.pkg.dev/${var.repository_id}"
      MAVEN   = "${var.location}-maven.pkg.dev/${var.repository_id}"
      NPM     = "${var.location}-npm.pkg.dev/${var.repository_id}"
      PYTHON  = "${var.location}-python.pkg.dev/${var.repository_id}"
      APT     = "${var.location}-apt.pkg.dev/${var.repository_id}"
      YUM     = "${var.location}-yum.pkg.dev/${var.repository_id}"
      GO      = "${var.location}-go.pkg.dev/${var.repository_id}"
      GENERIC = "${var.location}-generic.pkg.dev/${var.repository_id}"
    },
    var.format
  )
}


resource "google_artifact_registry_repository" "registry" {
  description            = var.description
  mode                   = var.mode
  location               = var.location
  format                 = var.format
  repository_id          = var.repository_id
  cleanup_policy_dry_run = var.cleanup_policy_dry_run

  dynamic "cleanup_policies" {
    for_each = var.cleanup_policies
    content {
      id     = cleanup_policies.key
      action = cleanup_policies.value.action

      dynamic "condition" {
        for_each = cleanup_policies.value.condition[*]
        content {
          tag_state             = condition.value.tag_state
          tag_prefixes          = condition.value.tag_prefixes
          version_name_prefixes = condition.value.version_name_prefixes
          package_name_prefixes = condition.value.package_name_prefixes
          older_than            = condition.value.older_than
          newer_than            = condition.value.newer_than
        }
      }

      dynamic "most_recent_versions" {
        for_each = cleanup_policies.value.most_recent_versions[*]
        content {
          package_name_prefixes = most_recent_versions.value.package_name_prefixes
          keep_count            = most_recent_versions.value.keep_count
        }
      }
    }
  }

  dynamic "remote_repository_config" {
    for_each = var.remote_repository[*]
    content {
      description = remote_repository_config.value.description
      dynamic "docker_repository" {
        for_each = remote_repository_config.value.docker_repository[*]
        content {
          public_repository = docker_repository.value.public_repository
        }
      }
      dynamic "apt_repository" {
        for_each = remote_repository_config.value.apt_repository[*]
        content {
          public_repository {
            repository_base = apt_repository.value.repository_base
            repository_path = apt_repository.value.repository_path
          }
        }
      }
      dynamic "yum_repository" {
        for_each = remote_repository_config.value.yum_repository[*]
        content {
          public_repository {
            repository_base = yum_repository.value.repository_base
            repository_path = yum_repository.value.repository_path
          }
        }
      }
    }
  }
  dynamic "virtual_repository_config" {
    for_each = var.virtual_repository[*]
    content {
      dynamic "upstream_policies" {
        for_each = virtual_repository_config.value.upstream_repositories
        content {
          id         = upstream_policies.key
          repository = upstream_policies.value.repository
          priority   = upstream_policies.value.priority
        }
      }
    }
  }
}

resource "google_artifact_registry_repository_iam_binding" "readers" {
  count      = length(var.readers) > 0 ? 1 : 0
  location   = var.location
  repository = google_artifact_registry_repository.registry.name
  role       = "roles/artifactregistry.reader"
  members    = var.readers
  depends_on = [google_artifact_registry_repository.registry]
}

resource "google_artifact_registry_repository_iam_binding" "writers" {
  count      = length(var.writers) > 0 ? 1 : 0
  location   = var.location
  repository = google_artifact_registry_repository.registry.name
  role       = "roles/artifactregistry.writer"
  members    = var.writers
  depends_on = [google_artifact_registry_repository.registry]
}
