output "vpc_id" {
  value = aws_vpc.ecs_vpc.id
}

output "security_group_id" {
  value = aws_security_group.sg-alb.id
}

output "ecs_security_group_id" {
  value = aws_security_group.sg-ecs.id
}

output "public_subnet_ids" {
  value = [aws_subnet.PublicSubnetA.id, aws_subnet.PublicSubnetB.id]
}

output "private_subnet_ids" {
  value = [aws_subnet.PrivateSubnetA.id, aws_subnet.PrivateSubnetB.id]
}
