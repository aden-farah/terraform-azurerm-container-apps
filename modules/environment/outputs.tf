output "resource_group_name" {
  description = "Name of the resource group. Used by app-service and postgres."
  value       = azurerm_resource_group.this.name
}

output "resource_group_id" {
  description = "ID of the resource group. Used as scope for role assignments, e.g. the deploy identity."
  value       = azurerm_resource_group.this.id
}

output "location" {
  description = "Azure region of the environment."
  value       = azurerm_resource_group.this.location
}

output "vnet_id" {
  description = "ID of the VNet. Used by postgres to link its private DNS zone."
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Name of the VNet. Used by postgres to create its own subnet."
  value       = azurerm_virtual_network.this.name
}

output "container_app_environment_id" {
  description = "ID of the Container Apps environment. Used by app-service."
  value       = azurerm_container_app_environment.this.id
}

output "log_analytics_workspace_id" {
  description = "ID of the Log Analytics workspace. Used by app-service for Application Insights."
  value       = azurerm_log_analytics_workspace.this.id
}
