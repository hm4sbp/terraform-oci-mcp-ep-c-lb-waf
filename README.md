# Oracle Cloud Infrastructure (OCI) Load Balancer Terraform Module

This Terraform module creates and manages an Oracle Cloud Infrastructure (OCI) Load Balancer with all its associated resources including backend sets, listeners, certificates, path route sets, rule sets, and hostnames.

## Features

- **Complete Load Balancer Management**: Creates and configures OCI Load Balancer with flexible shape options
- **Backend Sets**: Supports multiple backend sets with different load balancing policies
- **SSL/TLS Support**: Full SSL certificate management and HTTPS listeners
- **Health Checks**: Configurable health checking for backend servers
- **Path Routing**: Support for path-based routing to different backend sets
- **Rule Sets**: Advanced traffic management with custom rules
- **Hostname Management**: Virtual hostname support for multi-site hosting
- **Security Groups**: Network Security Group integration
- **Flexible Shapes**: Support for both fixed and flexible load balancer shapes
- **Private/Public**: Supports both private and public load balancers

## Usage

### Basic HTTP Load Balancer

```hcl
module "load_balancer" {
  source = "path/to/this/module"

  compartment_id = "ocid1.compartment.oc1..example"
  display_name   = "web-app-lb"
  shape          = "flexible"
  subnet_ids     = ["ocid1.subnet.oc1..example1", "ocid1.subnet.oc1..example2"]

  shape_details = {
    minimum_bandwidth_in_mbps = 10
    maximum_bandwidth_in_mbps = 100
  }

  backend_sets = {
    "web-backend" = {
      policy = "ROUND_ROBIN"
      backends = [
        {
          name       = "web-server-1"
          ip_address = "10.0.1.10"
          port       = 80
          weight     = 1
        },
        {
          name       = "web-server-2"
          ip_address = "10.0.1.11"
          port       = 80
          weight     = 1
        }
      ]
      health_checker = {
        protocol            = "HTTP"
        interval_ms         = 10000
        port                = 80
        response_body_regex = ".*"
        retries             = 3
        return_code         = 200
        timeout_in_millis   = 3000
        url_path            = "/health"
      }
    }
  }

  listeners = {
    "http-80" = {
      default_backend_set_name = "web-backend"
      port                     = 80
      protocol                 = "HTTP"
    }
  }

  freeform_tags = {
    Environment = "production"
    Application = "web-app"
  }
}
```

### HTTPS Load Balancer with SSL Termination

```hcl
module "https_load_balancer" {
  source = "path/to/this/module"

  compartment_id = "ocid1.compartment.oc1..example"
  display_name   = "secure-web-lb"
  shape          = "flexible"
  subnet_ids     = ["ocid1.subnet.oc1..example1", "ocid1.subnet.oc1..example2"]

  shape_details = {
    minimum_bandwidth_in_mbps = 10
    maximum_bandwidth_in_mbps = 400
  }

  certificates = {
    "ssl-cert" = {
      private_key        = file("path/to/private-key.pem")
      public_certificate = file("path/to/certificate.pem")
      ca_certificate     = file("path/to/ca-bundle.pem")
    }
  }

  backend_sets = {
    "secure-backend" = {
      policy = "ROUND_ROBIN"
      backends = [
        {
          name       = "app-server-1"
          ip_address = "10.0.1.20"
          port       = 8080
          weight     = 1
        }
      ]
      health_checker = {
        protocol            = "HTTP"
        interval_ms         = 10000
        port                = 8080
        url_path            = "/actuator/health"
        return_code         = 200
      }
    }
  }

  listeners = {
    "https-443" = {
      default_backend_set_name = "secure-backend"
      port                     = 443
      protocol                 = "HTTP"
      ssl_configuration = {
        certificate_name        = "ssl-cert"
        verify_peer_certificate = false
        protocols              = ["TLSv1.2", "TLSv1.3"]
      }
    }
  }
}
```

### Private Load Balancer

```hcl
module "private_load_balancer" {
  source = "path/to/this/module"

  compartment_id = "ocid1.compartment.oc1..example"
  display_name   = "internal-api-lb"
  shape          = "flexible"
  subnet_ids     = ["ocid1.subnet.oc1..private-subnet"]
  is_private     = true

  network_security_group_ids = ["ocid1.networksecuritygroup.oc1..example"]

  shape_details = {
    minimum_bandwidth_in_mbps = 10
    maximum_bandwidth_in_mbps = 100
  }

  backend_sets = {
    "api-backend" = {
      policy = "LEAST_CONNECTIONS"
      backends = [
        {
          name       = "api-server-1"
          ip_address = "10.0.2.10"
          port       = 8080
        },
        {
          name       = "api-server-2"
          ip_address = "10.0.2.11"
          port       = 8080
        }
      ]
    }
  }

  listeners = {
    "http-8080" = {
      default_backend_set_name = "api-backend"
      port                     = 8080
      protocol                 = "HTTP"
    }
  }
}
```

## Examples

The `examples/` directory contains complete working examples:

- `simple-load-balancer/`: Basic HTTP load balancer setup
- `https-load-balancer/`: HTTPS load balancer with SSL termination and redirect rules

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| oci | >= 5.0.0 |

## Providers

| Name | Version |
|------|---------|
| oci | >= 5.0.0 |

## Resources

