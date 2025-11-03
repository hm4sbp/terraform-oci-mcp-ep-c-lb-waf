# Required Variables
variable "compartment_id" {
  description = "The OCID of the compartment in which to create the load balancer"
  type        = string
}

variable "display_name" {
  description = "A user-friendly name for the load balancer"
  type        = string
}

variable "shape" {
  description = "The shape of the load balancer"
  type        = string
  default     = "flexible"
  
  validation {
    condition = contains([
      "10Mbps", "100Mbps", "400Mbps", "8000Mbps", "flexible"
    ], var.shape)
    error_message = "Shape must be one of: 10Mbps, 100Mbps, 400Mbps, 8000Mbps, or flexible."
  }
}

variable "subnet_ids" {
  description = "An array of subnet OCIDs in which to create the load balancer"
  type        = list(string)
}

# Optional Variables
variable "is_private" {
  description = "Whether the load balancer has a VCN-local (private) IP address"
  type        = bool
  default     = false
}

variable "network_security_group_ids" {
  description = "An array of NSG OCIDs associated with the load balancer"
  type        = list(string)
  default     = []
}

# Not supported in current OCI provider version
# variable "reserved_ips" {
#   description = "An array of reserved IP OCIDs"
#   type        = list(string)
#   default     = []
# }

variable "ip_mode" {
  description = "Whether the load balancer has an IPv4 or IPv6 IP address"
  type        = string
  default     = "IPV4"
  
  validation {
    condition     = contains(["IPV4", "IPV6"], var.ip_mode)
    error_message = "IP mode must be either IPV4 or IPV6."
  }
}

variable "is_delete_protection_enabled" {
  description = "Whether delete protection is enabled for the load balancer"
  type        = bool
  default     = false
}

variable "shape_details" {
  description = "The shape details for flexible load balancer shape"
  type = object({
    maximum_bandwidth_in_mbps = number
    minimum_bandwidth_in_mbps = number
  })
  default = null
}

# Backend Sets Configuration
variable "backend_sets" {
  description = "A map of backend sets to create"
  type = map(object({
    policy = string
    backends = optional(list(object({
      name       = string
      ip_address = string
      port       = number
      backup     = optional(bool, false)
      drain      = optional(bool, false)
      offline    = optional(bool, false)
      weight     = optional(number, 1)
    })), [])
    health_checker = optional(object({
      protocol            = string
      interval_ms         = optional(number, 10000)
      port                = optional(number, 80)
      response_body_regex = optional(string)
      retries             = optional(number, 3)
      return_code         = optional(number, 200)
      timeout_in_millis   = optional(number, 3000)
      url_path            = optional(string, "/")
    }))
    ssl_configuration = optional(object({
      certificate_name         = string
      verify_depth            = optional(number, 5)
      verify_peer_certificate = optional(bool, true)
    }))
    session_persistence_configuration = optional(object({
      cookie_name      = string
      disable_fallback = optional(bool, false)
    }))
    lb_cookie_session_persistence_configuration = optional(object({
      cookie_name        = optional(string)
      disable_fallback   = optional(bool, false)
      domain             = optional(string)
      is_http_only       = optional(bool, false)
      is_secure          = optional(bool, false)
      max_age_in_seconds = optional(number)
      path               = optional(string)
    }))
  }))
  default = {}
}

# Listeners Configuration
variable "listeners" {
  description = "A map of listeners to create"
  type = map(object({
    default_backend_set_name = string
    port                     = number
    protocol                 = string
    hostname_names           = optional(list(string), [])
    path_route_set_name      = optional(string)
    routing_policy_name      = optional(string)
    rule_set_names           = optional(list(string), [])
    ssl_configuration = optional(object({
      certificate_name        = string
      verify_depth           = optional(number, 5)
      verify_peer_certificate = optional(bool, true)
      protocols              = optional(list(string))
      cipher_suite_name      = optional(string)
      server_order_preference = optional(string)
    }))
    connection_configuration = optional(object({
      idle_timeout_in_seconds            = optional(number, 60)
      backend_tcp_proxy_protocol_version = optional(number)
    }))
  }))
  default = {}
}

# Certificates Configuration
variable "certificates" {
  description = "A map of SSL certificates to create"
  type = map(object({
    ca_certificate     = optional(string)
    passphrase         = optional(string)
    private_key        = optional(string)
    public_certificate = string
  }))
  default = {}
  sensitive = true
}

# Path Route Sets Configuration
variable "path_route_sets" {
  description = "A map of path route sets to create"
  type = map(object({
    path_routes = list(object({
      backend_set_name = string
      path             = string
      path_match_type = object({
        match_type = string
      })
    }))
  }))
  default = {}
}

# Rule Sets Configuration
variable "rule_sets" {
  description = "A map of rule sets to create"
  type = map(object({
    items = list(object({
      action      = string
      conditions  = optional(list(object({
        attribute_name  = string
        attribute_value = string
        operator        = optional(string)
      })))
      description                      = optional(string)
      header                          = optional(string)
      prefix                          = optional(string)
      status_code                     = optional(number)
      suffix                          = optional(string)
      value                           = optional(string)
      are_invalid_characters_allowed  = optional(bool)
      http_large_header_size_in_kb    = optional(number)
    }))
  }))
  default = {}
}

# Hostnames Configuration
variable "hostnames" {
  description = "A map of hostnames to create"
  type = map(object({
    hostname = string
  }))
  default = {}
}

# Tags
variable "freeform_tags" {
  description = "Simple key-value pairs to tag the load balancer"
  type        = map(string)
  default     = {}
}

variable "defined_tags" {
  description = "Predefined and scoped to a namespace tags"
  type        = map(string)
  default     = {}
}