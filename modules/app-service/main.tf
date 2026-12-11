locals {
  # Env var name -> Container Apps secret name (lowercase, hyphens)
  secret_names = { for k in nonsensitive(keys(var.secrets)) : k => lower(replace(k, "_", "-")) }
}

resource "azurerm_user_assigned_identity" "app" {
  name                = "id-${var.name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_container_app" "this" {
  name                         = "ca-${var.name}"
  container_app_environment_id = var.container_app_environment_id
  resource_group_name          = var.resource_group_name
  revision_mode                = "Single"
  workload_profile_name        = "Consumption"
  tags                         = var.tags

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.app.id]
  }

  dynamic "secret" {
    for_each = local.secret_names
    content {
      name  = secret.value
      value = var.secrets[secret.key]
    }
  }

  ingress {
    external_enabled           = var.external_ingress
    target_port                = var.target_port
    allow_insecure_connections = false

    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  template {
    min_replicas = var.min_replicas
    max_replicas = var.max_replicas

    http_scale_rule {
      name                = "http-concurrency"
      concurrent_requests = tostring(var.concurrent_requests)
    }

    container {
      name   = "app"
      image  = var.image
      cpu    = var.cpu
      memory = var.memory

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

      dynamic "liveness_probe" {
        for_each = var.liveness_path == null ? [] : [var.liveness_path]
        content {
          transport = "HTTP"
          port      = var.target_port
          path      = liveness_probe.value
        }
      }

      dynamic "readiness_probe" {
        for_each = var.readiness_path == null ? [] : [var.readiness_path]
        content {
          transport = "HTTP"
          port      = var.target_port
          path      = readiness_probe.value
        }
      }
    }
  }

  lifecycle {
    # CD deploys new images, Terraform only sets the first one
    ignore_changes = [template[0].container[0].image]

    precondition {
      condition     = var.min_replicas <= var.max_replicas
      error_message = "min_replicas must be less than or equal to max_replicas."
    }
  }
}