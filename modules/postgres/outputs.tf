output "server_id" {
  description = "ID of the PostgreSQL server."
  value       = azurerm_postgresql_flexible_server.this.id
}

output "server_name" {
  description = "Name of the PostgreSQL server."
  value       = azurerm_postgresql_flexible_server.this.name
}

output "fqdn" {
  description = "Hostname the app connects to. Resolves to a private IP inside the VNet only."
  value       = azurerm_postgresql_flexible_server.this.fqdn
}

output "database_name" {
  description = "Name of the database."
  value       = azurerm_postgresql_flexible_server_database.this.name
}