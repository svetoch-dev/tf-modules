# tf-modules

## Shared Rod context

Before work, read the [shared rules](https://github.com/svetoch-dev/rod-docs/blob/docs/rep-7-context-map/docs/ai/shared-rules.md), [map.md](https://github.com/svetoch-dev/rod-docs/blob/docs/rep-7-context-map/docs/ai/map.md), and [repositories.md](https://github.com/svetoch-dev/rod-docs/blob/docs/rep-7-context-map/docs/ai/repositories.md) on the temporary `rod-docs` branch `docs/rep-7-context-map`. Verify the ref before using a local copy. Report unavailable instructions and pause work that depends on them. Read a relevant shared skill at the same ref when available.

## Purpose

This repository provides reusable Terraform modules. Provider and domain modules own resource interfaces. Rod compositions connect those modules to cloud, Kubernetes, CI, repository, and secret defaults for internal and product environments. Consuming repositories select versions, supply environment settings, and manage deployment state.

## Repository map

Start with the consumer's selected module ref. Follow the affected module's `source` declarations and read the relevant guides from parent to child. Include callers when changing an interface.

| Path | Inputs | Outputs and consumers | Where to read next |
|---|---|---|---|
| `modules/` | Arguments from Terraform roots or parent modules, plus provider configuration | Resource implementations and outputs for callers. Contains `rod/` compositions and provider or domain module families. | [Module layout, family index, and authoring rules](modules/AGENTS.md) |
| `MODULE.bazel`, `tools/macros/` | Terraform toolchain and source files from module BUILD packages | The `tf_test()` macro defines local format and backend-disabled validation targets for module packages. | [Toolchain](MODULE.bazel), [Check macro](tools/macros/tf.bzl) |

## Local rules

- Trace the consumer's `terraform.tfvars` or `terraform.tfvars.json` wiring. In Rod Bazel consumers, `MODULE.bazel` loads the repository's `terraform.tfvars.json` via `load_file.json` and passes it to `bazel-lib` via `override_repo`. The Terraform root's `BUILD.bazel` calls the pinned `tf()` macro to generate `main.tf`, `tf_variables.tf`, and the root's `terraform.tfvars.json`. Follow declarations for shared and environment inputs, including backend settings. Keep values in the consumer.
- Keep credentials, state, plan contents, and values of sensitive outputs out of source, logs, and AI context. Trace dependencies using declarations and follow shared environment rules for plans, state access, and deployment.
- For a provider update, follow the existing entries in the affected `CHANGELOG_<FAMILY>.md` and record the version change there. When preparing a release, choose the next tag from the version sequence in the relevant changelog. Link family releases from [`CHANGELOG.md`](CHANGELOG.md) as in existing entries.

## Checks

- For guide-only changes, check local Markdown links and run `git diff --check`.
- The [local hook](.pre-commit-config.yaml) runs `terraform_fmt`; [setup](README.md#prerequisites) is in the root README. Inspect formatting changes before staging.
- Run `bazel test //<package>:lint //<package>:validate` for affected packages using [`tf_test`](tools/macros/tf.bzl). `:lint` checks Terraform formatting. `:validate` initializes without a backend and can still download providers or modules. [PR CI](.github/workflows/pr.yaml) runs `bazel test //...`.
