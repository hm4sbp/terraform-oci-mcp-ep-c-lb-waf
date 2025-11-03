# Local values for backend configurations
locals {
  backends = flatten([
    for backend_set_name, backend_set in var.backend_sets : [
      for backend in coalesce(backend_set.backends, []) : {
        backend_set_name = backend_set_name
        backend_name     = backend.name
        ip_address       = backend.ip_address
        port             = backend.port
        backup           = coalesce(backend.backup, false)
        drain            = coalesce(backend.drain, false)
        offline          = coalesce(backend.offline, false)
        weight           = coalesce(backend.weight, 1)
      }
    ]
  ])
}


# OCI Load Balancer Resource
resource "oci_load_balancer_load_balancer" "default" {
  compartment_id = var.compartment_id
  display_name   = var.display_name
  shape          = var.shape

  subnet_ids = var.subnet_ids

  # Optional parameters
  is_private                    = var.is_private
  network_security_group_ids    = var.network_security_group_ids
  # reserved_ips                  = var.reserved_ips  # Not supported in current OCI provider version
  ip_mode                       = var.ip_mode
  is_delete_protection_enabled  = var.is_delete_protection_enabled

  # Shape details for flexible shapes
  dynamic "shape_details" {
    for_each = var.shape_details != null ? [var.shape_details] : []
    content {
      maximum_bandwidth_in_mbps = shape_details.value.maximum_bandwidth_in_mbps
      minimum_bandwidth_in_mbps = shape_details.value.minimum_bandwidth_in_mbps
    }
  }

  # Freeform and defined tags
  freeform_tags = var.freeform_tags
  defined_tags  = var.defined_tags

  lifecycle {
    ignore_changes = [
      defined_tags,
      freeform_tags
    ]
  }
}

# Backend Set Resource
resource "oci_load_balancer_backend_set" "default" {
  for_each = var.backend_sets

  load_balancer_id = oci_load_balancer_load_balancer.default.id
  name             = each.key
  policy           = each.value.policy

  dynamic "health_checker" {
    for_each = each.value.health_checker != null ? [each.value.health_checker] : []
    content {
      protocol            = health_checker.value.protocol
      interval_ms         = health_checker.value.interval_ms
      port                = health_checker.value.port
      response_body_regex = health_checker.value.response_body_regex
      retries             = health_checker.value.retries
      return_code         = health_checker.value.return_code
      timeout_in_millis   = health_checker.value.timeout_in_millis
      url_path            = health_checker.value.url_path
    }
  }

  dynamic "ssl_configuration" {
    for_each = each.value.ssl_configuration != null ? [each.value.ssl_configuration] : []
    content {
      certificate_name        = ssl_configuration.value.certificate_name
      verify_depth           = ssl_configuration.value.verify_depth
      verify_peer_certificate = ssl_configuration.value.verify_peer_certificate
    }
  }

  dynamic "session_persistence_configuration" {
    for_each = each.value.session_persistence_configuration != null ? [each.value.session_persistence_configuration] : []
    content {
      cookie_name      = session_persistence_configuration.value.cookie_name
      disable_fallback = session_persistence_configuration.value.disable_fallback
    }
  }

  dynamic "lb_cookie_session_persistence_configuration" {
    for_each = each.value.lb_cookie_session_persistence_configuration != null ? [each.value.lb_cookie_session_persistence_configuration] : []
    content {
      cookie_name        = lb_cookie_session_persistence_configuration.value.cookie_name
      disable_fallback   = lb_cookie_session_persistence_configuration.value.disable_fallback
      domain             = lb_cookie_session_persistence_configuration.value.domain
      is_http_only       = lb_cookie_session_persistence_configuration.value.is_http_only
      is_secure          = lb_cookie_session_persistence_configuration.value.is_secure
      max_age_in_seconds = lb_cookie_session_persistence_configuration.value.max_age_in_seconds
      path               = lb_cookie_session_persistence_configuration.value.path
    }
  }
}

# Backend Resource
resource "oci_load_balancer_backend" "default" {
  for_each = {
    for backend in local.backends : "${backend.backend_set_name}.${backend.backend_name}" => backend
  }

  load_balancer_id = oci_load_balancer_load_balancer.default.id
  backendset_name  = each.value.backend_set_name
  ip_address       = each.value.ip_address
  port             = each.value.port
  backup           = each.value.backup
  drain            = each.value.drain
  offline          = each.value.offline
  weight           = each.value.weight
}

