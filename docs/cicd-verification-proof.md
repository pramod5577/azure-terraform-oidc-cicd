# Passwordless Terraform CI/CD Automation with GitHub Actions & Entra ID OIDC

Enterprise GitOps pipeline deploying Azure infrastructure using **Microsoft Entra ID OpenID Connect (OIDC)** federated credentials—completely eliminating static service principal secrets (`ARM_CLIENT_SECRET`) and storage access keys from GitHub.

## Architecture Diagram

```mermaid
flowchart LR
    Dev["Engineer / Git Push<br/>(main branch)"] --> GHA["GitHub Actions Runner<br/>(ubuntu-latest)"]

    subgraph OIDC["Zero-Secret OIDC Federation"]
        GHA -- "1. Request JWT (id-token: write)" --> GH_OIDC["GitHub OIDC Provider"]
        GH_OIDC -- "2. Signed OIDC Token" --> GHA
        GHA -- "3. Exchange JWT (api://AzureADTokenExchange)" --> Entra["Microsoft Entra ID<br/>App: sp-github-oidc-terraform"]
        Entra -- "4. Short-Lived RBAC Token" --> GHA
    end

    subgraph Stage1["Stage 1: Validate & Plan (36s)"]
        GHA --> Plan["fmt -check → init → validate → plan"]
        Plan -- "Upload tfplan" --> Artifact[("GitHub Artifact<br/>(tfplan)")]
    end

    subgraph Stage2["Stage 2: Apply on main (1m 4s)"]
        Artifact -- "Download tfplan" --> Apply["terraform apply -auto-approve"]
    end

    subgraph Azure["Azure Subscription: MytestLab (Central India)"]
        Plan <-- "5. Remote State + Lease Lock<br/>(use_azuread_auth = true)" --> State[("Storage: sttfstateoidc22528<br/>Container: tfstate/prod.terraform.tfstate")]
        Apply <-- "6. Update State" --> State
        Apply -- "7. Provision Infrastructure<br/>(Contributor RBAC)" --> Workload["rg-oidc-cicd-workload<br/>vnet-oidc-cicd-01 (10.20.0.0/16)"]
    end

# 1. Save verification proof to GitHub repo
New-Item -ItemType Directory -Force -Path "docs" | Out-Null
@'
# Passwordless GitHub Actions OIDC CI/CD Verification Proof

Verified live on Azure (`Central India`) via GitHub Actions workflow (`Azure Terraform OIDC CI/CD`):

1. **Zero-Secret OIDC Authentication:** Authenticated to Microsoft Entra ID (`api://AzureADTokenExchange`) with federated credentials (`id-token: write`)—zero static client secrets stored in GitHub.
2. **Two-Stage Pipeline Execution (`1m 47s` total):**
   - `Terraform Validate & Plan` (`36s`): `terraform fmt -check`, remote state `init` with `use_azuread_auth = true`, `validate`, `plan`, and `tfplan` artifact upload.
   - `Terraform Apply to Azure` (`1m 4s`): Downloaded `tfplan` and applied infrastructure automatically on `main`.
3. **Cloud & Remote State Verification:**
   - Provisioned `rg-oidc-cicd-workload` and `vnet-oidc-cicd-01` (`10.20.0.0/16`) in `centralindia` (`ProvisioningState: Succeeded`).
   - Stored and released lease lock on `prod.terraform.tfstate` (`4974` bytes, `unlocked`) inside Azure Blob Storage (`sttfstateoidc22528/tfstate`).
