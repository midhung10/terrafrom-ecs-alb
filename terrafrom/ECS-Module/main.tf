####################################################################
# ECS Cluster
####################################################################
resource "aws_ecs_cluster" "ecs_cluster" {
  name = "test-ecs-cluster"
}



####################################################################
# FRONTEND ECS Service
####################################################################
resource "aws_ecs_service" "frontend_service" {
  name            = "frontend-service"
  cluster         = aws_ecs_cluster.ecs_cluster.id
  task_definition = aws_ecs_task_definition.frontend_task.arn
  enable_execute_command = true
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets         = var.public_subnet_ids
    assign_public_ip = true
    security_groups = [aws_security_group.ecs_sg.id, var.alb_sg_id]
  }

  load_balancer {
    target_group_arn = var.frontend_tg_arn 
    container_name   = "frontend-container"
    container_port   = 80
  }

   deployment_controller {
    type = "ECS"
  }

  # ✅ This forces ECS to start new tasks with the same definition
  force_new_deployment = true
  depends_on = [
  var.http_listener_arn]
  }


####################################################################
# BACKEND ECS Service
####################################################################
resource "aws_service_discovery_service" "backend_sd" {
  name = "backend-service"
  dns_config {
    namespace_id = "ns-4ws7jspqrv2qluy6"
    dns_records {
      type = "A"
      ttl  = 10
    }
  }
  health_check_custom_config {
    failure_threshold = 1
  }
}

resource "aws_ecs_service" "backend_service" {
  name            = "backend-service"
  cluster         = aws_ecs_cluster.ecs_cluster.id
  enable_execute_command = true
  task_definition = aws_ecs_task_definition.backend_task.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.public_subnet_ids
    assign_public_ip = true
     security_groups = [aws_security_group.ecs_sg.id, var.alb_sg_id]
  }

  service_registries {
    registry_arn = aws_service_discovery_service.backend_sd.arn
  }
    deployment_controller {
    type = "ECS"
  }

  # ✅ This forces ECS to start new tasks with the same definition
  force_new_deployment = true
}


####################################################################
# Database ECS Service
####################################################################

resource "aws_service_discovery_service" "db_sd" {
  name = "database-service"
  dns_config {
    namespace_id = "ns-4ws7jspqrv2qluy6"
    dns_records {
      type = "A"
      ttl  = 10
    }
  }
  health_check_custom_config {
    failure_threshold = 1
  }
}

resource "aws_ecs_service" "database_service" {
  name            = "database-service"
  cluster         = aws_ecs_cluster.ecs_cluster.id
  enable_execute_command = true
  task_definition = aws_ecs_task_definition.database_task.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.public_subnet_ids
    assign_public_ip = true
      security_groups = [aws_security_group.ecs_sg.id, var.alb_sg_id]
  }

  service_registries {
    registry_arn = aws_service_discovery_service.db_sd.arn
  }
    deployment_controller {
    type = "ECS"
  }

  # ✅ This forces ECS to start new tasks with the same definition
  force_new_deployment = true
}