# Listener Resource
resource "oci_load_balancer_listener" "default" {
  for_each = var.listeners

  load_balancer_id         = oci_load_balancer_load_balancer.default.id
  name                     = each.key
  default_backend_set_name = each.value.default_backend_set_name
  port                     = each.value.port
  protocol                 = each.value.protocol

  # Optional parameters
  hostname_names                     = each.value.hostname_names
  path_route_set_name               = each.value.path_route_set_name
  routing_policy_name               = each.value.routing_policy_name
  rule_set_names                    = each.value.rule_set_names

  dynamic "ssl_configuration" {
    for_each = each.value.ssl_configuration != null ? [each.value.ssl_configuration] : []
    content {
      certificate_name        = ssl_configuration.value.certificate_name
      verify_depth           = ssl_configuration.value.verify_depth
      verify_peer_certificate = ssl_configuration.value.verify_peer_certificate
      protocols              = ssl_configuration.value.protocols
      cipher_suite_name      = ssl_configuration.value.cipher_suite_name
      server_order_preference = ssl_configuration.value.server_order_preference
    }
  }

  dynamic "connection_configuration" {
    for_each = each.value.connection_configuration != null ? [each.value.connection_configuration] : []
    content {
      idle_timeout_in_seconds            = connection_configuration.value.idle_timeout_in_seconds
      backend_tcp_proxy_protocol_version = connection_configuration.value.backend_tcp_proxy_protocol_version
    }
  }
}

# Certificate Resource
resource "oci_load_balancer_certificate" "default" {
  for_each = var.certificates

  load_balancer_id   = oci_load_balancer_load_balancer.default.id
  certificate_name   = each.key
  ca_certificate     = each.value.ca_certificate
  passphrase         = each.value.passphrase
  private_key        = each.value.private_key
  public_certificate = each.value.public_certificate

  lifecycle {
    create_before_destroy = true
  }
}

# Path Route Set Resource
resource "oci_load_balancer_path_route_set" "default" {
  for_each = var.path_route_sets

  load_balancer_id = oci_load_balancer_load_balancer.default.id
  name             = each.key

  dynamic "path_routes" {
    for_each = each.value.path_routes
    content {
      backend_set_name = path_routes.value.backend_set_name
      path             = path_routes.value.path
      path_match_type {
        match_type = path_routes.value.path_match_type.match_type
      }
    }
  }
}

# Rule Set Resource
resource "oci_load_balancer_rule_set" "default" {
  for_each = var.rule_sets

  load_balancer_id = oci_load_balancer_load_balancer.default.id
  name             = each.key

  dynamic "items" {
    for_each = each.value.items
    content {
      action = items.value.action

      # Condition block
      dynamic "conditions" {
        for_each = items.value.conditions != null ? items.value.conditions : []
        content {
          attribute_name  = conditions.value.attribute_name
          attribute_value = conditions.value.attribute_value
          operator        = conditions.value.operator
        }
      }

      # Various action-specific configurations
      description                = items.value.description
      header                     = items.value.header
      prefix                     = items.value.prefix
      status_code                = items.value.status_code
      suffix                     = items.value.suffix
      value                      = items.value.value
      are_invalid_characters_allowed = items.value.are_invalid_characters_allowed
      http_large_header_size_in_kb   = items.value.http_large_header_size_in_kb
    }
  }
}

# Hostname Resource
resource "oci_load_balancer_hostname" "default" {
  for_each = var.hostnames

  load_balancer_id = oci_load_balancer_load_balancer.default.id
  hostname         = each.value.hostname
  name             = each.key
}

# Local values for flattening backend configurations
locals {
  backends = flatten([
    for backend_set_name, backend_set in var.backend_sets : [
      for backend in coalesce(backend_set.backends, []) : {
        backend_set_name = backend_set_name
        backend_name     = backend.name
        ip_address       = backend.ip_address
        port             = backend.port
        backup           = coalesce(backend.backup, false)
        drain            = coalesce(backend.drain, false)
        offline          = coalesce(backend.offline, false)
        weight           = coalesce(backend.weight, 1)
      }
    ]
  ])
}