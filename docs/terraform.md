# Terraform layout and state

## What and why

The EKS root composes the VPC and EKS modules under the preserved singular `module/` path. The VPC module creates public/private subnets, internet routing, and NAT gateways. The EKS module creates cluster and node IAM roles, the cluster, and managed node groups. A separate backend bootstrap root creates an encrypted/versioned S3 state bucket and a DynamoDB lock table.

Keeping backend bootstrap separate avoids the circular dependency of needing a remote state bucket before it exists. The S3 backend configuration is intentionally partial: backend settings are supplied outside the normal Terraform variable system.

## Inputs

1. Copy `terraform.tfvars.example` to `terraform.tfvars`; set the region, cluster name, version, and region-valid availability zones.
2. Review the example CIDR ranges for overlap with existing networks.
3. In the backend directory, set `region`, `bucket_name`, and `lock_table_name` in a local `terraform.tfvars` before any bootstrap command.
4. Keep all `.tfvars`, backend configuration files, plans, and state files local. Only the `.example` templates belong in Git.

## Suggested manual sequence

```text
# First, in infrastructure/terraform/backend
terraform init
terraform fmt -check
terraform validate
terraform plan
# Review the plan; apply only by explicit operator choice.

# Then, in infrastructure/terraform/eks
terraform init -backend-config=backend.hcl
terraform fmt -check
terraform validate
terraform plan
# Review the plan; apply only by explicit operator choice.
```

Terraform cannot use ordinary input variables inside a backend block. Replace placeholders in the local `backend.hcl` before `terraform init`. Do not commit real backend settings.

## Cost and cleanup notes

NAT gateways, EKS control planes, and worker nodes can incur charges. The defaults are examples, not cost estimates. The bootstrap bucket uses `prevent_destroy`; remove that protection only after confirming the state is backed up and no workspace still depends on it. See [cleanup](cleanup.md).
