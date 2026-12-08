terraform {
  required_version = ">= 1.7"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.9"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }

  # No backend block: bootstrap state stays local
}

provider "azurerm" {
  features {}

  # Shared keys are disabled, so storage calls use Entra ID
  storage_use_azuread = true

  # subscription_id is read from ARM_SUBSCRIPTION_ID
}