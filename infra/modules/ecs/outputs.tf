output "cluster_name" {
  value = aws_ecs_cluster.cluster-a.name
}

output "service_name" {
  value = aws_ecs_service.uptime-kuma.name
}

output "task_definition_arn" {
  value = aws_ecs_task_definition.app.arn
}
