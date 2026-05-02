variable "location" {
  default = "East US"
}

variable "rg_name" {
  default = "cmtr-lye32no2-mod9-rg"
}

variable "vnet_name" {
  default = "cmtr-lye32no2-mod9-vnet"
}

variable "aks_subnet_name" {
  default = "aks-snet"
}

variable "aks_loadbalancer_ip" {
  description = "AKS LoadBalancer Public IP"
}