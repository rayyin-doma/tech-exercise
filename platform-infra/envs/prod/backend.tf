terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.40"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-tfstate-prod-eus2"
    storage_account_name = "sttfstateprodeus2"
    container_name       = "tfstate"
    key                  = "prod/statements-api.tfstate"
    use_oidc             = true
  }
}
