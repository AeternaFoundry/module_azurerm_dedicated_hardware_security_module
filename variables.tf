variable "dedicated_hardware_security_modules" {
  description = <<EOT
Map of dedicated_hardware_security_modules, attributes below
Required:
    - location
    - name
    - resource_group_name
    - sku_name
    - network_profile (block):
        - network_interface_private_ip_addresses (required)
        - subnet_id (required)
Optional:
    - stamp_id
    - tags
    - zones
    - management_network_profile (block):
        - network_interface_private_ip_addresses (required)
        - subnet_id (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location            = string
    name                = string
    resource_group_name = string
    sku_name            = string
    stamp_id            = optional(string)
    tags                = optional(map(string))
    zones               = optional(set(string))
    network_profile = object({
      network_interface_private_ip_addresses = set(string)
      subnet_id                              = string
    })
    management_network_profile = optional(object({
      network_interface_private_ip_addresses = set(string)
      subnet_id                              = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.dedicated_hardware_security_modules : (
        (can(regex("^[a-zA-Z][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$", v.name))) && (!can(regex("(--)", v.name)))
      )
    ])
    error_message = "all of: must be between 3 and 24 alphanumeric characters. It must begin with a letter, end with a letter or digit; must not contain any consecutive hyphens"
  }
  validation {
    condition = alltrue([
      for k, v in var.dedicated_hardware_security_modules : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.dedicated_hardware_security_modules : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.dedicated_hardware_security_modules : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.dedicated_hardware_security_modules : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.dedicated_hardware_security_modules : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.dedicated_hardware_security_modules : (
        contains(["payShield10K_LMK1_CPS60", "payShield10K_LMK1_CPS250", "payShield10K_LMK1_CPS2500", "payShield10K_LMK2_CPS60", "payShield10K_LMK2_CPS250", "payShield10K_LMK2_CPS2500", "SafeNet Luna Network HSM A790"], v.sku_name)
      )
    ])
    error_message = "must be one of: \"payShield10K_LMK1_CPS60\", \"payShield10K_LMK1_CPS250\", \"payShield10K_LMK1_CPS2500\", \"payShield10K_LMK2_CPS60\", \"payShield10K_LMK2_CPS250\", \"payShield10K_LMK2_CPS2500\", \"SafeNet Luna Network HSM A790\""
  }
  validation {
    condition = alltrue([
      for k, v in var.dedicated_hardware_security_modules : (
        can(regex("^(/[^/]+/[^/]+)+$", v.network_profile.subnet_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.dedicated_hardware_security_modules : (
        v.management_network_profile == null || (can(regex("^(/[^/]+/[^/]+)+$", v.management_network_profile.subnet_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.dedicated_hardware_security_modules : (
        v.stamp_id == null || (contains(["stamp1", "stamp2"], v.stamp_id))
      )
    ])
    error_message = "must be one of: \"stamp1\", \"stamp2\""
  }
  validation {
    condition = alltrue([
      for k, v in var.dedicated_hardware_security_modules : (
        v.zones == null || (alltrue([for x in v.zones : length(x) > 0]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.dedicated_hardware_security_modules : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 7 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

