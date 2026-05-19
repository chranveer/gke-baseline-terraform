output "cluster_name" {
  description = "Name of the created GKE cluster."
  value       = google_container_cluster.this.name
}

output "cluster_endpoint" {
  description = "Endpoint of the cluster master."
  value       = google_container_cluster.this.endpoint
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "Cluster CA certificate (base64). Used for downstream kubernetes/helm providers."
  value       = google_container_cluster.this.master_auth[0].cluster_ca_certificate
  sensitive   = true
}

output "cluster_location" {
  description = "Region of the cluster."
  value       = google_container_cluster.this.location
}

output "workload_identity_pool" {
  description = "Workload Identity pool for binding KSAs to GSAs (PROJECT_ID.svc.id.goog)."
  value       = "${var.project_id}.svc.id.goog"
}

output "node_pool_ids" {
  description = "Map of node-pool name to its full GKE resource ID."
  value       = { for k, v in google_container_node_pool.pools : k => v.id }
}
