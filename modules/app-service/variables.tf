variable "name" {
  description = "Short name for the app. Used in resource names, e.g. ca-<name>, id-<name>."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,18}[a-z0-9]$", var.name)) && !strcontains(var.name, "--")
    error_message = "name must be 2-20 characters, start with a letter, end with a letter or number, use only lowercase letters, numbers and single hyphens."
  }
}

variable "resource_group_name" {
  description = "Resource group to put the app in. Usually the environment module's resource_group_name."
  type        = string
}

variable "location" {
  description = "Azure region. Usually the environment module's location."
  type        = string
}

variable "container_app_environment_id" {
  description = "ID of the Container Apps environment to run the app in."
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "ID of the Log Analytics workspace that Application Insights stores data in."
  type        = string
}

variable "image" {
  description = "Container image to deploy first, with a pinned tag or digest, e.g. ghcr.io/org/app:1a2b3c4. Later deploys are done by CD."
  type        = string

  validation {
    condition     = can(regex("^[^\\s]+[:@][^\\s]+$", var.image)) && !endswith(var.image, ":latest")
    error_message = "image must include a tag or digest, and the tag cannot be :latest."
  }
}

variable "target_port" {
  description = "Port the container listens on."
  type        = number

  validation {
    condition     = var.target_port >= 1 && var.target_port <= 65535
    error_message = "target_port must be between 1 and 65535."
  }
}

variable "external_ingress" {
  description = "true makes the app reachable from the internet over HTTPS. false keeps it inside the environment."
  type        = bool
  default     = true
}

variable "cpu" {
  description = "CPU cores for the container."
  type        = number
  default     = 0.25

  validation {
    condition     = contains([0.25, 0.5, 0.75, 1, 1.25, 1.5, 1.75, 2], var.cpu)
    error_message = "cpu must be one of 0.25, 0.5, 0.75, 1, 1.25, 1.5, 1.75 or 2."
  }
}

variable "memory" {
  description = "Memory for the container. Must be cpu x 2, e.g. 0.25 cpu = 0.5Gi."
  type        = string
  default     = "0.5Gi"

  validation {
    condition     = contains(["0.5Gi", "1Gi", "1.5Gi", "2Gi", "2.5Gi", "3Gi", "3.5Gi", "4Gi"], var.memory)
    error_message = "memory must be one of 0.5Gi, 1Gi, 1.5Gi, 2Gi, 2.5Gi, 3Gi, 3.5Gi or 4Gi."
  }
}

variable "min_replicas" {
  description = "Minimum number of replicas. 0 lets the app scale to zero when idle."
  type        = number
  default     = 0

  validation {
    condition     = var.min_replicas >= 0 && var.min_replicas <= 10
    error_message = "min_replicas must be between 0 and 10."
  }
}

variable "max_replicas" {
  description = "Maximum number of replicas."
  type        = number
  default     = 3

  validation {
    condition     = var.max_replicas >= 1 && var.max_replicas <= 10
    error_message = "max_replicas must be between 1 and 10."
  }
}

variable "concurrent_requests" {
  description = "Concurrent requests per replica before scaling out."
  type        = number
  default     = 10

  validation {
    condition     = var.concurrent_requests >= 1
    error_message = "concurrent_requests must be at least 1."
  }
}

variable "env" {
  description = "Plain environment variables. Don't put secrets here."
  type        = map(string)
  default     = {}
}

variable "secrets" {
  description = "Secret environment variables, stored as Container Apps secrets. Key is the env var name."
  type        = map(string)
  default     = {}
  sensitive   = true

  validation {
    condition     = alltrue([for k in keys(var.secrets) : can(regex("^[A-Z][A-Z0-9_]*$", k))])
    error_message = "secrets keys must be env var names in UPPER_SNAKE_CASE, e.g. API_KEY."
  }
}

variable "liveness_path" {
  description = "HTTP path for the liveness probe, e.g. /health. null turns the probe off."
  type        = string
  default     = null
}

variable "readiness_path" {
  description = "HTTP path for the readiness probe, e.g. /ready. null turns the probe off."
  type        = string
  default     = null
}

variable "job" {
  description = "Optional manual job that runs with the app's image, e.g. database migrations. null means no job."
  type = object({
    command         = list(string)
    timeout_seconds = optional(number, 300)
  })
  default = null

  validation {
    condition     = var.job == null ? true : length(var.job.command) > 0 && var.job.timeout_seconds >= 60 && var.job.timeout_seconds <= 3600
    error_message = "job.command must not be empty, and job.timeout_seconds must be between 60 and 3600."
  }
}

variable "alert_email" {
  description = "Email that gets an alert when requests fail. null means no alert."
  type        = string
  default     = null

  validation {
    condition     = var.alert_email == null || can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.alert_email))
    error_message = "alert_email must be a valid email address or null."
  }
}

variable "tags" {
  description = "Tags added to every resource."
  type        = map(string)
  default     = {}
}