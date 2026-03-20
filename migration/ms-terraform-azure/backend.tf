# Backend remoto en Azure Storage Account
# Descomentar cuando se use en un entorno compartido / CI-CD

# terraform {
#   backend "azurerm" {
#     resource_group_name  = "ms-tfstate-rg"
#     storage_account_name = "mstfstate"
#     container_name       = "tfstate"
#     key                  = "dev.terraform.tfstate"
#   }
# }
