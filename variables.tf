variable "project_id" {
  type        = string
  description = "Project where resources are constructed"
}

variable "vpc" {
  type        = string
  description = "VPC deployment network name"
}

variable "enable_external_global_lb" {
  type        = bool
  description = "Enable an externally accessible global load balancer"
  default     = false
}

variable "enable_internal_cross_regional_lb" {
  type        = bool
  description = "Enable a cross-regional internal load balancer"
  default     = true
}

variable "enable_tls" {
  type        = bool
  description = "Enable TLS from load balancer backends to SurrealDB"
  default     = true
}

variable "dns_public" {
  type        = string
  description = "Name for the existing public DNS zone"
  default     = "surrealdb"
}

variable "dns_private" {
  type        = string
  description = "(Optional) Name for the private DNS zone to be created"
  nullable    = true
  default     = null
}

variable "balancing_mode" {
  type        = string
  description = "Backend balancing mode used for all load balancer backends. NEGs support RATE or CONNECTION; UTILIZATION is not supported."
  default     = "RATE"
  validation {
    condition     = contains(["RATE", "CONNECTION"], var.balancing_mode)
    error_message = "balancing_mode must be one of RATE or CONNECTION for NEG-based backends."
  }
}

variable "max_utilization" {
  type        = number
  description = "Target utilization for each completed backend endpoint when balancing_mode is UTILIZATION"
  default     = 0.7
  validation {
    condition     = var.max_utilization > 0 && var.max_utilization <= 1
    error_message = "max_utilization must be greater than zero and less than or equal to 1."
  }
}

variable "max_rate_per_endpoint" {
  type        = number
  description = "Number of requests per second for each endpoint when balancing_mode is RATE"
  default     = 100
  validation {
    condition     = var.max_rate_per_endpoint > 0
    error_message = "max_rate_per_endpoint must be greater than zero."
  }
}

variable "jump_host_iap" {
  type = map(object({
    members = optional(set(string))
    condition = optional(object({
      title       = string
      description = optional(string)
      expression  = string
    }))
  }))
  description = "Map of members allowed to use the IAP Tunnel. Key is unused but must be unique. (default: project owner). See https://registry.terraform.io/providers/hashicorp/google-beta/latest/docs/resources/iap_tunnel_iam#member/members for potential values."
  default = {
    "projectOwner" : {}
  }
}

variable "enable_jump_host" {
  type        = bool
  description = "Create jump hosts for access to private GKE control planes"
  default     = false
}

variable "enable_ip_access" {
  type        = bool
  description = "Enable access to GKE control planes through their IP endpoints"
  default     = false
}

variable "enable_dns_access" {
  type        = bool
  description = "Enable access to GKE control planes through their DNS endpoints"
  default     = true
}

variable "monitoring_service_account_id" {
  type        = string
  description = "Account ID of the shared Google service account used for Prometheus monitoring across all clusters"
  default     = "gke-monitoring-surreal"
}

variable "gke_clusters" {
  type = map(object({
    region                     = string
    vpc_subnet_ip              = string # 256 IP addresses (Reserves 10.1.0.0-10.1.0.255)
    proxy_subnet_ip_cidr       = string # /23 CIDR Recommended
    jump_host_zone             = optional(string, "a")
    node_zones                 = set(string)
    master_ipv4_cidr_block     = string
    jump_host_ip               = optional(string)
    deletion_protection        = optional(bool, true)
    enable_autopilot           = optional(bool, false)
    enable_managed_prometheus  = optional(bool, true)
    enable_vertical_scaling    = optional(bool, false)
    disable_horizontal_scaling = optional(bool, false)
    enable_backup              = optional(bool, false) # Recommended in prod
    backup = optional(object({
      enabled                    = optional(bool, true)
      bucket                     = optional(string)
      service_account_id         = optional(string)
      backup_role                = optional(string, "roles/storage.objectUser")
      tikv_role                  = optional(string, "roles/storage.objectUser")
      kubernetes_namespace       = optional(string, "surreal-cluster")
      kubernetes_service_account = optional(string)
    }), {})
    daily_maintenance_start_time  = optional(string) # Defaults to midnight (HH:MM)
    daily_maintenance_policy      = optional(string) # Deprecated alias for daily_maintenance_start_time
    cluster_service_account_email = optional(string)
    monitoring = optional(object({
      enabled                    = optional(bool, false)
      enable_components          = optional(list(string), ["SYSTEM_COMPONENTS"])
      kubernetes_namespace       = optional(string, "surreal-cluster")
      kubernetes_service_account = optional(string, "surrealdb-monitoring")
    }), {})
    encryption_at_rest = optional(object({
      enabled              = optional(bool, false)
      key_ring_name        = optional(string, "sdb-encrypt")
      key_name             = optional(string, "sdb-storage")
      service_account_id   = optional(string, "sdb-encrypt")
      kubernetes_namespace = optional(string, "surreal-cluster")
      pd_service_account   = optional(string)
      tikv_service_account = optional(string)
      kms_rotation_period  = optional(string, "2592000s")
    }), {})
  }))
  description = "Map of all clusters to deploy"
  validation {
    condition = alltrue(flatten([
      for cluster in values(var.gke_clusters) : [
        can(cidrhost(cluster.vpc_subnet_ip, 0)),
        can(cidrhost(cluster.proxy_subnet_ip_cidr, 0)),
        can(cidrhost(cluster.master_ipv4_cidr_block, 0)),
        can(regex("^([01][0-9]|2[0-3]):[0-5][0-9]$", coalesce(
          cluster.daily_maintenance_start_time,
          cluster.daily_maintenance_policy,
          "00:00",
        ))),
      ]
    ]))
    error_message = "Each cluster must use valid CIDR ranges and a maintenance time in HH:MM format."
  }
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

variable "kms_crypto_get_random_bytes_role" {
  type = object({
    id          = optional(string, "cryptoGetRandomBytes")
    name        = optional(string, "SurrealDB Crypto Get Random Bytes")
    description = optional(string, "Grants the minimum KMS permissions to generate random bytes.")
    stage       = optional(string, "GA")
  })
  description = "Custom IAM role configuration for Cloud KMS random byte access."
  default     = {}
}
