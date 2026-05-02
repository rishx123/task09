resource "azurerm_subnet" "fw_subnet" {
  name                 = local.fw_subnet_name
  resource_group_name  = var.rg_name
  virtual_network_name = var.vnet_name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "fw_pip" {
  name                = "${var.prefix}-pip"
  location            = var.location
  resource_group_name = var.rg_name
  allocation_method   = "Static"
  sku                 = "Standard"

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_firewall" "fw" {
  name                = "${var.prefix}-afw"
  location            = var.location
  resource_group_name = var.rg_name

  sku_name = "AZFW_VNet"
  sku_tier = "Standard"

  ip_configuration {
    name                 = "fw-config"
    subnet_id            = azurerm_subnet.fw_subnet.id
    public_ip_address_id = azurerm_public_ip.fw_pip.id
  }
}

resource "azurerm_route_table" "rt" {
  name                = "${var.prefix}-rt"
  location            = var.location
  resource_group_name = var.rg_name
}

resource "azurerm_route" "default_route" {
  name                   = "default-route"
  resource_group_name    = var.rg_name
  route_table_name       = azurerm_route_table.rt.name
  address_prefix         = "0.0.0.0/0"
  next_hop_type          = "VirtualAppliance"
  next_hop_in_ip_address = azurerm_firewall.fw.ip_configuration[0].private_ip_address
}

data "azurerm_subnet" "aks" {
  name                 = var.aks_subnet
  virtual_network_name = var.vnet_name
  resource_group_name  = var.rg_name
}

resource "azurerm_subnet_route_table_association" "assoc" {
  subnet_id      = data.azurerm_subnet.aks.id
  route_table_id = azurerm_route_table.rt.id
}

resource "azurerm_firewall_application_rule_collection" "app_rule" {
  name                = "app-rule"
  azure_firewall_name = azurerm_firewall.fw.name
  resource_group_name = var.rg_name
  priority            = 100
  action              = "Allow"

  rule {
    name = "allow-web"

    source_addresses = ["*"]

    target_fqdns = ["*"]

    protocol {
      port = 80
      type = "Http"
    }

    protocol {
      port = 443
      type = "Https"
    }
  }
}

resource "azurerm_firewall_network_rule_collection" "net_rule" {
  name                = "net-rule"
  azure_firewall_name = azurerm_firewall.fw.name
  resource_group_name = var.rg_name
  priority            = 200
  action              = "Allow"

  rule {
    name = "allow-all-outbound"

    source_addresses      = ["10.0.0.0/16"]
    destination_addresses = ["*"]
    destination_ports     = ["*"]
    protocols             = ["TCP", "UDP"]
  }
}

resource "azurerm_firewall_nat_rule_collection" "nat_rule" {
  name                = "nat-rule"
  azure_firewall_name = azurerm_firewall.fw.name
  resource_group_name = var.rg_name
  priority            = 300
  action              = "Dnat"

  rule {
    name = "nginx-dnat"

    source_addresses = ["*"]
    destination_ports = ["80"]

    destination_addresses = [
      azurerm_public_ip.fw_pip.ip_address
    ]

    translated_address = var.lb_ip
    translated_port    = "80"

    protocols = ["TCP"]
  }
}