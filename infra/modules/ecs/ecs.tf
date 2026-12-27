

## ECS Cluster

resource "aws_ecs_cluster" "cluster-a" {
  name = var.ecs-cluster
}

## ECS task_execution_role
data "aws_iam_policy_document" "assume_ecs_policy" {

  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}


resource "aws_iam_role" "ecs_role" {
  name               = "ecs_role"
  assume_role_policy = data.aws_iam_policy_document.assume_ecs_policy.json
}



resource "aws_iam_role_policy_attachment" "attach-ecs-policy" {
  role       = aws_iam_role.ecs_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}


resource "aws_ecs_task_definition" "app" {
  family                   = var.ecs-task_definition
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 512
  memory                   = 2048
  execution_role_arn       = aws_iam_role.ecs_role.arn


  container_definitions = jsonencode([

    {




      name      = var.ecs-task_definition
      image     = var.image
      cpu       = 512
      memory    = 2048
      essential = true
      portMappings = [{
        containerPort = 3001
        hostPort      = 3001
        }

      ]


    }

  ])


}


resource "aws_ecs_service" "uptime-kuma" {
  name            = var.ecs-service
  cluster         = aws_ecs_cluster.cluster-a.id
  task_definition = aws_ecs_task_definition.app.arn
  launch_type     = "FARGATE"
  desired_count   = 1
  lifecycle {
    ignore_changes = [task_definition]
  }
  load_balancer {
    target_group_arn = var.target_group_arn
    container_name   = var.ecs-task_definition
    container_port   = 3001
  }
  depends_on = [aws_lb_listener.forward_ecs]
  
  network_configuration {
    subnets         = var.private_subnet_ids
    security_groups = [var.ecs_security_group_id]
  }


}












