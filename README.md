<img width="772" height="741" alt="image" src="https://github.com/user-attachments/assets/b41e2c37-8772-4cae-8a68-1ee1af8fe0d8" />
# 🏗️ Wordsmit Application – AWS ECS Deployment

This project demonstrates a full-stack containerized application ("Wordsmit") deployed on **AWS ECS (Elastic Container Service)** with **Application Load Balancer (ALB)**, **Service Discovery**, and **EFS** integration for persistent database storage.

---

## 🧩 Architecture Overview

The architecture consists of three main components:

```
          ┌─────────────┐
          │     ALB     │
          └──────┬──────┘
                 │ Listener / Target Group
                 ▼
        ┌────────────────────┐
        │ FRONTEND ECS TASK  │
        └────────┬───────────┘
                 │ Service Discovery
                 ▼
        ┌────────────────────┐
        │ BACKEND ECS TASK   │  (172.0.0.2)
        └────────┬───────────┘
                 │ Service Discovery
                 ▼
        ┌────────────────────┐
        │ DATABASE CONTAINER │  (172.0.0.1)
        └────────────────────┘
```

- **ALB (Application Load Balancer)** – routes external traffic to the frontend ECS service.
- **Frontend ECS Service** – serves the React/Node.js UI.
- **Backend ECS Service** – hosts the application API (e.g., Express, FastAPI, etc.).
- **Database in ECS** – containerized database (e.g., MySQL/PostgreSQL), connected via service discovery.
- **EFS (Elastic File System)** – stores persistent database data across ECS tasks.

---

## ⚙️ AWS Services Used

| Service | Purpose |
|----------|----------|
| **ECS (Fargate)** | Runs frontend, backend, and DB containers. |
| **ECR** | Stores container images for each service. |
| **ALB (Application Load Balancer)** | Routes HTTP/HTTPS traffic to the frontend ECS service. |
| **Cloud Map / Service Discovery** | Allows ECS tasks to communicate internally (frontend → backend → database). |
| **EFS (Elastic File System)** | Mounted to the DB container for persistent data storage. |
| **IAM Roles** | Grants ECS tasks permissions to access AWS resources. |
| **VPC, Subnets, Security Groups** | Ensures secure and isolated networking for ECS services. |

---

## 🧱 Deployment Flow

1. **Build and Push Images**
   ```bash
   docker build -t <ecr_repo_name>:latest .
   docker push <aws_account_id>.dkr.ecr.<region>.amazonaws.com/<ecr_repo_name>:latest
   ```

2. **Terraform Deployment**
   - Configure backend for state management (S3 + DynamoDB).
   - Apply infrastructure:
     ```bash
     terraform init
     terraform plan
     terraform apply
     ```

3. **ECS Service Launch**
   - ALB listener forwards traffic to frontend ECS.
   - Frontend communicates to backend via service discovery.
   - Backend connects to the database task using private DNS.

4. **Persistent Storage**
   - Database data stored on EFS mount `/mnt/data` to persist across container restarts.

---

## 🧾 Environment Variables

Each ECS task defines environment variables in the task definition or via AWS SSM Parameter Store:

| Variable | Description |
|-----------|--------------|
| `DB_HOST` | Service discovery endpoint for DB (e.g., `db.local`) |
| `DB_USER` | Database username |
| `DB_PASS` | Database password |
| `API_URL` | Backend ECS service endpoint |
| `NODE_ENV` | Environment mode (`production` / `development`) |

---

## 📦 Folder Structure

```
terraform-learning/
│
├── frontend/               # React or Next.js app
├── backend/                # Node.js/Express or Flask API
├── database/               # DB Dockerfile + init scripts
├── terraform/              # Terraform IaC for ECS + ALB + EFS
├── docker-compose.yml      # Local testing setup
└── README.md               # This file
```

---

## 🚀 How to Access the App

Once deployed, the application is accessible via the **ALB DNS name**:

```
http://<alb-dns-name>
```

---

## 🧠 Future Improvements

- Add CI/CD pipeline with **GitHub Actions** → **ECR → ECS** auto-deployment.
- Implement HTTPS with **ACM (AWS Certificate Manager)**.
- Add autoscaling policies for ECS services.
- Integrate CloudWatch alarms for health monitoring.

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).

---

### 👤 Author
**Midhun Gopakumar**  
Cloud Engineer | AWS | DevOps | Terraform | Docker  
🔗 [GitHub](https://github.com/midhung10)

---
