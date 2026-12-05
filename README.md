# E-Commerce Storefront on Amazon EKS with Terraform & Argo CD

A deployment and infrastructure portfolio for the OpenTelemetry Astronomy Shop demo. This is a sample application, not a production e-commerce service. This repository contains Terraform, Kubernetes manifests, an Argo CD Application template, static checks, and project documentation. Application source and Docker build contexts remain in the [original source repository](https://github.com/ashutoshnagpure21/Ecommerce-Devops-Project); they are not duplicated here.

## Product catalog rollout verification

**Recorded observation.** Argo CD reported the product catalog as synced while its workload was degraded and a pod remained pending. The [implementation evidence](docs/evidence.md) records the last observed state. Recovery remains unverified.

**Next QA exercise.** On a prepared test cluster, record the Git revision and inspect each layer independently.

| Question | Evidence to collect | Completion condition |
| --- | --- | --- |
| Did Argo CD apply the intended revision? | Application revision, sync status and timestamp | The synced revision matches the reviewed commit. |
| Can Kubernetes run the workload? | Deployment conditions, available replicas and pending pod events | The desired replicas are available. Capture the actual scheduling or startup reason before choosing a fix. |
| Does the application path work? | A synthetic storefront request that exercises the catalog, its response and timestamp | The expected catalog content is returned. Record DNS, TLS and direct HTTP checks separately. |
| Was the environment cleaned up? | Inventory of test resources before and after teardown | Record which cluster, load balancer and network resources were removed or intentionally retained. |

For the run record, link the reviewed manifest change, redacted before/after events, observed cause and validation output. Measure recovery from the start of the corrective change through the successful catalog check. Record the result only after the exercise is complete.

## Project metrics and improvements

These figures summarize the delivered setup and supplied implementation evidence. They measure project coverage and verified outcomes; no before-and-after deployment-time, uptime, or cost baseline was provided, so no percentage gains are claimed.

| Metric | Recorded result | Improvement demonstrated |
| --- | --- | --- |
| Terraform reuse | 2 modules: VPC and EKS | Turns infrastructure setup into repeatable, reviewable configuration. |
| Automated review checks | 2 checks configured: Terraform formatting and YAML lint | Adds consistent feedback to pull requests before merge. |
| Kubernetes coverage | 40 workload and service manifests | Keeps the demo components' deployment settings together for review and reuse. |
| GitOps path | 1 Argo CD Application template; automated sync disabled | Provides a review-first path to reconcile manifests to a prepared cluster. |
| Traffic verification | 1 of 3 checks verified: HTTP through the ALB passed; DNS and HTTPS remain unverified | Confirms the tested HTTP route while making remaining validation visible. |
| Workload health visibility | 1 app was `Synced` but `Degraded`, with a pod pending at the final capture | Records health separately from sync status and identifies unfinished recovery work. |
| Infrastructure cleanup | Targeted cleanup completed for the named project resources; domain retained | Reduces exposure to ongoing project-resource charges; this is not an account-wide billing check. |
| Operator documentation | 8 guides covering setup, security, evidence, troubleshooting, and cleanup | Improves handoff by making the operational steps and limits easier to find. |

## Start here

1. Read the [deployment guide](docs/deployment.md) and [Terraform guide](docs/terraform.md) before changing cloud resources.
2. Run the repository's local static checks from the project root:

   ```sh
   terraform fmt -check -recursive infrastructure/terraform
   python -m pip install yamllint==1.35.1
   yamllint -d relaxed .github gitops application/kubernetes
   ```

   These checks validate formatting and YAML. They do not build application images, contact AWS, or deploy anything. GitHub Actions runs these checks for pull requests to `main` or when manually started.
3. Choose the [Terraform path](docs/terraform.md) if you intend to create infrastructure, or the [Kubernetes and Argo CD path](docs/deployment.md#kubernetes-and-argo-cd) for a prepared cluster. Review every plan and manifest diff before any manual apply or sync.

## Application source and images

This repo does not contain Dockerfiles, application build contexts, or an image publishing workflow. Use the [original application repository](https://github.com/ashutoshnagpure21/Ecommerce-Devops-Project) for source and image build instructions. Before deploying, make sure every image referenced by the Kubernetes manifests exists in a registry your cluster can access. In particular, replace `YOUR_DOCKERHUB_USERNAME` and `YOUR_IMAGE_TAG` in the product-catalog deployment. This repository does not build or push that image.

## Configuration to supply

Keep real values in local files and replace the example placeholders for your environment.

| Setting | Template or manifest | What to provide |
| --- | --- | --- |
| AWS region, cluster name, availability zones, and network ranges | `infrastructure/terraform/eks/terraform.tfvars.example` | Copy to local `terraform.tfvars`; choose region-valid zones and non-overlapping CIDRs. |
| State bucket, backend region, and lock-table name | `infrastructure/terraform/backend/backend.hcl.example` and `terraform.tfvars.example` | Use unique names; keep the filled files local. |
| GitHub owner and repository | `gitops/argocd/product-catalog-application.yaml` | Replace `YOUR_GITHUB_USERNAME` with the repository owner. |
| Product-catalog container image | `application/kubernetes/productcatalog/deploy.yaml` | Replace `YOUR_DOCKERHUB_USERNAME` and `YOUR_IMAGE_TAG` with a published image and tag. |

The [security guide](docs/security.md) explains which generated configuration and credentials must stay out of Git.

## Historical implementation status

The results below describe the supplied implementation evidence. They do not mean the AWS environment is still running. Execution timestamps were not included with the handoff.

| Area | Recorded result |
| --- | --- |
| EKS and VPC | EKS was provisioned with Terraform; the ALB controller IRSA trust policy was corrected using the active cluster OIDC issuer. |
| ALB HTTP | The Astronomy Shop responded over HTTP using `curl --resolve`, which bypasses DNS. |
| Public DNS and HTTPS | Not verified. |
| Argo CD | At the final capture, `product-catalog` was `Synced` but `Degraded`, with a new pod pending. A sync status alone did not confirm workload health. |
| Cleanup | Targeted project resources were removed; the registered domain was retained. No account-wide zero-billing check was performed. |

See [implementation evidence](docs/evidence.md), [troubleshooting](docs/troubleshooting.md), and [cleanup](docs/cleanup.md) for details and limits.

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
  TF -. remote state template .-> State[S3 and DynamoDB]
```

The diagram shows the project design and historical run. The EKS cluster and backend resources were cleaned up. The dotted Route 53 path was not verified; the remote-state files here are bootstrap templates.

## Repository map

| Path | Purpose |
| --- | --- |
| `application/kubernetes/` | Kubernetes deployment and service manifests copied from the source project. |
| `application/LICENSE` | Upstream license retained for the copied manifests. |
| `infrastructure/terraform/eks/` | VPC, EKS, and managed node-group Terraform configuration. |
| `infrastructure/terraform/backend/` | Separate S3 state bucket and DynamoDB lock-table bootstrap template. |
| `gitops/argocd/` | Argo CD Application template with automated sync disabled. |
| `docs/` | Setup, architecture, security, verification, troubleshooting, attribution, and cleanup guidance. |

## Documentation

- [Architecture](docs/architecture.md)
- [Deployment steps](docs/deployment.md)
- [Terraform and state](docs/terraform.md)
- [Security and configuration](docs/security.md)
- [Verification evidence](docs/evidence.md)
- [Troubleshooting](docs/troubleshooting.md)
- [Cleanup and cost control](docs/cleanup.md)
- [Attribution and licensing](docs/attribution.md)

Course notes are not redistributed. Review the [attribution and licensing](docs/attribution.md) page before reusing copied materials.

## Safety and cost

GitHub Actions is read-only and does not deploy, create AWS resources, publish images, or edit manifests. Argo CD automated sync is disabled. Terraform apply, cluster changes, and Argo CD sync require a manual operator decision. EKS control planes, worker nodes, NAT gateways, load balancers, and storage can incur charges; check the plan and account before proceeding.
