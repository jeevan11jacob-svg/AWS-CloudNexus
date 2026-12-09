![AWS CloudNexus](assets/cloudnexus-cover.png)

# AWS CloudNexus

### End-to-End AWS Cloud Deployment, CI/CD Automation and Infrastructure Monitoring

An end-to-end DevOps project demonstrating AWS infrastructure provisioning, containerization, configuration management, automated CI/CD, controlled production deployments, and infrastructure monitoring.

---

## Project Overview

AWS CloudNexus demonstrates how an application can be built, tested, containerized, deployed, and monitored on AWS EC2 using modern DevOps tools.

The project integrates Terraform, AWS, Docker, Ansible, Jenkins, GitHub, Nginx, Prometheus, Grafana, and Node Exporter to create an automated deployment and monitoring workflow.

## Technology Stack

| Category | Technologies |
|---|---|
| Cloud | AWS EC2, VPC, Security Groups, S3, CloudWatch |
| Infrastructure as Code | Terraform |
| Configuration Management | Ansible |
| CI/CD | Jenkins |
| Containerization | Docker, Docker Compose |
| Web Server / Reverse Proxy | Nginx |
| Application | Python Flask, Gunicorn |
| Monitoring | Prometheus, Grafana, Node Exporter |
| Automation | Jenkins scheduled tunnel-recovery job |
| Version Control | Git, GitHub |
| Container Registry | Docker Hub |
| Operating Systems | Linux, Ubuntu, Astra Linux |

## Architecture

### Application Deployment Architecture

```text
                 Developer
                     |
                     v
                  GitHub
                     |
                     v
                  Jenkins
                     |
             +-------+-------+
             |               |
             v               v
         Build Image      Test Image
             |               |
             +-------+-------+
                     |
                     v
                 Docker Hub
                     |
                     v
              Ansible Deployment
                     |
                     v
               AWS EC2 Instance
                     |
              Candidate Container
                     |
                     v
             Manual Approval Gate
                     |
                     v
             Ansible Production
                  Promotion
                     |
                     v
                   Nginx
                     |
                     v
              AWS CloudNexus App
```

### Monitoring Architecture

```text
              AWS EC2 Instance
                     |
                     v
                Node Exporter
                  Port 9100
                     |
                     v
              Secure SSH Tunnel
                     |
                     v
                Master VM
                     |
                     v
                 Prometheus
                  Port 9090
                     |
                     v
                  Grafana
                  Port 3000
                     |
                     v
             Monitoring Dashboard
```

The SSH tunnel securely forwards Node Exporter metrics to the Master VM. EC2 port 9100 is not publicly exposed.

---

## Implementation Progress

### Day 1 - AWS Infrastructure

- Provisioned AWS EC2 infrastructure.
- Created and configured a custom VPC.
- Configured public subnet networking and security groups.
- Established remote Linux server access.
- Prepared the AWS environment for application deployment.

### Day 2 - Configuration Management

- Installed and configured Docker.
- Automated server configuration using Ansible.
- Created Ansible playbooks for Nginx setup and application deployment.
- Configured application container deployment.

### Day 3 - Jenkins CI/CD Pipeline

Implemented an automated Jenkins pipeline with the following stages:

1. **Checkout:** Retrieves the latest source code from GitHub.
2. **Generate Image Tag:** Creates a unique Docker image tag using the build number and Git commit.
3. **Build:** Builds the application Docker image.
4. **Test:** Runs application health and version checks.
5. **Push:** Pushes the validated image to Docker Hub.
6. **Deploy Candidate:** Uses Ansible to deploy the candidate container to AWS EC2.
7. **Production Approval:** Waits for manual approval through Jenkins.
8. **Promote to Production:** Uses Ansible to update the Nginx upstream to the approved candidate.

### Day 4 - AWS Integrations

- Integrated AWS services into the project infrastructure.
- Configured S3 storage.
- Implemented Terraform remote state storage using an S3 backend.
- Integrated AWS CloudWatch for EC2 monitoring and metric inspection.
- Used AWS CLI for infrastructure and monitoring operations.