| Name | Type |
|------|------|
| [oci_load_balancer_load_balancer.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/load_balancer_load_balancer) | resource |
| [oci_load_balancer_backend_set.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/load_balancer_backend_set) | resource |
| [oci_load_balancer_backend.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/load_balancer_backend) | resource |
| [oci_load_balancer_listener.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/load_balancer_listener) | resource |
| [oci_load_balancer_certificate.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/load_balancer_certificate) | resource |
| [oci_load_balancer_path_route_set.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/load_balancer_path_route_set) | resource |
| [oci_load_balancer_rule_set.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/load_balancer_rule_set) | resource |
| [oci_load_balancer_hostname.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/load_balancer_hostname) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| compartment_id | The OCID of the compartment in which to create the load balancer | `string` | n/a | yes |
| display_name | A user-friendly name for the load balancer | `string` | n/a | yes |
| subnet_ids | An array of subnet OCIDs in which to create the load balancer | `list(string)` | n/a | yes |
| shape | The shape of the load balancer | `string` | `"flexible"` | no |
| is_private | Whether the load balancer has a VCN-local (private) IP address | `bool` | `false` | no |
| network_security_group_ids | An array of NSG OCIDs associated with the load balancer | `list(string)` | `[]` | no |
| reserved_ips | An array of reserved IP OCIDs | `list(object({id = string}))` | `[]` | no |
| ip_mode | Whether the load balancer has an IPv4 or IPv6 IP address | `string` | `"IPV4"` | no |
| is_delete_protection_enabled | Whether delete protection is enabled for the load balancer | `bool` | `false` | no |
| shape_details | The shape details for flexible load balancer shape | `object({maximum_bandwidth_in_mbps = number, minimum_bandwidth_in_mbps = number})` | `null` | no |
| backend_sets | A map of backend sets to create | `map(object)` | `{}` | no |
| listeners | A map of listeners to create | `map(object)` | `{}` | no |
| certificates | A map of SSL certificates to create | `map(object)` | `{}` | no |
| path_route_sets | A map of path route sets to create | `map(object)` | `{}` | no |
| rule_sets | A map of rule sets to create | `map(object)` | `{}` | no |
| hostnames | A map of hostnames to create | `map(object)` | `{}` | no |
| freeform_tags | Simple key-value pairs to tag the load balancer | `map(string)` | `{}` | no |
| defined_tags | Predefined and scoped to a namespace tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| load_balancer_id | The OCID of the load balancer |
| load_balancer_display_name | The display name of the load balancer |
| load_balancer_shape | The shape of the load balancer |
| load_balancer_state | The current state of the load balancer |
| load_balancer_ip_addresses | An array of IP addresses |
| public_ip_addresses | Public IP addresses of the load balancer (if not private) |
| private_ip_addresses | Private IP addresses of the load balancer |
| backend_sets | The backend sets created |
| backends | The backends created |
| listeners | The listeners created |
| certificates | The certificates created |
| path_route_sets | The path route sets created |
| rule_sets | The rule sets created |
| hostnames | The hostnames created |

## Load Balancer Shapes

### Fixed Shapes
- `10Mbps`: 10 Mbps
- `100Mbps`: 100 Mbps  
- `400Mbps`: 400 Mbps
- `8000Mbps`: 8000 Mbps

### Flexible Shape
- `flexible`: Configurable bandwidth (use with `shape_details`)

## Load Balancing Policies

- `ROUND_ROBIN`: Distribute requests evenly across backend servers
- `LEAST_CONNECTIONS`: Route to server with fewest active connections
- `IP_HASH`: Route based on client IP hash

## Health Check Protocols

- `HTTP`: HTTP health checks
- `HTTPS`: HTTPS health checks  
- `TCP`: TCP connection health checks

## SSL/TLS Configuration

The module supports comprehensive SSL/TLS configuration:

- Certificate management with private keys and certificate chains
- Configurable SSL protocols (TLSv1.2, TLSv1.3)
- Custom cipher suites
- Peer certificate verification options
- Server order preference for cipher selection

## Advanced Features

### Path-Based Routing

Route traffic to different backend sets based on URL paths:

```hcl
path_route_sets = {
  "api-routes" = {
    path_routes = [
      {
        backend_set_name = "api-backend"
        path             = "/api/*"
        path_match_type = {
          match_type = "PREFIX_MATCH"
        }
      }
    ]
  }
}
```

### Rule Sets

Create custom traffic management rules:

```hcl
rule_sets = {
  "security-headers" = {
    items = [
      {
        action = "ADD_HTTP_REQUEST_HEADER"
        header = "X-Forwarded-Proto"
        value  = "https"
      }
    ]
  }
}
```

### Session Persistence

Configure session stickiness:

```hcl
backend_sets = {
  "sticky-backend" = {
    policy = "ROUND_ROBIN"
    session_persistence_configuration = {
      cookie_name      = "JSESSIONID"
      disable_fallback = false
    }
  }
}
```

## Security Considerations

1. **Network Security Groups**: Use NSGs to control traffic to/from the load balancer
2. **Private Load Balancers**: Use private load balancers for internal traffic
3. **SSL/TLS**: Always use HTTPS for production workloads
4. **Certificate Management**: Rotate certificates regularly
5. **Health Checks**: Configure appropriate health check endpoints

## Monitoring and Troubleshooting

- Use OCI Monitoring service to track load balancer metrics
- Check backend server health status in the OCI Console
- Monitor access logs for traffic patterns and errors
- Set up alerting for health check failures

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This module is released under the MIT License. See LICENSE file for details.

## Support

For issues and questions:
1. Check the [examples](./examples/) directory
2. Review OCI Load Balancer documentation
3. Open an issue in this repository