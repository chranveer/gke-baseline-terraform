terraform {
  required_version = ">= 1.5.0"
}

# This example assumes you have an existing VPC + subnet with secondary
# ranges named "pods" and "services". See the README for how to provision
# those if you don't.

module "gke" {
  source = "../.."

  project_id   = var.project_id
  region       = "us-central1"
  cluster_name = "example-basic"
  network      = var.network
  subnetwork   = var.subnetwork

  authorized_networks = [
    {
      cidr_block   = "10.0.0.0/8"
      display_name = "internal-corporate-cidr"
    },
  ]

  node_pools = {
    system = {
      machine_type   = "e2-standard-4"
      min_node_count = 1
      max_node_count = 3
      labels         = { pool = "system" }
      taints = [
        { key = "system", value = "true", effect = "NO_SCHEDULE" }
      ]
    }

    general = {
      machine_type   = "n2-standard-8"
      min_node_count = 2
      max_node_count = 20
      labels         = { pool = "general" }
    }

    spot = {
      machine_type   = "n2-standard-8"
      min_node_count = 0
      max_node_count = 50
      spot           = true
      labels         = { pool = "spot" }
      taints = [
        { key = "cloud.google.com/gke-spot", value = "true", effect = "NO_SCHEDULE" }
      ]
    }
  }

  labels = {
    environment = "dev"
    team        = "platform"
  }

  deletion_protection = false
}

variable "project_id" {
  type = string
}

variable "network" {
  type = string
}

variable "subnetwork" {
  type = string
}
