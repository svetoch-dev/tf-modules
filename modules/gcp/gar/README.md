# Google Artifact Registry Module

Creates a `google_artifact_registry_repository` with optional repository IAM bindings for readers and writers. Supports standard, remote, and virtual Artifact Registry repositories.

## Usage

```hcl
module "gar" {
  source = "git::https://github.com/svetoch-dev/tf-modules.git//modules/gcp/gar?ref=master"

  repository_id = "example-registry"
  location      = "europe-west1"
  description   = "Container images"
  format        = "DOCKER"
  mode          = "STANDARD_REPOSITORY"

  readers = [
    "serviceAccount:k8s-nodes@example-project.iam.gserviceaccount.com",
  ]

  writers = [
    "serviceAccount:runner-app@example-project.iam.gserviceaccount.com",
  ]
}
```

### Remote Repository

```hcl
module "docker_hub_cache" {
  source = "git::https://github.com/svetoch-dev/tf-modules.git//modules/gcp/gar?ref=master"

  repository_id = "docker-hub-cache"
  location      = "europe-west1"
  description   = "Docker Hub remote cache"
  format        = "DOCKER"
  mode          = "REMOTE_REPOSITORY"

  remote_repository = {
    description = "Docker Hub"
    docker_repository = {
      public_repository = "DOCKER_HUB"
    }
  }
}
```

### Virtual Repository

```hcl
module "virtual_registry" {
  source = "git::https://github.com/svetoch-dev/tf-modules.git//modules/gcp/gar?ref=master"

  repository_id = "virtual-registry"
  location      = "europe-west1"
  description   = "Virtual container registry"
  format        = "DOCKER"
  mode          = "VIRTUAL_REPOSITORY"

  virtual_repository = {
    upstream_repositories = {
      primary = {
        repository = "projects/example-project/locations/europe-west1/repositories/containers"
        priority   = 10
      }
      cache = {
        repository = "projects/example-project/locations/europe-west1/repositories/docker-hub-cache"
        priority   = 20
      }
    }
  }
}
```

### Image Retention

```hcl
module "containers" {
  source = "git::https://github.com/svetoch-dev/tf-modules.git//modules/gcp/gar?ref=master"

  repository_id = "containers"
  location      = "europe-west1"

  cleanup_policy_dry_run = true
  cleanup_policies = {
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
}
```

This example previews cleanup. The `KEEP` rule protects the 10 most recent versions of each image. The `DELETE` rule selects other versions once they are older than 30 days. Set `cleanup_policy_dry_run = false` to enable deletion.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.3 for optional object attributes |
| google | 6.40.0 |
| google-beta | 6.40.0 |
| null | 3.2.3 |
| random | 3.6.3 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `repository_id` | Google Artifact Registry repository name. | `string` | n/a | yes |
| `location` | Location where the repository is created. | `string` | n/a | yes |
| `description` | User-provided repository description. | `string` | `""` | no |
| `format` | Format of packages stored in the repository. | `string` | `"DOCKER"` | no |
| `mode` | Repository mode. Possible values are `STANDARD_REPOSITORY`, `VIRTUAL_REPOSITORY`, and `REMOTE_REPOSITORY`. | `string` | `"STANDARD_REPOSITORY"` | no |
| `readers` | IAM member strings granted `roles/artifactregistry.reader` on the repository. | `list(any)` | `[]` | no |
| `writers` | IAM member strings granted `roles/artifactregistry.writer` on the repository. | `list(any)` | `[]` | no |
| `virtual_repository` | Configuration specific to a virtual repository. | `object` | `null` | no |
| `remote_repository` | Configuration specific to a remote repository. | `object` | `null` | no |
| `cleanup_policies` | Artifact cleanup policies keyed by policy ID. | `map(object)` | `{}` | no |
| `cleanup_policy_dry_run` | Preview which artifacts the policies would delete. | `bool` | `false` | no |

## Outputs

| Name | Description |
|------|-------------|
| `this` | The `google_artifact_registry_repository.registry` resource merged with the calculated `endpoint` value. |

## Notes

