variable "key" {
  type        = string
  description = "Key value used when naming the GKE cluster and its associated resources"
}

variable "project_id" {
  type        = string
  description = "Google Cloud project ID containing the GKE cluster"
}

variable "enable_workload_identity" {
  type        = bool
  description = "Enable Workload Identity for standard GKE clusters"
  default     = true
}

variable "enable_dns_access" {
  type        = bool
  description = "Enable access to the private GKE control plane through its DNS endpoint"
  default     = true
}

variable "enable_ip_access" {
  type        = bool
  description = "Enable access to the GKE control plane through its IP endpoint"
  default     = false
}

variable "enable_tls" {
  type        = bool
  description = "Enable TLS for the SurrealDB load balancer backend"
  default     = true
}

variable "enable_jump_host" {
  type        = bool
  description = "Create a jump host for access to the private GKE control plane"
  default     = false
}

variable "encryption_at_rest" {
  type = object({
    enabled                    = optional(bool, false)
    key_ring_name              = optional(string, "sdb-encrypt")
    key_name                   = optional(string, "sdb-storage")
    service_account_id         = optional(string, "sdb-encrypt")
    kubernetes_namespace       = optional(string, "surreal-cluster")
    pd_service_account         = optional(string)
    tikv_service_account       = optional(string)
    kms_rotation_period        = optional(string, "2592000s")
    destroy_scheduled_duration = optional(string, "86400s")
  })
  description = "Opt-in TiKV and PD encryption-at-rest configuration backed by Google Cloud KMS."
  default     = {}
}

variable "vpc" {
  type        = string
  description = "VPC deployment network name"
}

variable "vpc_subnet" {
  type        = string
  description = "Subnet Name"
  default     = "surrealdb"
}

variable "vpc_subnet_ip" {
  type        = string
  description = "/24 Private CIDR Range for deployment"
}

variable "region" {
  type        = string
  description = "Region of the GKE deployment"
}

variable "deletion_protection" {
  type        = bool
  description = "Protection this cluster from deletion"
  default     = true
}

variable "jump_host_zone" {
  type        = string
  description = "Zone Letter to place VMs. Defaults zone a."
  validation {
    condition     = length(var.jump_host_zone) == 1
    error_message = "Zone is a single letter such as 'a', 'b', or 'c'"
  }
  default = "a"
}

variable "proxy_subnet_ip_cidr" {
  type        = string
  description = "/23 CIDR Proxy Only Subnet"
  default     = "10.100.0.0/23" # 512 IP Addresses (Reserves 10.100.0.0-10.100.1.356)
}

variable "master_ipv4_cidr_block" {
  type        = string
  description = "Permanent /28 CIDR Block Subnet IP Range"
  default     = "10.0.0.0/28" # 16 IP Addresses (Reserves 10.0.0.0-10.0.0.15)
}

variable "cluster_service_account_email" {
  type        = string
  nullable    = true
  description = "Service Account to be used by the node VMs. If not supplied, cluster uses the default compute engine service account."
  default     = null
}

variable "enable_autopilot" {
  type        = bool
  nullable    = true
  description = "Enable autopilot. Default Standard cluster."
  default     = null
}

variable "enable_managed_prometheus" {
  type        = bool
  description = "Enable Google Cloud Managed Service for Prometheus for this cluster"
  default     = true
}

variable "monitoring" {
  type = object({
    enabled                    = optional(bool, false)
    enable_components          = optional(list(string), ["SYSTEM_COMPONENTS"])
    service_account_email      = optional(string)
    service_account_name       = optional(string)
    kubernetes_namespace       = optional(string, "surreal-cluster")
    kubernetes_service_account = optional(string, "surrealdb-monitoring")
  })
  description = "Google service account and Workload Identity configuration for Prometheus monitoring."
  default     = {}
}

variable "enable_vertical_scaling" {
  type        = bool
  description = "Enable vertical pod autoscaling for the cluster"
  default     = false
}

variable "disable_horizontal_scaling" {
  type        = bool
  description = "Disable horizontal pod autoscaling for the cluster"
  default     = false
}

variable "enable_backup" {
  type        = bool
  nullable    = false
  description = "Enable backup api for this cluster. A backup plan will still need to be created."
  default     = false
}

variable "backup" {
  type = object({
    enabled                    = optional(bool, true)
    bucket                     = optional(string)
    service_account_id         = optional(string)
    backup_role                = optional(string, "roles/storage.objectUser")
    tikv_role                  = optional(string, "roles/storage.objectUser")
    kubernetes_namespace       = optional(string, "surreal-cluster")
    kubernetes_service_account = optional(string)
  })
  description = "GCS backup identity and manually managed bucket configuration. Terraform creates IAM only; the bucket must already exist."
  default     = {}
}

variable "daily_maintenance_start_time" {
  type        = string
  nullable    = false
  default     = "00:00"
  description = "Daily maintence window start time. Default midnight."
}

variable "jump_host_ip" {
  type        = string
  nullable    = true
  description = "Jump Host IP (default: auto assigned within subnet)"
  default     = null
}

variable "jump_host_machine" {
  type        = string
  description = "Jump Host Machine"
  default     = "e2-micro"
}

variable "jump_host_os" {
  type        = string
  description = "Jump Host Machine Operating system imaged"
  default     = "debian-cloud/debian-13-trixie-v20260902"
}

variable "jump_host_service_account_email" {
  type        = string
  nullable    = true
  description = "Jump Host Service account"
}

variable "node_zones" {
  type        = set(string)
  description = "Zones where nodes can exist for the cluster. Run 'gcloud compute zones list' to obtain valid values. We recommend at least 3 zones."
}