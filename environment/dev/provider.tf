terraform {
    backend "azurerm" {
        resource_group_name  = "rg-nextops"
        storage_account_name = "stgnextops001"
        container_name       = "stgaccount101"
        key                  = "dev.terraform.tfstate"
    }
  required_providers {
    azurerm = {
        source = "hashicorp/azurerm"
        version = "5.16.0"
    }
  }
}
provider "azurerm" {
  features {}
}