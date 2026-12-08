variable "location" {
  description = "Azure region for the state storage."
  type        = string
  default     = "northeurope"
}

variable "tags" {
  description = "Tags added to every resource."
  type        = map(string)
  default = {
    project    = "terraform-azurerm-container-apps"
    purpose    = "terraform-state"
    managed_by = "terraform"
  }
}