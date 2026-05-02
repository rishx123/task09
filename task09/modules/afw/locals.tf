locals {
  fw_subnet_name = "AzureFirewallSubnet"

  app_protocols = [
    { port = 80,  type = "Http" },
    { port = 443, type = "Https" }
  ]

  network_rules = {
    outbound = {
      source = ["10.0.0.0/16"]
    }
  }
}