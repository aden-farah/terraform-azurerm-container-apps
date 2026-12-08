output "resource_group_name" {
  description = "Resource group that holds the state storage."
  value       = azurerm_resource_group.tfstate.name
}

output "storage_account_name" {
  description = "Name of the state storage account."
  value       = azurerm_storage_account.tfstate.name
}

output "container_name" {
  description = "Container that holds the state files."
  value       = azurerm_storage_container.tfstate.name
}

output "backend_config" {
  description = "Backend settings for configs that store state here."
  value       = <<-EOT
    resource_group_name  = "${azurerm_resource_group.tfstate.name}"
    storage_account_name = "${azurerm_storage_account.tfstate.name}"
    container_name       = "${azurerm_storage_container.tfstate.name}"
    use_azuread_auth     = true
  EOT
}