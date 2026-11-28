# End-to-End Cloud-Native E-Commerce DevOps & GitOps on AWS

A reproducible portfolio project that brings together the OpenTelemetry Astronomy Shop, Docker, Kubernetes, Terraform, GitHub Actions, Argo CD, AWS EKS, the AWS Load Balancer Controller, and Route 53.

> **Deployment status:** this repository documents a completed AWS implementation and provides reusable templates. It does not claim that the example environment is currently online. HTTP through an ALB was verified with `curl --resolve`. Public DNS and HTTPS were not verified. At the final Argo CD capture, the `product-catalog` application was `Synced` but `Degraded`, with a new pod still pending.

> **Safety:** no workflow in this repository publishes container images, changes Kubernetes manifests, or provisions AWS resources automatically. Review every plan and image reference before deploying. AWS deployment is intentionally an explicit, manual step.

## What this project demonstrates

- A multi-service e-commerce demo built and run with Docker Compose, with Kubernetes manifests for EKS.
- Terraform modules for the VPC, EKS cluster, and managed node groups, plus a separate S3/DynamoDB backend bootstrap template.
- A GitHub Actions build and test workflow for the product-catalog service. The former Docker Hub push and automatic manifest-commit steps have been removed.
- An Argo CD `Application` example with automated sync disabled.
- Documented implementation evidence, known gaps, troubleshooting, and targeted cleanup.

## Architecture

```mermaid
flowchart LR
  Dev[Developer] -->|commit and pull request| GitHub[GitHub repository]
  GitHub -->|CI: build and test| Actions[GitHub Actions]
  GitHub -->|reviewed manifests| Argo[Argo CD]
  Argo --> EKS[AWS EKS]
  EKS --> Shop[OpenTelemetry Astronomy Shop services]
  Shop --> ALB[AWS Load Balancer Controller and ALB]
  Route53[Route 53 DNS] -. optional, requires configuration .-> ALB
  TF[Terraform] --> VPC[VPC, subnets, NAT]
  TF --> EKS
  TF -. remote state .-> State[S3 and DynamoDB]
```

The diagram combines the observed implementation and the reusable target design. DNS and HTTPS remain unverified; Route 53 is shown as an optional integration, not a verified live endpoint.

## Repository map

| Path | Purpose |
| --- | --- |
| `application/` | Application source and upstream Docker Compose/Kubernetes build contexts. |
| `infrastructure/terraform/eks/` | EKS and VPC Terraform configuration. The original singular `module/` layout is preserved so the module source paths still resolve. |
| `infrastructure/terraform/backend/` | Separate, local-state bootstrap for the remote state bucket and lock table. |
| `gitops/argocd/` | Argo CD Application template for the product-catalog manifests. |
| `docs/` | Architecture, setup, evidence, troubleshooting, attribution, and cleanup guidance. |

Course notes are not redistributed. See [Attribution and licensing](docs/attribution.md) for the upstream application and the course notes reference.

## Prerequisites

- Docker Desktop or Docker Engine with Compose v2 for the local demo.
- Terraform CLI, AWS CLI, `kubectl`, and Helm only for the optional EKS path.
- An AWS account and permissions appropriate to the selected resources before any manual deployment.
- An EKS cluster and Argo CD only if you choose to follow the GitOps path.

No AWS credentials, account identifiers, domain names, kubeconfig, Terraform state, or private keys are included.

## Run the demo locally

```bash
cd application
cp .env.example .env
# Review .env and replace the local-only sample password before sharing a running environment.
docker compose up --build
```

Use the application README and Compose files under `application/` for service details and local endpoints. Stop the demo with `docker compose down` from the same directory.

## Terraform and GitOps

Read the [Terraform guide](docs/terraform.md) and [deployment guide](docs/deployment.md) before making cloud changes. Templates contain placeholders that must be replaced with values for your own account. The commands there are examples; **do not run `terraform apply` or sync Argo CD without first reviewing the plan and target cluster**.

## Verification and known limits

- Verified during the implementation: Terraform created the EKS environment; the ALB controller IRSA trust was corrected to use the current cluster OIDC issuer; HTTP `curl --resolve` returned the Astronomy Shop.
- Not verified: public DNS resolution and HTTPS.
- Final observed GitOps state: `product-catalog` was `Synced` and `Degraded`, with a pending new pod. This is not a healthy/live claim.
- Targeted AWS cleanup was completed, including the state bucket and lock table, EKS cluster, EC2/EBS resources, ALB, hosted zone, ALB IAM role/policy, EKS OIDC provider, and the CloudFormation termination-protection fix. The registered domain was retained. No claim is made that the account has zero billable resources.

See [implementation evidence](docs/evidence.md) and [cleanup](docs/cleanup.md) for scope and limitations.

