locals {
  workload = "statements-api"
  tags = {
    workload = local.workload
    env      = "dev"
    owner    = "statements-team"
  }
}

data "azurerm_resource_group" "apps" {
  name = "rg-apps-dev-eus2"
}

data "azurerm_kubernetes_cluster" "aks" {
  name                = "aks-dev-eus2"
  resource_group_name = "rg-platform-dev-eus2"
}

resource "azurerm_storage_account" "statements" {
  name                            = "ststatementsdeveus2"
  resource_group_name             = data.azurerm_resource_group.apps.name
  location                        = data.azurerm_resource_group.apps.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  default_to_oauth_authentication = true
  tags                            = local.tags
}

resource "azurerm_storage_container" "templates" {
  name                  = "templates"
  storage_account_id    = azurerm_storage_account.statements.id
  container_access_type = "private"
}

module "statements_api_identity" {
  source = "../../modules/workload-identity"

  workload            = local.workload
  environment         = "dev"
  location            = data.azurerm_resource_group.apps.location
  resource_group_name = data.azurerm_resource_group.apps.name
  oidc_issuer_url     = data.azurerm_kubernetes_cluster.aks.oidc_issuer_url
  namespace           = "statements"
  service_account     = "statements-api"
  tags                = local.tags

  role_assignments = {
    storage_data = {
      scope = azurerm_storage_account.statements.id
      role  = "Storage Blob Data Contributor"
    }
  }
}

output "statements_api_client_id" {
  value = module.statements_api_identity.client_id
}
