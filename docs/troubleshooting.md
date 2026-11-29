# Troubleshooting notes

## ALB controller cannot assume its IAM role

**Observed symptom:** the AWS Load Balancer Controller lacked the expected AWS permissions when installed through IRSA.

**Resolution recorded:** align the IAM role trust policy with the OIDC issuer for the active EKS cluster and the controller service-account subject. OIDC issuer IDs and role ARNs are cluster/account-specific; discover them for the target cluster rather than reusing old values.

**Verify:** inspect the role trust policy, service-account annotation, controller logs, and the controller's ability to reconcile an ingress. Do not publish the actual issuer ID or role ARN.

## ALB response without public DNS

**Observed check:** `curl --resolve` successfully reached the Astronomy Shop over HTTP. This directs a request to a selected address while retaining the intended host header; it does not prove public DNS propagation or HTTPS.

**Verify separately:** DNS record target, ALB listener, security-group rules, target health, certificate, and HTTPS redirect/listener behavior.

## Argo CD reports Synced but Degraded

**Observed final state:** the product-catalog app was `Synced` but `Degraded`, with a new pod still pending. A successful sync is a manifest comparison result, not a readiness result.

**Triage:** inspect the pending pod's events, image reference and pull status, resource requests, scheduling constraints, readiness probes, and recent application logs. Recheck health after the cause is corrected; no recovery was confirmed in the supplied final evidence.
