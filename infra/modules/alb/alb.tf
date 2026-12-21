resource "aws_lb_target_group" "ecs-tg" {
  name        = "ecs-tg"
  port        = 3001
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = var.vpc_id

  health_check {
    path                = "/"
    protocol            = "HTTP"
    healthy_threshold   = 5
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    matcher             = "200-399"
  }
}


resource "aws_lb" "lb-uptime" {
  name               = var.lb_name
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.security_group_id]
  subnets            = var.public_subnet_ids


}


resource "aws_lb_listener" "forward_ecs" {
  load_balancer_arn = aws_lb.lb-uptime.arn
  certificate_arn   = var.certificate_arn
  port              = "443"
  protocol          = "HTTPS"


  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.ecs-tg.arn
  }
}