- Direct use of `modules/gcp/gar` starts with an empty policy map. An explicit `null` also resolves to the empty map.
- The parent `modules/gcp` module supplies the 30-day and 10-version policy for standard Docker repositories. Use `gars.<repository>.cleanup_policies` to replace it or set it to `{}` to disable it. In ROD cloud modules, set the same fields under `overrides.gcp_registries.<repository>`.
- `cleanup_policy_dry_run` defaults to `false`. Set it to `true` for a repository to preview its cleanup policies.
- `readers` are converted into a single `google_artifact_registry_repository_iam_binding` with role `roles/artifactregistry.reader` when the list is non-empty.
- `writers` are converted into a single `google_artifact_registry_repository_iam_binding` with role `roles/artifactregistry.writer` when the list is non-empty.
- `remote_repository` is used only when `mode` is set to `REMOTE_REPOSITORY`.
- `virtual_repository` is used only when `mode` is set to `VIRTUAL_REPOSITORY`.
- For virtual repositories, each `upstream_repositories` map key is used as the upstream policy ID.
- `virtual_repository.upstream_repositories[*].priority` defaults to `10` when omitted.
- For Docker remote repositories, `remote_repository.docker_repository.public_repository` defaults to `DOCKER_HUB` when omitted.
- `this.endpoint` is calculated from `location`, `repository_id`, and `format`.
- Supported endpoint formats are `DOCKER`, `MAVEN`, `NPM`, `PYTHON`, `APT`, `YUM`, `GO`, and `GENERIC`.

## Type Details

### `virtual_repository`

| Field | Type | Required | Description |
|-------|------|:--------:|-------------|
| `upstream_repositories` | `map(object)` | yes | Map of upstream repositories to expose through the virtual repository. |

### `virtual_repository.upstream_repositories`

| Field | Type | Required | Description |
|-------|------|:--------:|-------------|
| `repository` | `string` | no | Full resource name of the upstream Artifact Registry repository. |
| `priority` | `number` | no | Upstream priority. Defaults to `10`. |

### `remote_repository`

| Field | Type | Required | Description |
|-------|------|:--------:|-------------|
| `description` | `string` | no | Remote repository description. Defaults to `""`. |
| `docker_repository` | `object` | no | Docker public repository configuration. |
| `apt_repository` | `object` | no | Apt public repository configuration. |
| `yum_repository` | `object` | no | Yum public repository configuration. |

### `remote_repository.docker_repository`

| Field | Type | Required | Description |
|-------|------|:--------:|-------------|
| `public_repository` | `string` | no | Public Docker repository source. Defaults to `DOCKER_HUB`. |

### `remote_repository.apt_repository`

| Field | Type | Required | Description |
|-------|------|:--------:|-------------|
| `repository_base` | `string` | yes | Public Apt repository base. |
| `repository_path` | `string` | yes | Public Apt repository path. |

### `remote_repository.yum_repository`

| Field | Type | Required | Description |
|-------|------|:--------:|-------------|
| `repository_base` | `string` | yes | Public Yum repository base. |
| `repository_path` | `string` | yes | Public Yum repository path. |

### `cleanup_policies`

Each map key becomes the policy ID.

| Field | Type | Required | Description |
|-------|------|:--------:|-------------|
| `action` | `string` | yes | `DELETE` or `KEEP`. |
| `condition` | `object` | no | Matches versions by age, tags, or name prefixes. |
| `most_recent_versions` | `object` | no | Retains a minimum number of versions with the `KEEP` action. Use this or `condition` in a keep policy. |

### `cleanup_policies[*].condition`

| Field | Type | Required | Description |
|-------|------|:--------:|-------------|
| `tag_state` | `string` | no | `ANY`, `TAGGED`, or `UNTAGGED`. Defaults to `ANY` in Artifact Registry. |
| `tag_prefixes` | `list(string)` | no | Matches any listed tag prefix. Set `tag_state = "TAGGED"` when using this field. |
| `version_name_prefixes` | `list(string)` | no | Matches any listed version name prefix. |
| `package_name_prefixes` | `list(string)` | no | Matches any listed package name prefix. |
| `older_than` | `string` | no | Matches versions older than a duration such as `30d`. |
| `newer_than` | `string` | no | Matches versions newer than a duration such as `7d`. |

### `cleanup_policies[*].most_recent_versions`

| Field | Type | Required | Description |
|-------|------|:--------:|-------------|
| `keep_count` | `number` | yes | Minimum number of recent versions to retain per package. |
| `package_name_prefixes` | `list(string)` | no | Restricts the policy to packages matching any listed prefix. Applies to every package when omitted. |
