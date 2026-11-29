# Deployment guide

This repository supplies infrastructure and Kubernetes/GitOps configuration. The application code and Docker Compose setup remain in the [original application repository](https://github.com/ashutoshnagpure21/Ecommerce-Devops-Project). No image build or cluster deployment runs from this repository's workflows.

## Before making AWS changes

- Terraform CLI, AWS CLI, `kubectl`, and access to an AWS account with reviewed permissions.
- An EKS cluster only if you choose the manual Terraform path.
- Argo CD installed in the target cluster only if you choose the GitOps path.
- A locally retrieved application source tree and published images if deploying the app. This repository does not contain its Docker build contexts.

## Optional EKS path

This path can create billable cloud resources. It is documentation only; no apply is run by CI.

1. Choose a region, globally unique state bucket, lock-table name, cluster name, and CIDR ranges. Review IAM permissions and expected charges.
2. Bootstrap the S3/DynamoDB backend from `infrastructure/terraform/backend/` using local state. The template enables bucket encryption, versioning, and public-access blocking.
3. Copy `backend.hcl.example` to a local backend config file and replace the placeholders. Backend values cannot use normal Terraform input variables.
4. Copy `terraform.tfvars.example` to a local `terraform.tfvars`; set a valid region, cluster name, and region-specific availability zones.
5. In each Terraform root, run `terraform fmt -check`, `terraform validate`, and `terraform plan`. Review the plan and cost before deciding whether to apply manually.
6. After a manual apply, configure `kubectl` for that cluster and install the AWS Load Balancer Controller with a trust policy for that cluster's OIDC issuer.

## Kubernetes and Argo CD

The manifests are under `application/kubernetes/`. The Argo CD template at `gitops/argocd/product-catalog-application.yaml` points to `application/kubernetes/productcatalog` and has automated sync disabled.

Before applying the Argo CD template, replace the GitHub owner/repository placeholder and the product-catalog image placeholders (`YOUR_DOCKERHUB_USERNAME` and `YOUR_IMAGE_TAG`). Verify the branch, cluster destination, namespace, and all image references, then inspect the proposed diff. Manually sync only after the workloads and target cluster are ready. This template does not install Argo CD, create an EKS cluster, or publish an image.

## Verification

- Terraform formatting is checked by GitHub Actions; `terraform validate` requires local provider initialization and is an operator-run step.
- `kubectl` rollout status and pod readiness are separate from Argo CD's `Synced` state.
- `curl --resolve` can check HTTP through an ALB while bypassing DNS. It does not verify public DNS or HTTPS.
- Public DNS and HTTPS were not verified in the recorded implementation.
