# End-to-End E-Commerce DevOps and GitOps on AWS

A portfolio repository for the deployment, infrastructure, and GitOps configuration of the OpenTelemetry Astronomy Shop demo. It contains Terraform, Kubernetes manifests, an Argo CD Application template, static validation, and implementation-focused documentation. The application source remains in its [original repository](https://github.com/ashutoshnagpure21/Ecommerce-Devops-Project) and is not duplicated here.

> **Status:** EKS was provisioned with Terraform. HTTP routing through an ALB was verified using `curl --resolve`. Public DNS and HTTPS were not verified. At the final Argo CD capture, `product-catalog` was `Synced` but `Degraded`, with a new pod still pending. These are historical implementation notes, not a claim that the environment is currently live or healthy.

> **Safety:** GitHub Actions checks Terraform formatting and YAML. It does not publish images, change manifests, deploy to AWS, or create infrastructure. Argo CD automated sync is disabled. Review plans and manifest diffs before any manual operation.

## Architecture

```mermaid
flowchart LR
  AppSource[Application source in original repo] --> Images[Container images]
  Developer[Developer] -->|Terraform, manifests, docs| Repo[This GitHub repository]
  Repo -->|format and YAML checks| Actions[GitHub Actions]
  Repo -->|reviewed manifests| Argo[Argo CD]
  Argo --> EKS[AWS EKS]
  Images --> EKS
  EKS --> Shop[OpenTelemetry Astronomy Shop]
  Shop --> ALB[AWS Load Balancer Controller and ALB]
  DNS[Route 53] -. optional, not verified .-> ALB
  TF[Terraform] --> Network[VPC, subnets, NAT]
  TF --> EKS
  TF -. remote state .-> State[S3 and DynamoDB]
```

Route 53 and HTTPS are target integrations, not verified endpoints. The diagram shows the historical design and current repository boundaries.

## Repository map

| Path | Purpose |
| --- | --- |
| `application/kubernetes/` | Kubernetes deployment and service manifests copied from the source project. |
| `application/LICENSE` | Retained upstream application license for the copied manifests. |
| `infrastructure/terraform/eks/` | VPC, EKS, and managed node-group Terraform configuration. |
| `infrastructure/terraform/backend/` | Separate S3 state bucket and DynamoDB lock-table bootstrap template. |
| `gitops/argocd/` | Argo CD Application template with manual sync. |
| `docs/` | Architecture, setup, verification, troubleshooting, attribution, and cleanup. |

The full application source and Docker Compose configuration are linked from the [original source repository](https://github.com/ashutoshnagpure21/Ecommerce-Devops-Project). Course notes are not redistributed; see [Attribution and licensing](docs/attribution.md).

## AWS and GitOps workflow

Read the [deployment guide](docs/deployment.md) and [Terraform guide](docs/terraform.md) first. Templates use placeholders and require account-specific values. Terraform apply, cluster changes, and Argo CD sync are manual operator decisions; none run from GitHub Actions.

## What was verified

- Terraform provisioned an EKS environment, and an ALB controller IRSA trust issue was corrected using the active cluster's OIDC issuer.
- HTTP through the ALB returned the Astronomy Shop when tested with `curl --resolve`.
- Public DNS and HTTPS were not verified.
- `product-catalog` was `Synced` but `Degraded` at the final Argo CD capture, with a new pod pending.
- Targeted AWS cleanup was completed for the project resources. The domain registration was retained. No account-wide zero-billing claim is made.

Details and limits are recorded in [implementation evidence](docs/evidence.md) and [cleanup](docs/cleanup.md).
