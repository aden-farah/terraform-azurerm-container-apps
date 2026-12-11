# Separate identity: the job owns the schema, the app only reads/writes rows
resource "azurerm_user_assigned_identity" "job" {
  count = var.job == null ? 0 : 1

  name                = "id-${var.name}-job"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_container_app_job" "this" {
  count = var.job == null ? 0 : 1

  name                         = "caj-${var.name}-job"
  location                     = var.location
  resource_group_name          = var.resource_group_name
  container_app_environment_id = var.container_app_environment_id
  workload_profile_name        = "Consumption"
  replica_timeout_in_seconds   = var.job.timeout_seconds
  replica_retry_limit          = 1
  tags                         = var.tags

  manual_trigger_config {
    parallelism              = 1
    replica_completion_count = 1
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.job[0].id]
  }

  dynamic "secret" {
    for_each = local.secret_names
    content {
      name  = secret.value
      value = local.all_secrets[secret.key]
    }
  }

  template {
    container {
      name    = "job"
      image   = var.image
      cpu     = var.cpu
      memory  = var.memory
      command = var.job.command

      dynamic "env" {
        for_each = var.env
        content {
          name  = env.key
          value = env.value
        }
      }

      dynamic "env" {
        for_each = local.secret_names
        content {
          name        = env.key
          secret_name = env.value
        }
      }
    }
  }

  lifecycle {
    # CD updates the job image together with the app
    ignore_changes = [template[0].container[0].image]
  }
}
