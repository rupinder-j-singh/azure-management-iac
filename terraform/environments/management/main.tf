# ============================================================
# Management Environment — Provider and Backend
# ============================================================

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-rs-tfstate-mgmt-uks-p-001"
    storage_account_name = "strsmangtfstateuksp01"
    container_name       = "tfstate"
    key                  = "management/terraform.tfstate"
    use_azuread_auth     = true
  }
}

provider "azurerm" {
  features {}
  subscription_id                 = var.subscription_id
  resource_provider_registrations = "none"
}