variable "name" {
  description = "Short name for the environment. Used in resource names, e.g. rg-<name>, cae-<name>."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,23}$", var.name))
    error_message = "name must be 2-24 characters, start with a letter, and only use lowercase letters, numbers and hyphens."
  }
}

variable "location" {
  description = "Azure region, e.g. northeurope."
  type        = string
}

variable "vnet_address_space" {
  description = "Address space for the VNet."
  type        = list(string)
  default     = ["10.0.0.0/16"]

  validation {
    condition     = length(var.vnet_address_space) > 0 && alltrue([for cidr in var.vnet_address_space : can(cidrhost(cidr, 0))])
    error_message = "vnet_address_space must contain at least one valid CIDR range, e.g. 10.0.0.0/16."
  }
}

variable "apps_subnet_prefix" {
  description = "CIDR range for the Container Apps subnet. Must be inside vnet_address_space and /27 or larger."
  type        = string
  default     = "10.0.0.0/23"

  validation {
    condition     = can(cidrhost(var.apps_subnet_prefix, 0)) && try(tonumber(split("/", var.apps_subnet_prefix)[1]) <= 27, false)
    error_message = "apps_subnet_prefix must be a valid CIDR range of /27 or larger, e.g. 10.0.0.0/23."
  }
}

variable "log_retention_days" {
  description = "How many days Log Analytics keeps logs."
  type        = number
  default     = 30

  validation {
    condition     = var.log_retention_days >= 30 && var.log_retention_days <= 730
    error_message = "log_retention_days must be between 30 and 730."
  }
}

variable "tags" {
  description = "Tags added to every resource."
  type        = map(string)
  default     = {}
}