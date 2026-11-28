# Passwordless GitHub Actions OIDC CI/CD Verification Proof

Verified live on Azure (Central India) via GitHub Actions workflow (Azure Terraform OIDC CI/CD):

1. **Zero-Secret OIDC Authentication:** Authenticated to Entra ID with federated credentials (id-token: write)—zero static secrets.
2. **Two-Stage Pipeline Execution (1m 47s total):**
   - Terraform Validate & Plan (36s): fmt -check, remote state init (use_azuread_auth = true), validate, plan, and tfplan upload.
   - Terraform Apply to Azure (1m 4s): Downloaded tfplan and applied infrastructure on main.
3. **Cloud & Remote State Verification:**
   - Provisioned rg-oidc-cicd-workload and vnet-oidc-cicd-01 (10.20.0.0/16) in centralindia (Succeeded).
   - Stored and unlocked prod.terraform.tfstate (4974 bytes) in Azure Blob Storage (sttfstateoidc22528/tfstate).
