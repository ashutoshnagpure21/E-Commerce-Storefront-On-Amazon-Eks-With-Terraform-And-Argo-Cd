# AWS cleanup and cost control

## Historical cleanup record

The project handoff reports targeted cleanup of the S3/DynamoDB Terraform backend, EKS cluster, EC2/EBS resources, ALB, Route 53 hosted zone, ALB IAM role/policy, and EKS OIDC provider. A CloudFormation termination-protection issue was resolved as part of that cleanup. The registered domain was retained.

This is a targeted project cleanup record, not proof that the AWS account has no other resources or charges.

## Before cleaning a future environment

1. Confirm the AWS account and region in the active CLI session.
2. Inventory Terraform state, EKS clusters, load balancers, target groups, NAT gateways, EBS volumes/snapshots, IAM roles, OIDC providers, hosted zones, and CloudFormation stacks.
3. Back up Terraform state and verify it can be read before deleting its backend.
4. Remove dependent workloads and load balancers before the cluster; verify each resource has actually disappeared.
5. Remove backend protection only after state is no longer needed. Empty and delete the bucket and lock table only after a separate review.
6. Check billing and Cost Explorer after cleanup. A delay in billing data means the result is not immediate.

No cleanup script with account-specific identifiers is included. Review every deletion in the AWS console or CLI before executing it.