### Day 5 - Monitoring and Observability

Implemented an EC2 monitoring stack using Prometheus, Grafana, and Node Exporter.

**Monitoring Components**

- **Node Exporter:** Collects Linux system metrics from the AWS EC2 instance.
- **Prometheus:** Scrapes and stores EC2 metrics at 15-second intervals.
- **Grafana:** Visualizes infrastructure metrics through a custom monitoring dashboard.
- **SSH Tunnel:** Securely forwards Node Exporter metrics from EC2 to the Master VM.
- **Jenkins Recovery Job:** Periodically checks the SSH tunnel and starts it again if the listener is unavailable.

**Grafana Dashboard Panels**

1. EC2 CPU Utilization
2. EC2 Memory Utilization
3. EC2 Root Disk Utilization
4. EC2 System Load (1m)

**Monitoring Verification**

- Verified Node Exporter metrics from EC2.
- Verified Prometheus target status as UP.
- Verified Prometheus datasource connectivity in Grafana.
- Confirmed all four dashboard panels display live metrics.
- Tested Jenkins scheduled SSH tunnel recovery after stopping the tunnel.

**Monitoring Architecture:**

Node Exporter → SSH Tunnel → Prometheus → Grafana

*Note: Scheduled tunnel recovery was tested successfully. Full Master VM reboot recovery has not yet been tested.*

---

## Production Deployment - Build #11

The Jenkins pipeline completed successfully in Build #11.

| Detail | Value |
|---|---|
| Jenkins Job | `CloudNexus-CI-CD` |
| Build Number | `11` |
| Git Commit | `6b8e365` |
| Docker Image | `jeevanjacob11/cloudnexus-app:build-11-6b8e365` |
| Pipeline Result | **SUCCESS** |
| Production Approval | Approved |
| Ansible Promotion | Successful |
| Production Nginx Upstream | `127.0.0.1:5004` |

### Latest Production Deployment - Build #15

The latest Jenkins pipeline completed successfully in Build #15, including isolated candidate deployment, manual approval, and automated production promotion.

| Detail | Value |
|---|---|
| Jenkins Job | `CloudNexus-CI-CD` |
| Build Number | `15` |
| Git Commit | `d829e6b` |
| Docker Image | `jeevanjacob11/cloudnexus-app:build-15-d829e6b` |
| Pipeline Result | **SUCCESS** |
| Candidate Port | `5004` |
| Previous Production Port | `5002` |
| Production Nginx Upstream | `127.0.0.1:5004` |
| Application Version | `2.0` |

### Deployment Improvements

- Deploys candidates using unique, build-specific container names.
- Keeps the existing production container running during candidate deployment.
- Verifies candidate health and application version before promotion.
- Requires manual Jenkins approval before production deployment.
- Backs up the Nginx configuration before switching traffic.
- Validates and reloads Nginx during promotion.
- Verifies production health and version after promotion.

### Jenkins Build #15 Success

