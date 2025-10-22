output "alb_sg_id" {
  description = "Security group ID of the ALB"
  value       = aws_security_group.alb_sg.id
}
output "frontend_tg_arn" {
  description = "Frontend target group ARN"
  value       = aws_lb_target_group.frontend_tg.arn
}

output "http_listener_arn" {
  description = "HTTP Listener ARN"
  value       = aws_lb_listener.http_listener.arn
}