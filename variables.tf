variable "role_definitions" {
  description = <<EOT
Map of role_definitions, attributes below
Required:
    - name
    - scope
Optional:
    - assignable_scopes
    - description
    - role_definition_id
    - permissions (block):
        - actions (optional)
        - data_actions (optional)
        - not_actions (optional)
        - not_data_actions (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    name               = string
    scope              = string
    assignable_scopes  = optional(list(string))
    description        = optional(string)
    role_definition_id = optional(string)
    permissions = optional(list(object({
      actions          = optional(list(string))
      data_actions     = optional(set(string))
      not_actions      = optional(list(string))
      not_data_actions = optional(set(string))
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.role_definitions : (
        v.role_definition_id == null || (can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", v.role_definition_id)))
      )
    ])
    error_message = "must be a valid UUID"
  }
  validation {
    condition = alltrue([
      for k, v in var.role_definitions : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.role_definitions : (
        anytrue([for p in ["/subscriptions/", "/providers/Microsoft.Management/managementGroups/"] : startswith(v.scope, p)])
      )
    ])
    error_message = "must start with one of the allowed prefixes"
  }
  validation {
    condition = alltrue([
      for k, v in var.role_definitions : (
        v.description == null || (length(v.description) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

