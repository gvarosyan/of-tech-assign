# Innovate Inc. Cloud Architecture (AWS)

## Scope
Application stack:
- Frontend: React SPA
- Backend: Python/Flask REST API
- Database: PostgreSQL
- Platform: Amazon EKS

Design priorities:
- security for sensitive data
- low initial cost with scale path
- high availability and DR posture
- CI/CD-ready delivery model

## 1. Cloud Environment Structure
Use AWS Organizations with 3 accounts:

1. `management`
- IAM Identity Center, org governance, billing
- org-level security services (CloudTrail, GuardDuty, Security Hub)

2. `nonprod`
- dev/test workloads
- one EKS cluster + one RDS PostgreSQL deployment

3. `prod`
- production workloads
- one EKS cluster + one RDS PostgreSQL deployment

Scale path:
- start: `management` + `nonprod` + `prod`
- next: add `preprod` for release validation
- target: `management` + `nonprod` + `preprod` + `prod`
- maturity path: dedicated `security` + `log-archive` accounts (Control Tower pattern)

Why:
- production isolation
- clear billing and ownership
- low startup overhead
- clean path to add `preprod`

## 2. Network Design
Per workload account (`nonprod`, `prod`), use one VPC across 3 AZs:
- 3 public subnets: ALB + NAT
- 3 private app subnets: EKS nodes/pods
- 3 private data subnets: RDS PostgreSQL (no public access)

Traffic flow:
1. User -> Route53 -> CloudFront
2. `/*` -> private S3 bucket (SPA) via OAC
3. `/api/*` -> WAF -> ALB -> EKS ingress -> API pods
4. API -> RDS Proxy -> RDS PostgreSQL

NAT strategy:
- `nonprod`: 1 NAT Gateway (cost)
- `prod`: 3 NAT Gateways (HA)

Network security:
- SG flow: CloudFront/WAF -> ALB SG -> EKS SG -> RDS SG
- Kubernetes NetworkPolicies for pod traffic control
- VPC endpoints for ECR, S3, STS, CloudWatch
- TLS at edge and service boundaries

## 3. Compute Platform (EKS)
Cluster model:
- one EKS cluster per workload account
- managed control plane
- IRSA for pod-level AWS access

Ingress and DNS:
- AWS Load Balancer Controller (ALB Ingress)
- ACM certificates for TLS
- optional ExternalDNS + Route53 automation

Node and scaling strategy:
- managed node group for platform-critical services (on-demand baseline)
- Karpenter for app capacity
- NodePools: `arm64` (Graviton preferred), `amd64` (compatibility)
- spot-first for stateless workloads, on-demand fallback policy
- HPA for pod scaling

Resource allocation:
- namespace isolation by app/domain
- required CPU/memory requests and limits
- quotas, PDBs, topology spread constraints

## 4. Containerization and Deployment
Container strategy:
- Docker multi-stage builds
- multi-arch images (`linux/amd64`, `linux/arm64`)
- immutable tags (`git-sha`)

Registry:
- Amazon ECR per workload account
- scan on push + immutable tags + lifecycle policy

CI/CD and GitOps:
1. GitHub Actions via OIDC role assumption (no long-lived AWS keys)
2. test/lint/security checks
3. build and push images to ECR
4. update GitOps manifests (env overlay/values)
5. promote nonprod -> prod by PR
6. Argo CD syncs to EKS with `RollingUpdate`

## 5. Database
Service choice:
- Amazon RDS for PostgreSQL (Multi-AZ)

Why:
- managed operations
- built-in failover and backups
- private networking and encryption support

Backups, HA, DR:
- Multi-AZ for high availability
- RDS Proxy for connection management
- automated backups + PITR
- AWS Backup retention policies
- optional cross-region snapshot copy

Targets:
- RPO: <= 1 hour (snapshot-copy based DR)
- RTO: hours (restore/failover workflow)
- region outage: restore in secondary region from copied snapshots

## 6. Observability
- CloudWatch Container Insights or Prometheus/Grafana for metrics
- Fluent Bit -> CloudWatch Logs (or OpenSearch)
- OpenTelemetry/X-Ray for tracing
- dashboards for API, ingress, node, and DB health
- alarms: ALB 5xx, p95 latency, RDS CPU/storage, node pressure

## 7. Security Baseline
- least-privilege IAM + IAM Identity Center
- IRSA for pod permissions
- Secrets Manager for sensitive secrets
- KMS encryption for EBS, RDS, backups
- WAF managed rules + rate limiting
- Pod Security Admission `restricted` + non-root defaults
- EKS control plane audit logs enabled and centralized

## 8. High-Level Diagram
Diagram: [`diagram_arch.svg`](diagram_arch.svg)

![Architecture Diagram](diagram_arch.svg)
