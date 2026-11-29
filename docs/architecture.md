# Architecture and delivery flow

## What was built

The application is the OpenTelemetry Astronomy Shop, whose source is maintained in the [original application repository](https://github.com/ashutoshnagpure21/Ecommerce-Devops-Project). This repository contains its Kubernetes deployment/service manifests, but not application source or Docker build contexts. Terraform provisions a VPC and EKS cluster with managed node groups. The application is exposed through the AWS Load Balancer Controller and an ALB. Argo CD was used to reconcile a product-catalog application from Git.

## Why these components

- **Docker Compose** provides a repeatable local path in the linked application source repository.
- **Terraform** makes the network, cluster, and node-group shape reviewable and reproducible.
- **EKS and Kubernetes** provide the cluster runtime and declarative workload configuration.
- **GitHub Actions** checks Terraform formatting and YAML in this deployment repository.
- **Argo CD** reconciles reviewed Kubernetes manifests from Git.
- **ALB** provides an HTTP ingress path. Route 53 can map a domain after DNS records and certificates are deliberately configured.

## Flow

```mermaid
sequenceDiagram
  participant D as Developer
  participant G as GitHub
  participant A as GitHub Actions
  participant C as Argo CD
  participant K as EKS
  D->>G: Push infrastructure, manifest, or documentation changes
  G->>A: Check Terraform formatting and YAML
  D->>G: Review and merge the desired manifests
  C->>G: Read Kubernetes manifests
  C->>K: Reconcile after an operator-approved sync
  K->>K: Run the Astronomy Shop container images
```

This repository does not configure an image push, an automatic Git commit, or Argo CD auto-sync. The historical pipeline contained Docker Hub publication and manifest mutation; those steps were removed before preparing this portfolio repository. Application image builds remain in the linked source project and are not performed here.

## Actual versus proposed

| Area | Observed implementation | Reusable target / open item |
| --- | --- | --- |
| AWS network and EKS | Terraform-based EKS deployment was completed. | Review variables and cost before a new apply. |
| ALB | HTTP response was verified with `curl --resolve`. | Reconfigure the controller and target group in a new account. |
| Route 53 | A hosted zone was used and later removed during targeted cleanup. | Recreate DNS records only if needed; public DNS was not verified. |
| HTTPS | Not verified. | Add a certificate and listener rules before describing HTTPS as live. |
| Argo CD | `product-catalog` was `Synced` but `Degraded`; a new pod was pending at the final capture. | Review the manifest and workload health before syncing. |
| Helm | No project-owned Helm chart was confirmed in the supplied source tree. | Use Helm only if you add and verify a chart. |
