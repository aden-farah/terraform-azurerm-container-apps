output "app_url" {
  description = "HTTPS URL of the app."
  value       = "https://${azurerm_container_app.this.ingress[0].fqdn}"
}

output "container_app_name" {
  description = "Name of the Container App. Used by CD to deploy new images."
  value       = azurerm_container_app.this.name
}

output "app_identity_name" {
  description = "Name of the app's managed identity. Used to create its database role."
  value       = azurerm_user_assigned_identity.app.name
}

output "app_identity_client_id" {
  description = "Client ID of the app's managed identity. The app uses it to get tokens."
  value       = azurerm_user_assigned_identity.app.client_id
}

output "app_identity_principal_id" {
  description = "Principal ID of the app's managed identity. Used for role assignments."
  value       = azurerm_user_assigned_identity.app.principal_id
}

output "job_name" {
  description = "Name of the job, or null if there is no job."
  value       = one(azurerm_container_app_job.this[*].name)
}

output "job_identity_name" {
  description = "Name of the job's managed identity, or null if there is no job."
  value       = one(azurerm_user_assigned_identity.job[*].name)
}

output "job_identity_client_id" {
  description = "Client ID of the job's managed identity, or null if there is no job."
  value       = one(azurerm_user_assigned_identity.job[*].client_id)
}

output "job_identity_principal_id" {
  description = "Principal ID of the job's managed identity, or null if there is no job."
  value       = one(azurerm_user_assigned_identity.job[*].principal_id)
}