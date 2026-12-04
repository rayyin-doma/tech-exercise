output "client_id" {
  description = "Set as azure.workload.identity/client-id on the Kubernetes service account"
  value       = azurerm_user_assigned_identity.this.client_id
}

output "principal_id" {
  value = azurerm_user_assigned_identity.this.principal_id
}
