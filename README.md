# Passwordless Terraform CI/CD Automation with GitHub Actions & Entra ID OIDC

Enterprise GitOps pipeline deploying Azure infrastructure using **Microsoft Entra ID OpenID Connect (OIDC)** federated credentials—eliminating static client secrets and storage access keys.

## Architecture Diagram

```mermaid
flowchart LR
    Dev[Git Push: main] --> GHA[GitHub Actions Runner]
    GHA -->|1. Request JWT| GH_OIDC[GitHub OIDC]
    GH_OIDC -->|2. Signed Token| GHA
    GHA -->|3. Exchange JWT| Entra[Entra ID App]
    Entra -->|4. Short-Lived RBAC Token| GHA
    GHA --> Plan[Stage 1: Validate & Plan]
    Plan -->|tfplan| Apply[Stage 2: Apply on main]
    Plan <-->|5. Remote State + Lease Lock| State[(Blob: prod.terraform.tfstate)]
    Apply <-->|6. Update State| State
    Apply -->|7. Deploy VNet| Workload[rg-oidc-cicd-workload]
```

## Verification Proof
See [Passwordless GitHub Actions OIDC CI/CD Verification Proof](docs/cicd-verification-proof.md).
