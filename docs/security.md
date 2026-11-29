# Security and configuration

This repository contains deployment, infrastructure, GitOps, and documentation artifacts. The application source is linked from its [original repository](https://github.com/ashutoshnagpure21/Ecommerce-Devops-Project) and is not duplicated here.

- No `.pem`, kubeconfig, `.env`, Terraform state, `.terraform` cache, or account-specific cleanup log is included.
- Terraform backend and cluster settings use placeholders/examples. Keep real `.tfvars`, backend config files, plans, and state local.
- GitHub Actions checks Terraform formatting and YAML with read-only repository permissions. It does not access secrets, publish images, edit manifests, or deploy.
- The Argo CD template has no automated sync policy. Review and manually sync only after checking the target cluster and diff.
- The linked application source and its runtime configuration remain the responsibility of the source repository; this repo does not alter either original.

The copied Kubernetes manifests retain the upstream application license in `application/LICENSE`.
