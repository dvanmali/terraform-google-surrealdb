data "google_compute_network" "vpc" {
  name = var.vpc
}

data "google_dns_managed_zone" "public" {
  name = var.dns_public
}

module "gke_clusters" {
  for_each = var.gke_clusters
  source   = "./modules/gke_autopilot_cluster"

  key                        = replace(each.key, "_", "-")
  project_id                 = var.project_id
  vpc                        = data.google_compute_network.vpc.id
  vpc_subnet                 = "surrealdb-${replace(each.key, "_", "-")}"
  vpc_subnet_ip              = each.value.vpc_subnet_ip # 256 IP addresses (Reserves 10.1.0.0-10.1.0.255)
  proxy_subnet_ip_cidr       = each.value.proxy_subnet_ip_cidr
  region                     = each.value.region
  node_zones                 = each.value.node_zones
  master_ipv4_cidr_block     = each.value.master_ipv4_cidr_block
  deletion_protection        = each.value.deletion_protection
  enable_autopilot           = each.value.enable_autopilot
  enable_managed_prometheus  = each.value.enable_managed_prometheus
  enable_vertical_scaling    = each.value.enable_vertical_scaling
  disable_horizontal_scaling = each.value.disable_horizontal_scaling
  enable_backup              = each.value.enable_backup
  backup                     = each.value.backup
  enable_dns_access          = var.enable_dns_access
  enable_ip_access           = var.enable_ip_access
  enable_jump_host           = var.enable_jump_host
  enable_tls                 = var.enable_tls
  daily_maintenance_start_time = coalesce(
    each.value.daily_maintenance_start_time,
    each.value.daily_maintenance_policy,
    "00:00",
  )
  cluster_service_account_email = each.value.cluster_service_account_email
  enable_workload_identity      = each.value.encryption_at_rest.enabled || each.value.monitoring.enabled || each.value.backup.enabled
  encryption_at_rest            = each.value.encryption_at_rest
  monitoring = merge(each.value.monitoring, {
    service_account_email = local.monitoring_enabled ? google_service_account.monitoring[0].email : null
    service_account_name  = local.monitoring_enabled ? google_service_account.monitoring[0].name : null
  })

  jump_host_ip                    = each.value.jump_host_ip
  jump_host_zone                  = each.value.jump_host_zone
  jump_host_machine               = var.jump_host_machine
  jump_host_os                    = var.jump_host_os
  jump_host_service_account_email = var.enable_jump_host ? google_service_account.jump_host[0].email : null

  providers = {
    google = google
  }
}

module "external_global_lb" {
  count  = var.enable_external_global_lb ? 1 : 0
  source = "./modules/external_global_lb"

  gke_clusters          = module.gke_clusters
  enable_tls            = var.enable_tls
  health_checks         = [google_compute_health_check.surrealdb.id]
  dns_public            = var.dns_public
  balancing_mode        = var.balancing_mode
  max_utilization       = var.max_utilization
  max_rate_per_endpoint = var.max_rate_per_endpoint

  providers = {
    google = google
  }
}

module "internal_cross_regional_lb" {
  count  = var.enable_internal_cross_regional_lb ? 1 : 0
  source = "./modules/internal_cross_regional_lb"

  gke_clusters  = module.gke_clusters
  enable_tls    = var.enable_tls
  health_checks = [google_compute_health_check.surrealdb.id]
  vpc           = data.google_compute_network.vpc.name

  dns_public            = var.dns_public
  dns_private           = var.dns_private == null ? "${data.google_dns_managed_zone.public.name}-private" : var.dns_private
  balancing_mode        = var.balancing_mode
  max_utilization       = var.max_utilization
  max_rate_per_endpoint = var.max_rate_per_endpoint

  providers = {
    google = google
  }
}