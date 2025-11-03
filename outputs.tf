# Load Balancer Outputs
output "load_balancer_id" {
  description = "The OCID of the load balancer"
  value       = oci_load_balancer_load_balancer.this.id
}

output "load_balancer_display_name" {
  description = "The display name of the load balancer"
  value       = oci_load_balancer_load_balancer.this.display_name
}

output "load_balancer_shape" {
  description = "The shape of the load balancer"
  value       = oci_load_balancer_load_balancer.this.shape
}

output "load_balancer_state" {
  description = "The current state of the load balancer"
  value       = oci_load_balancer_load_balancer.this.state
}

output "load_balancer_time_created" {
  description = "The date and time the load balancer was created"
  value       = oci_load_balancer_load_balancer.this.time_created
}

output "load_balancer_is_private" {
  description = "Whether the load balancer has a VCN-local (private) IP address"
  value       = oci_load_balancer_load_balancer.this.is_private
}

output "load_balancer_ip_addresses" {
  description = "An array of IP addresses"
  value       = oci_load_balancer_load_balancer.this.ip_addresses
}

output "load_balancer_subnet_ids" {
  description = "An array of subnet OCIDs"
  value       = oci_load_balancer_load_balancer.this.subnet_ids
}

output "load_balancer_network_security_group_ids" {
  description = "An array of NSG OCIDs associated with the load balancer"
  value       = oci_load_balancer_load_balancer.this.network_security_group_ids
}

output "load_balancer_shape_details" {
  description = "The shape details of the load balancer"
  value       = oci_load_balancer_load_balancer.this.shape_details
}

# Backend Sets Outputs
output "backend_sets" {
  description = "The backend sets created"
  value = {
    for k, v in oci_load_balancer_backend_set.this : k => {
      id                  = v.id
      name                = v.name
      policy              = v.policy
      health_checker      = v.health_checker
      ssl_configuration   = v.ssl_configuration
      state               = v.state
    }
  }
}

# Backends Outputs
output "backends" {
  description = "The backends created"
  value = {
    for k, v in oci_load_balancer_backend.this : k => {
      name             = v.name
      ip_address       = v.ip_address
      port             = v.port
      backup           = v.backup
      drain            = v.drain
      offline          = v.offline
      weight           = v.weight
      state            = v.state
    }
  }
}

# Listeners Outputs
output "listeners" {
  description = "The listeners created"
  value = {
    for k, v in oci_load_balancer_listener.this : k => {
      name                     = v.name
      default_backend_set_name = v.default_backend_set_name
      port                     = v.port
      protocol                 = v.protocol
      hostname_names           = v.hostname_names
      path_route_set_name      = v.path_route_set_name
      routing_policy_name      = v.routing_policy_name
      rule_set_names           = v.rule_set_names
      ssl_configuration        = v.ssl_configuration
      connection_configuration = v.connection_configuration
      state                    = v.state
    }
  }
}

# Certificates Outputs
output "certificates" {
  description = "The certificates created"
  value = {
    for k, v in oci_load_balancer_certificate.this : k => {
      certificate_name = v.certificate_name
      state           = v.state
    }
  }
  sensitive = true
}

# Path Route Sets Outputs
output "path_route_sets" {
  description = "The path route sets created"
  value = {
    for k, v in oci_load_balancer_path_route_set.this : k => {
      name        = v.name
      path_routes = v.path_routes
      state       = v.state
    }
  }
}

# Rule Sets Outputs
output "rule_sets" {
  description = "The rule sets created"
  value = {
    for k, v in oci_load_balancer_rule_set.this : k => {
      name  = v.name
      items = v.items
      state = v.state
    }
  }
}

# Hostnames Outputs
output "hostnames" {
  description = "The hostnames created"
  value = {
    for k, v in oci_load_balancer_hostname.this : k => {
      name     = v.name
      hostname = v.hostname
      state    = v.state
    }
  }
}

# Convenient outputs for common use cases
output "public_ip_addresses" {
  description = "Public IP addresses of the load balancer (if not private)"
  value = [
    for ip in oci_load_balancer_load_balancer.this.ip_addresses : ip.ip_address
    if ip.is_public == true
  ]
}

output "private_ip_addresses" {
  description = "Private IP addresses of the load balancer"
  value = [
    for ip in oci_load_balancer_load_balancer.this.ip_addresses : ip.ip_address
    if ip.is_public == false
  ]
}

output "load_balancer_fqdn" {
  description = "The FQDN of the load balancer"
  value       = oci_load_balancer_load_balancer.this.ip_addresses[0].ip_address
}