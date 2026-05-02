variable "rg_name" {
  type        = string
  description = "Resource group name"
}

variable "location" {
  type        = string
  description = "Azure region"
}

variable "vnet_name" {
  type        = string
  description = "VNet name"
}

variable "aks_subnet" {
  type        = string
  description = "AKS subnet name"
}

variable "lb_ip" {
  type        = string
  description = "AKS LoadBalancer IP"
}

variable "prefix" {
  type        = string
  description = "Naming prefix"
}