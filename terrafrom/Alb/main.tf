#################################################################################################
# ALB + Target Groups + Listener + Security Group for ECS
#################################################################################################

# Application Load Balancer
resource "aws_alb" "application_load_balancer" {
  name               = "test-alb"
  internal           = false
  load_balancer_type = "application"
  subnets            = var.public_subnet_ids
  security_groups    = [aws_security_group.alb_sg.id]
}


# ------------------------------------------------------------------------------
# Target Group for Frontend (Port 3000)
# ------------------------------------------------------------------------------
resource "aws_lb_target_group" "frontend_tg" {
  name        = "frontend-tg"
  port        = 80
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = var.vpc_id

  health_check {
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 10
    healthy_threshold   = 2
    unhealthy_threshold = 2
    port                = "traffic-port"
  }
}


# ------------------------------------------------------------------------------
# ALB Listener Rule for frontend API
# ------------------------------------------------------------------------------
resource "aws_lb_listener" "http_listener" {
  load_balancer_arn = aws_alb.application_load_balancer.arn
  port              = 80
  protocol          = "HTTP"

  # Default action → frontend target group
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.frontend_tg.arn
  }
}