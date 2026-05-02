variable "location" {
  type        = string
  description = "Azure region"
}

variable "rg_name" {
  type        = string
  description = "Resource group name"
}

variable "vnet_name" {
  type        = string
  description = "Virtual network name"
}

variable "aks_subnet_name" {
  type        = string
  description = "AKS subnet name"
}

variable "aks_loadbalancer_ip" {
  type        = string
  description = "AKS LoadBalancer Public IP"
}