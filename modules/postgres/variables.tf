variable "name" {
  description = "Short name for the database server. Used in resource names, e.g. psql-<name>-<suffix>."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,18}[a-z0-9]$", var.name)) && !strcontains(var.name, "--")
    error_message = "name must be 2-20 characters, start with a letter, end with a letter or number, use only lowercase letters, numbers and single hyphens."
  }
}

variable "resource_group_name" {
  description = "Resource group for the server. Must be the same resource group as the VNet."
  type        = string
}

variable "location" {
  description = "Azure region. Usually the environment module's location."
  type        = string
}

variable "vnet_id" {
  description = "ID of the VNet. The private DNS zone is linked to it."
  type        = string
}

variable "vnet_name" {
  description = "Name of the VNet. The database subnet is created inside it."
  type        = string
}

variable "subnet_prefix" {
  description = "CIDR range for the database subnet. Must be inside the VNet and not overlap other subnets."
  type        = string
  default     = "10.0.2.0/24"

  validation {
    condition     = can(cidrhost(var.subnet_prefix, 0))
    error_message = "subnet_prefix must be a valid CIDR range, e.g. 10.0.2.0/24."
  }
}

variable "database_name" {
  description = "Name of the database to create."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9_]{0,62}$", var.database_name))
    error_message = "database_name must start with a letter and only use lowercase letters, numbers and underscores."
  }
}

variable "entra_admin" {
  description = "Entra ID identity that is the database admin, e.g. the migration job's managed identity. There is no password admin."
  type = object({
    object_id      = string
    principal_name = string
    principal_type = optional(string, "ServicePrincipal")
  })

  validation {
    condition     = contains(["User", "Group", "ServicePrincipal"], var.entra_admin.principal_type)
    error_message = "entra_admin.principal_type must be User, Group or ServicePrincipal."
  }
}

variable "postgres_version" {
  description = "PostgreSQL major version."
  type        = string
  default     = "16"

  validation {
    condition     = contains(["15", "16", "17"], var.postgres_version)
    error_message = "postgres_version must be 15, 16 or 17."
  }
}

variable "sku_name" {
  description = "Server size. B_Standard_B1ms is the cheapest."
  type        = string
  default     = "B_Standard_B1ms"
}

variable "storage_mb" {
  description = "Storage size in MB."
  type        = number
  default     = 32768
}

variable "backup_retention_days" {
  description = "How many days backups are kept."
  type        = number
  default     = 7

  validation {
    condition     = var.backup_retention_days >= 7 && var.backup_retention_days <= 35
    error_message = "backup_retention_days must be between 7 and 35."
  }
}

variable "tags" {
  description = "Tags added to every resource."
  type        = map(string)
  default     = {}
}