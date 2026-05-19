# gke-baseline-terraform

> Opinionated Terraform module for bootstrapping a production-ready GKE cluster on Google Cloud with the patterns I use across 140+ clusters in production.

## What this module gives you

- **GKE regional cluster** with private nodes and authorized network controls
- **Workload Identity** enabled by default — no JSON service-account keys ever
- **Separate node pools** for system / general / spot workloads with sensible taints + tolerations
- **Release channel** pinned to `REGULAR` (configurable)
- **Network policy** + **shielded nodes** + **secure boot** on by default
- **Logging & Monitoring** wired to Cloud Operations with workload metrics enabled
- **Maintenance window** sized for low-traffic hours per region
- **Reasonable defaults for upgrade strategy** — surge upgrades tuned to avoid full-cluster churn

## Why this exists

Most public GKE Terraform modules either over-configure (you spend an hour disabling things) or under-configure (you spend a day adding what production actually needs). This is the middle path I've converged to after running production GKE at scale.

## Usage

```hcl
module "gke" {
  source = "github.com/chranveer/gke-baseline-terraform?ref=v0.1.0"

  project_id   = var.project_id
  region       = "us-central1"
  cluster_name = "my-prod-cluster"
  network      = module.vpc.network_self_link
  subnetwork   = module.vpc.subnet_self_link

  authorized_networks = [
    { cidr_block = "10.0.0.0/8", display_name = "internal" }
  ]

  node_pools = {
    system = {
      machine_type   = "e2-standard-4"
      min_node_count = 1
      max_node_count = 3
      taints = [
        { key = "system", value = "true", effect = "NO_SCHEDULE" }
      ]
    }
    general = {
      machine_type   = "n2-standard-8"
      min_node_count = 2
      max_node_count = 20
    }
  }
}
```

## Inputs

See `variables.tf`. Required: `project_id`, `region`, `cluster_name`, `network`, `subnetwork`. Everything else has a production-safe default.

## Outputs

- `cluster_name`, `cluster_endpoint`, `cluster_ca_certificate` — for downstream provider config
- `workload_identity_pool` — for binding KSAs to GSAs
- `node_pool_ids` — keyed by node-pool name

## What I deliberately left out

- **No ingress controller** — you should pick (NGINX / GCE / Istio gateway) per-app
- **No service mesh** — same reason
- **No ArgoCD bootstrap** — separate concern; see `sre-runbook-templates` repo for the bootstrap pattern I use
- **No cluster autoscaler tuning** — defaults are sensible; tune per-workload

## Testing

```
terraform fmt -check -recursive
terraform validate
tflint
checkov -d .
```

## Versioning

SemVer. Breaking changes get major bumps. Tag releases.

## License

MIT
