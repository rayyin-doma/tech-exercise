# platform-infra

Terraform for platform and application Azure resources.

- `modules/` shared modules
- `envs/<env>/` one root module per environment, one state file per root (azurerm backend)

## Workflow

1. Open a PR. CI runs `terraform fmt -check`, `validate`, and posts `terraform plan` as a PR comment.
2. A platform engineer reviews the plan and approves.
3. On merge to `main`, the pipeline runs `terraform apply` for the changed environments using the
   pipeline's service principal (OIDC federated, `Contributor` + `User Access Administrator`).
