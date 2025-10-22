resource "null_resource" "docker_compose_push" {
  #depends_on = [module.ecr]

  # 👇 This ensures the null_resource runs every time
  triggers = {
    always_run = timestamp()
  }

  provisioner "local-exec" {
    command = <<EOT
      set -e
      echo "Logging in to AWS ECR..."
      AWS_PROFILE=learning aws ecr get-login-password --region ap-south-1 | docker login --username AWS --password-stdin 175651002870.dkr.ecr.ap-south-1.amazonaws.com

      echo "Building both images with Docker Compose..."
      docker compose -f /home/MidhunGopakumar/Downloads/wordsmith

      echo "Tagging and pushing frontend image..."
      docker tag dockersamples/wordsmith-web:latest 175651002870.dkr.ecr.ap-south-1.amazonaws.com/frontend-repo:latest
      docker push 175651002870.dkr.ecr.ap-south-1.amazonaws.com/frontend-repo:latest

      echo "Tagging and pushing backend image..."
      docker tag dockersamples/wordsmith-api:latest 175651002870.dkr.ecr.ap-south-1.amazonaws.com/backend-repo:latest
      docker push 175651002870.dkr.ecr.ap-south-1.amazonaws.com/backend-repo:latest
      
      echo "Tagging and pushing database image..."
      docker tag postgres:10.0-alpine 175651002870.dkr.ecr.ap-south-1.amazonaws.com/database-repo:latest
      docker push 175651002870.dkr.ecr.ap-south-1.amazonaws.com/database-repo:latest

    EOT
  }
}
