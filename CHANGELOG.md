# Changelog

All notable changes to this project are documented here.

## [2.0.0] - 2026-12-14

Marking working v2. No changes from beta.3 version. All changes from v1 are mentioned below.

### Breaking Changes

- TiDB operator support has been upgraded to v2.0.0. This is incompatible with the v1 operator manifests and deployments must be recreated or migrated to the v2 CRDs and chart configuration.
- VPC subnet names now include the cluster name and are incompatable with v1.
- `max_rate_per_endpoint` defaults to more reasonable value 100. Update value to better match your load.
- Jump hosts are now disabled by default. Set `enable_jump_host = true` to retain jump-host resources and IAP access.

### Added

- Added scheduled, encrypted TiKV raw backups to Google Cloud Storage through the cluster chart and GKE Autopilot module.
- Added the `tikv-restore` Helm chart for restoring TiKV backups.
- Added backup configuration, IAM wiring, outputs, and updated basic and production examples.
- Enabled private GKE control-plane DNS endpoint access by default for kubectl and Helm operations from the VPC. See [New Control Plane Access Announcement](https://cloud.google.com/blog/products/containers-kubernetes/new-dns-based-endpoint-for-the-gke-control-plane).
- Added `enable_ip_access`, disabled by default, to explicitly control GKE control-plane IP endpoint access.
- Added `enable_tls`, enabled by default, to control TLS between load balancer backends and SurrealDB.
- Added monitoring alert rules across TiKV storage and SurreallDB.

### Changed

- Updated the README SurrealDB deployment instructions to use the repo-local Helm chart in `examples/basic/charts/surrealdb` and the bundled values file.
- Restricted health-check and backend firewall rules to each cluster's service account where one is configured.
- Consolidated each load balancer's backend service into a single resource aggregating all cluster NEGs, fixing name collisions and unreliable backend selection across multiple clusters.
- Derived firewall `source_ranges` for backend traffic from each cluster's `proxy_subnet_ip_cidr` instead of a hard-coded CIDR.
- Scoped each cluster's subnet name with its key to prevent collisions when multiple clusters share a region.
- Scoped each cluster's zonal NEG name with its key to prevent collisions in multi-cluster deployments.
- Added configurable utilization-based balancing for both load balancer modules while retaining support for `max_rate_per_endpoint` in RATE mode.
- Removed the unused `vpc_auto_create_subnetworks` reference.

## [2.0.0-beta.3] - 2026-09-29

### Added

- Added scheduled, encrypted TiKV raw backups to Google Cloud Storage through the cluster chart and GKE Autopilot module.
- Added the `tikv-restore` Helm chart for restoring TiKV backups.
- Added backup configuration, IAM wiring, outputs, and updated basic and production examples.

## [2.0.0-beta.2] - 2026-09-23

Non-breaking. Examples updated and charts work.

## [2.0.0-beta.1] - 2026-09-23

### Breaking Changes

- TiDB operator support has been upgraded to v2.0.0. This is incompatible with the v1 operator manifests and deployments must be recreated or migrated to the v2 CRDs and chart configuration.
- VPC subnet names now include the cluster name and are incompatable with v1.
- `max_rate_per_endpoint` defaults to more reasonable value 100. Update value to better match your load.
- Jump hosts are now disabled by default. Set `enable_jump_host = true` to retain jump-host resources and IAP access.

### Added

- Enabled private GKE control-plane DNS endpoint access by default for kubectl and Helm operations from the VPC. See [New Control Plane Access Announcement](https://cloud.google.com/blog/products/containers-kubernetes/new-dns-based-endpoint-for-the-gke-control-plane).
- Added `enable_ip_access`, disabled by default, to explicitly control GKE control-plane IP endpoint access.
- Added `enable_tls`, enabled by default, to control TLS between load balancer backends and SurrealDB.
- Added monitoring alert rules across TiKV storage and SurreallDB.

### Changed

- Updated the README SurrealDB deployment instructions to use the repo-local Helm chart in `examples/basic/charts/surrealdb` and the bundled values file.
- Restricted health-check and backend firewall rules to each cluster's service account where one is configured.
- Consolidated each load balancer's backend service into a single resource aggregating all cluster NEGs, fixing name collisions and unreliable backend selection across multiple clusters.
- Derived firewall `source_ranges` for backend traffic from each cluster's `proxy_subnet_ip_cidr` instead of a hard-coded CIDR.
- Scoped each cluster's subnet name with its key to prevent collisions when multiple clusters share a region.
- Scoped each cluster's zonal NEG name with its key to prevent collisions in multi-cluster deployments.
- Added configurable utilization-based balancing for both load balancer modules while retaining support for `max_rate_per_endpoint` in RATE mode.
- Removed the unused `vpc_auto_create_subnetworks` reference.

## [1.2.3] - 2026-09-08

### Fixed

- Added missing variable wiring for the example and GKE cluster configuration.
- Expanded `.gitignore` coverage for generated Terraform and local files.
- Bumped default jump host operating system image to debian-trixie (v13).

## [1.2.2] - 2025-02-03

### Added

- Added a configurable daily GKE maintenance window, defaulting to midnight.

### Changed

- Updated the default jump host operating system image.

## [1.2.1] - 2025-01-07

### Added

- Added the `enable_backup` option for enabling the GKE Backup for GKE API on individual clusters.

### Changed

- Updated the default jump host operating system image.

## [1.2.0] - 2024-08-27

### Breaking Changes

- Enabling Autopilot on the cluster is no longer the default. To keep the previous behavior, set `enable_autopilot = true` on each created cluster.

### Changed

- Updated the Terraform version constraint in the basic example.
- Updated the default jump host operating system image.

## [1.1.1] - 2024-07-01

### Fixed

- Updated the default jump host operating system image to address an OpenSSH vulnerability notice.
- Updated the example documentation and configuration to match the new image.

## [1.1.0] - 2024-01-18

### Added

- Added an optional external global load balancer for internet-facing access.
- Added configuration for public and private DNS zones and load balancer enablement.

### Changed

- Refactored the internal cross-regional load balancer into a configurable module.

## [1.0.0] - 2023-12-08

### Added

- Initial release of the SurrealDB Google Cloud Terraform module.
- Added GKE Autopilot cluster deployment with NAT and IAP-accessible jump hosts.
- Added an internal cross-regional load balancer for private client access.
- Added service account configuration and a basic deployment example.
- Added documentation for DNS, VPC, IAM, TiDB, and SurrealDB setup.

[Unreleased]: https://github.com/dvanmali/terraform-google-surrealdb/compare/2.0.0-beta.3...HEAD
[2.0.0]: https://github.com/dvanmali/terraform-google-surrealdb/releases/tag/2.0.0
[2.0.0-beta.3]: https://github.com/dvanmali/terraform-google-surrealdb/releases/tag/2.0.0-beta.3
[2.0.0-beta.2]: https://github.com/dvanmali/terraform-google-surrealdb/releases/tag/2.0.0-beta.2
[2.0.0-beta.1]: https://github.com/dvanmali/terraform-google-surrealdb/releases/tag/2.0.0-beta.1
[1.2.3]: https://github.com/dvanmali/terraform-google-surrealdb/releases/tag/v1.2.3
[1.2.2]: https://github.com/dvanmali/terraform-google-surrealdb/releases/tag/v1.2.2
[1.2.1]: https://github.com/dvanmali/terraform-google-surrealdb/releases/tag/v1.2.1
[1.2.0]: https://github.com/dvanmali/terraform-google-surrealdb/releases/tag/v1.2.0
[1.1.1]: https://github.com/dvanmali/terraform-google-surrealdb/releases/tag/v1.1.1
[1.1.0]: https://github.com/dvanmali/terraform-google-surrealdb/releases/tag/v1.1.0
[1.0.0]: https://github.com/dvanmali/terraform-google-surrealdb/releases/tag/v1.0.0