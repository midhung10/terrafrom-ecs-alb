####################################################################
# FRONTEND ECS Task Definition
####################################################################
resource "aws_ecs_task_definition" "frontend_task" {
  family                   = "frontend-task"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.ecsTaskExecutionRole.arn
  task_role_arn            = aws_iam_role.ecsTaskRole.arn

  container_definitions = jsonencode([{
    name      = "frontend-container"
    image     = "175651002870.dkr.ecr.ap-south-1.amazonaws.com/frontend-repo:latest"
    essential = true
    portMappings = [{
      containerPort = 80
      hostPort      = 80
    }]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = "/ecs/frontend-task"
        "awslogs-region"        = "ap-south-1"
        "awslogs-stream-prefix" = "backend"
      }
    }    
     environment = [
  { name = "API_HOST", value = "backend-service.my-names-ace" },
  { name = "API_PORT", value = "8080" }
]

  }])
}

####################################################################
# Backend ECS Task Definition
####################################################################

resource "aws_ecs_task_definition" "backend_task" {
  family                   = "backend-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = 512
  memory                   = 1024
  execution_role_arn       = aws_iam_role.ecsTaskExecutionRole.arn
  task_role_arn            = aws_iam_role.ecsTaskRole.arn

  container_definitions = jsonencode([
    {
      name      = "backend-container"
      image     = "175651002870.dkr.ecr.ap-south-1.amazonaws.com/backend-repo:latest"
      essential = true
      portMappings = [
        {
          containerPort = 8080
          protocol      = "tcp"
        }
      ]
     logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = "/ecs/backend-task"
        "awslogs-region"        = "ap-south-1"
        "awslogs-stream-prefix" = "backend"
      }
    }      
        environment = [
  { name = "DB_HOST", value = "database-service.my-names-ace" },
  { name = "DB_PORT", value = "5432" }
]

    }
  ])
}

####################################################################
# Database ECS Task Definition
####################################################################

resource "aws_ecs_task_definition" "database_task" {
  family                   = "database-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = 512
  memory                   = 1024
  execution_role_arn       = aws_iam_role.ecsTaskExecutionRole.arn
  task_role_arn            = aws_iam_role.ecsTaskRole.arn

  container_definitions = jsonencode([
    {
      name      = "database-container"
      image     = "175651002870.dkr.ecr.ap-south-1.amazonaws.com/database-repo:latest"
      essential = true
      portMappings = [
        {
          containerPort = 5432
          protocol      = "tcp"
        }
      ]
     logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = "/ecs/database-task"
        "awslogs-region"        = "ap-south-1"
        "awslogs-stream-prefix" = "backend"
      }
    }

      mountPoints = [
        {
          sourceVolume  = "db_init"
          containerPath = "/docker-entrypoint-initdb.d"
          readOnly      = false
        }
      ]
    }
  ])

  volume {
    name = "db_init"

    efs_volume_configuration {
      file_system_id     = "fs-0c598cff1f3c6dfe0"  # remove .db_fs.id, just use FS ID
      root_directory     = "/"                       # folder inside EFS
      transit_encryption = "ENABLED"
    }
  }
}
