# Netflix-Clone DevSecOps Pipeline

> A full DevSecOps implementation for a Netflix-clone app: building, scanning, deploying on AWS EKS with monitoring, security, and GitOps.

---

## 🚀 Project Overview

This project demonstrates my hands-on experience building and managing a production-level DevSecOps pipeline for a Netflix-clone application. The pipeline includes:

- **Infrastructure as Code** using Terraform (AWS EKS, EC2, networking, IAM).  
- **Continuous Integration** with Jenkins: code checkout, dependencies, static & dependency scans, image builds.  
- **Security Scanning**: SonarQube, OWASP Dependency Check, Trivy (filesystem & image).  
- **Container Registry**: Publishing Docker images (private registry) with immutable tagging.  
- **GitOps / Continuous Delivery**: ArgoCD + Kubernetes manifests for deployment.  
- **Observability**: Prometheus for metrics scraping, Grafana for dashboards. Alerts & dashboards for node/app health.

---

## 📋 What’s New / What I Did Differently

| Aspect | My Implementation |
|---|---|
| **Image Tagging** | I use build number / git SHA instead of `:latest` for traceability. |
| **Fail-on-vulnerability** | High/Critical vulnerabilities in scans will fail the build. |
| **Quality Gate** | SonarQube quality gate must pass; pipeline stops on failure. |
| **Deploy Workflow** | I replaced `docker run` on Jenkins with GitOps (ArgoCD sync or Kubernetes manifest updates). |
| **Secret Management** | Credentials stored via Jenkins Credentials; potential for AWS Secrets Manager or similar. |

---

## 🔧 Architecture & Components

Here’s the high-level architecture:

1. **Terraform** provisions:
   - AWS EKS cluster
   - Two EC2 instances: one for Jenkins + scanning tools, one for monitoring (Prometheus & Grafana)
   - IAM roles, VPC, networking, ingress, secrets
2. **Jenkins** does:
   - Checkout from GitHub  
   - Install dependencies  
   - Static code analysis (Sonar)  
   - Dependency scans (OWASP)  
   - File & image scans (Trivy)  
   - Build & push Docker image to private registry  
   - Trigger deployment via GitOps or `kubectl` (depending on stage)  
   - Email notifications on success/failure
3. **Kubernetes (EKS)**:
   - Pulls images from your private registry (auth via Kubernetes secrets)  
   - Uses manifests managed in GitHub (Deployment, Service, Ingress etc.)  
   - ArgoCD ensures the cluster state matches Git repo
4. **Monitoring / Observability**:
   - Prometheus: scrapes metrics from nodes + application  
   - Grafana: dashboards visualizing CPU, memory, pod restarts, response times etc.  
   - Alerts configured for key thresholds (to be added)  

---

## 🛠️ Setup Instructions

Below is how to reproduce / run this project. You’ll need an AWS account, GitHub account, and DockerHub (or other registry).

### Prerequisites

- AWS CLI configured  
- Terraform installed  
- Jenkins server up (or use EC2 setup details)  
- Docker / DockerHub credentials  

### Steps

