output "lb_dns_name" {
  value = module.alb.lb_dns_name
}

output "name_servers" {
  description = "Set these as NS records for the domain at your registrar"
  value       = module.acm.name_servers
}
