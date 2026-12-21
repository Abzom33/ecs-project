output "lb_dns_name" {
  value = aws_lb.lb-uptime.dns_name
}

output "zone_id" {
  value = aws_lb.lb-uptime.zone_id
}

output "target_group_arn" {
  value = aws_lb_target_group.ecs-tg.arn
}
