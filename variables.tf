variable "project_id" {
  description = "GCP project ID where the cluster will be created."
  type        = string
}

variable "region" {
  description = "GCP region for the regional cluster."
  type        = string
}

variable "cluster_name" {
  description = "Name of the GKE cluster. Must be unique within the project/region."
  type        = string
}

variable "network" {
  description = "Self-link of the VPC network to attach the cluster to."
  type        = string
}

variable "subnetwork" {
  description = "Self-link of the subnetwork to attach the cluster to. Must include secondary ranges for pods and services."
  type        = string
}

variable "pods_secondary_range_name" {
  description = "Name of the secondary range on the subnetwork to use for pod IPs."
  type        = string
  default     = "pods"
}

variable "services_secondary_range_name" {
  description = "Name of the secondary range on the subnetwork to use for service IPs."
  type        = string
  default     = "services"
}

variable "master_ipv4_cidr_block" {
  description = "CIDR block (/28) for the cluster master in the private-cluster control plane peering."
  type        = string
  default     = "172.16.0.0/28"
}

variable "authorized_networks" {
  description = "List of CIDR blocks allowed to reach the master endpoint."
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = []
}

variable "release_channel" {
  description = "GKE release channel: RAPID, REGULAR, or STABLE."
  type        = string
  default     = "REGULAR"

  validation {
    condition     = contains(["RAPID", "REGULAR", "STABLE"], var.release_channel)
    error_message = "release_channel must be one of RAPID, REGULAR, STABLE."
  }
}

variable "node_pools" {
  description = "Map of node pool name to its configuration."
  type = map(object({
    machine_type    = string
    min_node_count  = number
    max_node_count  = number
    disk_size_gb    = optional(number, 100)
    disk_type       = optional(string, "pd-balanced")
    image_type      = optional(string, "COS_CONTAINERD")
    spot            = optional(bool, false)
    auto_repair     = optional(bool, true)
    auto_upgrade    = optional(bool, true)
    max_surge       = optional(number, 1)
    max_unavailable = optional(number, 0)
    labels          = optional(map(string), {})
    taints = optional(list(object({
      key    = string
      value  = string
      effect = string
    })), [])
  }))

  default = {
    system = {
      machine_type   = "e2-standard-4"
      min_node_count = 1
      max_node_count = 3
      labels         = { pool = "system" }
      taints = [
        { key = "system", value = "true", effect = "NO_SCHEDULE" }
      ]
    }
  }
}

variable "maintenance_window_start_time" {
  description = "Recurring maintenance window start, RFC3339 timestamp (only date+time used)."
  type        = string
  default     = "2024-01-01T03:00:00Z"
}

variable "maintenance_window_end_time" {
  description = "Recurring maintenance window end, RFC3339 timestamp."
  type        = string
  default     = "2024-01-01T07:00:00Z"
}

variable "maintenance_recurrence" {
  description = "RFC5545 RRULE for maintenance window recurrence."
  type        = string
  default     = "FREQ=WEEKLY;BYDAY=SA,SU"
}

variable "labels" {
  description = "Labels applied to the cluster resource."
  type        = map(string)
  default     = {}
}

variable "deletion_protection" {
  description = "If true, prevents the cluster from being destroyed. Set false in dev/test."
  type        = bool
  default     = true
}
