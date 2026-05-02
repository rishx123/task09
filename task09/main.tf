data "azurerm_resource_group" "rg" {
  name = var.rg_name
}

data "azurerm_virtual_network" "vnet" {
  name                = var.vnet_name
  resource_group_name = var.rg_name
}

module "afw" {
  source = "./modules/afw"

  rg_name       = var.rg_name
  location      = var.location
  vnet_name     = var.vnet_name
  aks_subnet    = var.aks_subnet_name
  lb_ip         = var.aks_loadbalancer_ip
  prefix        = local.prefix
}