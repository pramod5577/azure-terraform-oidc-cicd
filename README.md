# Passwordless Terraform CI/CD Automation with GitHub Actions & Entra ID OIDC

Enterprise GitOps pipeline deploying Azure infrastructure using **Microsoft Entra ID OpenID Connect (OIDC)** federated credentials—completely eliminating static service principal secrets (`ARM_CLIENT_SECRET`) from GitHub.

## Key Engineering Highlights
- **Zero-Secret OIDC Federation:** GitHub Actions requests a short-lived JWT token (`id-token: write`) and exchanges it with Entra ID (`api://AzureADTokenExchange`) for temporary Azure RBAC tokens.
- **Remote State & Lease Locking:** Stores Terraform state in Azure Blob Storage (`use_oidc = true`) with native blob lease locking to prevent concurrent state corruption.
- **Two-Stage Plan/Apply Pipeline:** Separates `terraform fmt -check`, `validate`, and `plan` (artifact upload) from `terraform apply` on `main`.

## Verification Proof
See [Passwordless GitHub Actions OIDC CI/CD Verification Proof](docs/cicd-verification-proof.md).
