variable "workload" {
  description = "Workload name, e.g. statements-api"
  type        = string
}

variable "environment" {
  description = "Environment short name, e.g. dev or prod"
  type        = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "oidc_issuer_url" {
  description = "OIDC issuer URL of the AKS cluster that will present the service account token"
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace of the service account"
  type        = string
}

variable "service_account" {
  description = "Kubernetes service account name"
  type        = string
}

variable "role_assignments" {
  description = "Azure RBAC role assignments for the identity, keyed by a static label"
  type = map(object({
    scope = string
    role  = string
  }))
  default = {}
}

variable "tags" {
  type    = map(string)
  default = {}
}
