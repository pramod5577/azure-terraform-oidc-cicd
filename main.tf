resource "azurerm_resource_group" "cicd_workload" {
  name     = "rg-oidc-cicd-workload"
  location = "centralindia"
  tags = {
    Environment = "prod"
    ManagedBy   = "GitHub-Actions-OIDC"
    Owner       = "pramod-chougule"
  }
}

resource "azurerm_virtual_network" "cicd_vnet" {
  name                = "vnet-oidc-cicd-01"
  location            = azurerm_resource_group.cicd_workload.location
  resource_group_name = azurerm_resource_group.cicd_workload.name
  address_space       = ["10.20.0.0/16"]
  tags                = azurerm_resource_group.cicd_workload.tags
}

resource "azurerm_subnet" "cicd_subnet" {
  name                 = "snet-cicd-workload"
  resource_group_name  = azurerm_resource_group.cicd_workload.name
  virtual_network_name = azurerm_virtual_network.cicd_vnet.name
  address_prefixes     = ["10.20.1.0/24"]
}

output "resource_group_name" { value = azurerm_resource_group.cicd_workload.name }
output "vnet_id" { value = azurerm_virtual_network.cicd_vnet.id }