![Jenkins Build #15 Success](assets/screenshots/jenkins-build-15-success.png)

---

## Production Verification

**Health Endpoint**

```json
{
  "application": "AWS CloudNexus",
  "status": "healthy"
}
```

**Application Information Endpoint**

```json
{
  "project": "AWS CloudNexus",
  "technology": "Python Flask",
  "version": "2.0"
}
```

---

## Monitoring and Observability

### Prometheus

Prometheus collects infrastructure metrics from the AWS EC2 instance through Node Exporter using a secure SSH tunnel.

- Scrape interval: 15 seconds
- Target: `172.18.0.1:9101`
- Job name: `cloudnexus-ec2`

### Grafana

Grafana provides a custom dashboard for monitoring the AWS EC2 instance.

**Dashboard:** AWS CloudNexus - EC2 Monitoring

**Dashboard Panels:**

- CPU utilization
- Memory utilization
- Root disk utilization
- One-minute system load

### Jenkins Tunnel Recovery

A separate Jenkins job named `CloudNexus-Metrics-Tunnel` runs periodically to check and restore the metrics SSH tunnel when its listener is unavailable.

This monitoring automation is kept separate from the main `CloudNexus-CI-CD` deployment pipeline.

### Grafana Dashboard Screenshot

![AWS CloudNexus EC2 Monitoring](assets/screenshots/grafana-ec2-monitoring.png)

---

## Project Screenshots

### 1. Jenkins CI/CD - Build #15 Success

![Jenkins Build #15 Success](assets/screenshots/jenkins-build-15-success.png)

### 2. Jenkins CI/CD - Build #11 Success

![Jenkins Build #11 Success](assets/screenshots/jenkins-build-11-success.png)

### 3. Ansible - Production Promotion

![Ansible Production Promotion](assets/screenshots/ansible-production-promotion.png)

### 4. Production Deployment Verification

![Production Verification](assets/screenshots/production-verification.png)

### 5. Grafana - EC2 Monitoring Dashboard

![Grafana EC2 Monitoring](assets/screenshots/grafana-ec2-monitoring.png)

---

## Ansible Automation

The project uses Ansible to automate server configuration and application deployment.

Important playbooks include:

- `ansible/setup-server.yml` - Installs and configures Nginx.
- `ansible/deploy.yml` - Deploys the application container.
- `ansible/deploy-candidate.yml` - Deploys the candidate application version.
- `ansible/promote-candidate.yml` - Promotes the candidate to production.

The promotion playbook includes a backup and rescue mechanism to restore the previous Nginx configuration if a promotion task fails within its protected block.

---

## Requirements

- AWS account
- Terraform
- Ansible Core
- `community.docker` collection 3.13.1
- Docker Engine
- Docker Compose
- Python Docker SDK
- Jenkins
- Prometheus
- Grafana
- Node Exporter
- Git and GitHub

---

## Repository Structure

```text
AWS-CloudNexus/
|
|-- ansible/
|   |-- setup-server.yml
|   |-- deploy.yml
|   |-- deploy-candidate.yml
|   |-- promote-candidate.yml
|   |-- inventory.example
|
|-- app/
|
|-- assets/
|   |-- cloudnexus-cover.png
|   |
|   |-- screenshots/
|       |-- jenkins-build-11-success.png
|       |-- jenkins-build-15-success.png
|       |-- ansible-production-promotion.png
|       |-- production-verification.png
|       |-- grafana-ec2-monitoring.png
|
|-- Dockerfile
|-- Jenkinsfile
|-- README.md
|-- .gitignore
```

*The repository structure may include additional application and configuration files.*

---

## Deployment

Configure the Ansible inventory using `ansible/inventory.example`.

**Run the server setup playbook:**

```bash
ansible-playbook -i inventory ansible/setup-server.yml
```

**Deploy the application:**

```bash
ansible-playbook -i inventory ansible/deploy.yml
```

---

## Future Enhancements

- AWS RDS integration
- Application Load Balancer
- Auto Scaling
- Route 53
- AWS SNS alert notifications
- AWS Lambda automation
- AWS Secrets Manager
- Full monitoring tunnel recovery validation after Master VM reboot
- Additional security improvements

---

## Project Status

| Phase | Status |
|---|---|
| Day 1 - AWS Infrastructure | Completed |
| Day 2 - Ansible and Docker | Completed |
| Day 3 - Jenkins CI/CD | Completed |
| Day 4 - AWS Integrations | Completed |
| Day 5 - Monitoring and Observability | Completed |
| Full Master VM Reboot Recovery Test | Pending |

---

## Author

**Jeevan Jacob**

B.Tech - Artificial Intelligence and Data Science

GitHub: [jeevan11jacob-svg](https://github.com/jeevan11jacob-svg)

LinkedIn: [Jeevan Jacob](https://linkedin.com/in/jeevan-jacob1)