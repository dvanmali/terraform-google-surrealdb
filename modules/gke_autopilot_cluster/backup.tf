locals {
  backup_service_account_id = coalesce(var.backup.service_account_id, "gke-br-backup-${var.key}")
  backup_kubernetes_service_account = coalesce(
    var.backup.kubernetes_service_account,
    "gke-br-backup-${var.key}",
  )
  backup_bucket_configured = var.backup.enabled && var.backup.bucket != null && var.backup.bucket != ""
}

resource "google_service_account" "backup" {
  count = var.backup.enabled ? 1 : 0

  account_id   = local.backup_service_account_id
  display_name = "SurrealDB BR backup Workload Identity service account (${var.key})"
}

resource "google_service_account_iam_member" "backup_workload_identity" {
  count = var.backup.enabled ? 1 : 0

  service_account_id = google_service_account.backup[0].name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[${coalesce(var.backup.kubernetes_namespace, "surreal-cluster")}/${local.backup_kubernetes_service_account}]"
}

resource "google_storage_bucket_iam_member" "backup" {
  count = local.backup_bucket_configured ? 1 : 0

  bucket = var.backup.bucket
  role   = var.backup.backup_role
  member = "serviceAccount:${google_service_account.backup[0].email}"
}

resource "google_storage_bucket_iam_member" "tikv" {
  count = local.backup_bucket_configured && var.encryption_at_rest.enabled ? 1 : 0

  bucket = var.backup.bucket
  role   = var.backup.tikv_role
  member = "serviceAccount:${google_service_account.tikv[0].email}"
}

output "backup_service_account_email" {
  value       = var.backup.enabled ? google_service_account.backup[0].email : null
  description = "Google service account email used by the BR backup CronJob"
}