1. **Provision infrastructure**  
   ```bash
   cd terraform/
   terraform init
   terraform plan -var="aws_region=eu-central-1" -var="dockerhub_user=<your-user>" ...
   terraform apply

2. **Configure Jenkins**

Create credentials in Jenkins: DockerHub username/password, SonarQube token, Gmail / Email credentials

Install required plugins: SonarQube, Docker Pipeline, OWASP Dependency Check, Email-ext

3. **Pipeline Execution**

Push your app code to GitHub

Jenkins triggers: dependency install → code analysis → dependency scan → Trivy FS/image scan → image build + push using immutable tags

If Sonar quality gate fails or Trivy finds High/Critical issues, pipeline stops

4. **Deployment**

Update Kubernetes manifest in GitHub (point to new image tag)

ArgoCD detects change / or run argocd app sync <app_name>

Confirm in EKS that pods are updated and healthy

5. **Monitoring**

Access Grafana via ELB (or configured ingress)

Dashboards available for CPU, memory, pod status, app metrics

Optional: set up Alertmanager for notifications


**Jenkinsfile (Pipeline Overview)**

Here’s a skeleton of how the pipeline is structured in my implementation:
pipeline {
  agent any
  environment {
    IMAGE = "yourdockeruser/netflix"
    TAG = "${env.BUILD_NUMBER}" // or git SHA
  }
  stages {
    stage('Checkout') { steps { git ... } }
    stage('Static Code Analysis') { steps { sonarQube ... } }
    stage('Dependency Scan') { steps { dependencyCheck ... } }
    stage('File Scan (Trivy)') { steps { trivy fs --exit-code 1 --severity HIGH,CRITICAL . } }
    stage('Build & Push Image') { steps { docker.build("${IMAGE}:${TAG}") → trivy image scan → push } }
    stage('Deploy / GitOps Sync') { steps { argocd sync or kubectl set image } }
  }
  post {
    success { emailext(...) }
    failure { emailext(...) }
  }
}

⚠️ **Known Limitations & Future Work**

> Secrets are managed via Jenkins creds; moving to AWS Secrets Manager for K8s would be more secure

> No full alerting (via Alertmanager) implemented yet

> Deployment rolling updates / canary strategies not yet in place

> Tests: unit/integration tests prior to build step are missing — adding them would improve CI quality

🧠 **What I Learned**

> How to design pipelines that enforce security (failing on bad scan results)

> Working with Kubernetes + GitOps (ArgoCD) to maintain deployment consistency

> Setting up monitoring from scratch (Prometheus + Grafana)

> Practical trade-offs: speed vs security scans, credential handling, image tagging


## 📸 Screenshots

### Jenkins

![Jenkins Pipeline Overview](screenshots/Jenkins01.png "Jenkins pipeline showing build, scan, and deployment stages")  
*Automated pipeline stages including code checkout, dependency install, code scan, and Docker image build.*

![Jenkins Groovy Pipeline Code](screenshots/Jenkins02.png "Jenkinsfile code defining pipeline stages")  
*Groovy code defining CI/CD pipeline stages and post actions.*

---

### SonarQube

![SonarQube Analysis](screenshots/Sonarqube.png "SonarQube dashboard showing code quality metrics")  
*Static code analysis highlighting code smells, bugs, and coverage metrics.*

---

### Docker & Vulnerability Scanning

![Docker Image / Vulnerability Scan](screenshots/Dockerhub.png "Docker image built & pushed to destination registry after security scans.")  
*Scanning container images for high and critical vulnerabilities before pushing and deployment.*

---

### Deployment with ArgoCD

![ArgoCD Dashboard](screenshots/Argo01.png "ArgoCD dashboard showing deployment status")  
*GitOps-based deployment of the Netflix clone app to EKS cluster.*

![ArgoCD Pod](screenshots/Argo02.png "Pods running in Kubernetes via ArgoCD")  
*Shows running pods for the deployed application.*

---

### EKS Cluster

![EKS Cluster Overview](screenshots/eks-cluster.png "EKS cluster, nodegroup, and nodes view in AWS console")  
*AWS EKS cluster with nodegroups and individual nodes provisioned via Terraform.*

---

### Monitoring & Observability

![Grafana Dashboard](screenshots/Grafana.png "Grafana dashboard showing application CPU, memory, and pod metrics")  
*Monitoring systems with metric scraping from prometheus and visualization dashboard of grafana provisioned to help with application performance metrics.*

---

### Netflix Application

![Netflix App Running](screenshots/Netflix.png "Netflix clone application with API enabled")  
*Demonstrates the deployed application working with backend API.*

---

### EC2 Instances / Server Status

![Jenkins Server](screenshots/Server%20(jenkins-netflix).png "EC2 instance showing Jenkins and Docker running")  
*Server health and service status verification for Jenkins and Docker.*

![Monitoring Server](screenshots/Server%20(monitoring%20and%20observability).png "EC2 instance showing monitoring services running")  
*Server health and service status verification for Prometheus and Grafana.*

---

💡 **Security Note:** Credentials, tokens, and configuration for Jenkins, SonarQube, and Prometheus **should not be included publicly**, but rather stored in a safe and secured practice

> “Jenkins, SonarQube, and Prometheus credentials and tokens were configured securely using environment variables and credential stores.”



**Credits**
Inspired by an existing open-source Netflix-Jenkins project; all modifications, improvements, and executions are mine.