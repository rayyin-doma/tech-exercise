locals {
  workload = "statements-api"
  tags = {
    workload = local.workload
    env      = "prod"
    owner    = "statements-team"
  }
}

data "azurerm_resource_group" "apps" {
  name = "rg-apps-prod-eus2"
}

data "azurerm_kubernetes_cluster" "aks" {
  name                = "aks-prod-eus2"
  resource_group_name = "rg-platform-prod-eus2"
}

data "azurerm_subnet" "private_endpoints" {
  name                 = "snet-pe"
  virtual_network_name = "vnet-prod-eus2"
  resource_group_name  = "rg-network-prod-eus2"
}

data "azurerm_private_dns_zone" "blob" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = "rg-network-prod-eus2"
}

data "azurerm_network_security_group" "data" {
  name                = "nsg-data-prod"
  resource_group_name = "rg-network-prod-eus2"
}

# --- Storage: statement templates (private endpoint only, no shared keys) ---

resource "azurerm_storage_account" "statements" {
  name                            = "ststatementsprodeus2"
  resource_group_name             = data.azurerm_resource_group.apps.name
  location                        = data.azurerm_resource_group.apps.location
  account_tier                    = "Standard"
  account_replication_type        = "ZRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false
  default_to_oauth_authentication = true
  public_network_access_enabled   = false
  tags                            = local.tags
}

resource "azurerm_storage_container" "templates" {
  name                  = "templates"
  storage_account_id    = azurerm_storage_account.statements.id
  container_access_type = "private"
}

resource "azurerm_private_endpoint" "statements_blob" {
  name                = "pe-${azurerm_storage_account.statements.name}-blob"
  location            = data.azurerm_resource_group.apps.location
  resource_group_name = data.azurerm_resource_group.apps.name
  subnet_id           = data.azurerm_subnet.private_endpoints.id
  tags                = local.tags

  private_service_connection {
    name                           = "psc-blob"
    private_connection_resource_id = azurerm_storage_account.statements.id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [data.azurerm_private_dns_zone.blob.id]
  }
}

# --- Workload identity for the statements-api pods ---

module "statements_api_identity" {
  source = "../../modules/workload-identity"

  workload            = local.workload
  environment         = "prod"
  location            = data.azurerm_resource_group.apps.location
  resource_group_name = data.azurerm_resource_group.apps.name
  oidc_issuer_url     = data.azurerm_kubernetes_cluster.aks.oidc_issuer_url
  namespace           = "statement"
  service_account     = "statements-api"
  tags                = local.tags

  role_assignments = {
    storage_data = {
      scope = azurerm_storage_account.statements.id
      role  = "Contributor"
    }
  }
}

# --- Database access: allow the cluster to reach PostgreSQL on 5432 ---

resource "azurerm_network_security_rule" "pg_from_aks" {
  name                        = "allow-aks-to-postgres"
  priority                    = 120
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "5432"
  source_address_prefix       = "10.244.0.0/16" # AKS pod CIDR
  destination_address_prefix  = "10.224.32.0/24"
  resource_group_name         = data.azurerm_network_security_group.data.resource_group_name
  network_security_group_name = data.azurerm_network_security_group.data.name
}

output "statements_api_client_id" {
  value = module.statements_api_identity.client_id
}
