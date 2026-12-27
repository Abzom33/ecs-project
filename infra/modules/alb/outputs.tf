output "lb_dns_name" {
  value = aws_lb.lb-uptime.dns_name
}

output "zone_id" {
  value = aws_lb.lb-uptime.zone_id
}

output "target_group_arn" {
  value = aws_lb_target_group.ecs-tg.arn

  # ECS rejects a service whose target group isn't attached to a load balancer
  # yet, so anything using this ARN must wait for the listener.
  depends_on = [aws_lb_listener.forward_ecs]
}
