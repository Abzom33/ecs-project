output "certificate_arn" {
  value = aws_acm_certificate_validation.validation.certificate_arn
}

output "name_servers" {
  value = aws_route53_zone.sub-domain.name_servers
}
