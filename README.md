![AWS CloudNexus](assets/cloudnexus-cover.png)

# AWS CloudNexus

### End-to-End AWS Cloud Deployment and CI/CD Automation

An end-to-end DevOps project demonstrating AWS infrastructure, containerization, configuration management, automated CI/CD, and controlled production deployments.

---

## Project Overview

AWS CloudNexus demonstrates how an application can be built, tested, containerized, and deployed to AWS EC2 using modern DevOps tools.

The project integrates Terraform, AWS, Docker, Ansible, Jenkins, GitHub, and Nginx to create an automated deployment workflow with a manual production approval gate.

## Technology Stack

| Category | Technologies |
|---|---|
| Cloud | AWS EC2, VPC, Security Groups |
| Infrastructure as Code | Terraform |
| Configuration Management | Ansible |
| CI/CD | Jenkins |
| Containerization | Docker |
| Web Server / Reverse Proxy | Nginx |
| Application | Python Flask |
| Version Control | Git, GitHub |
| Container Registry | Docker Hub |
| Operating Systems | Linux, Ubuntu, Rocky Linux |

## Architecture

```text
             Developer
                 |
                 v
              GitHub
                 |
                 v
              Jenkins
                 |
       +---------+---------+
       |                   |
       v                   v
   Build Image         Test Image
       |                   |
       +---------+---------+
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

## Implementation Progress

### Day 1 - AWS Infrastructure

- Provisioned AWS EC2 infrastructure.
- Configured networking and security groups.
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

## Production Verification

**Health endpoint**

```json
{
  "application": "AWS CloudNexus",
  "status": "healthy"
}
```

**Application information endpoint**

```json
{
  "project": "AWS CloudNexus",
  "technology": "Python Flask",
  "version": "2.0"
}
```

## Project Screenshots

### 1. Jenkins CI/CD - Build #15 Success

![Jenkins Build #15 Success](assets/screenshots/jenkins-build-15-success.png)

### 2. Jenkins CI/CD - Build #11 Success

![Jenkins Build #11 Success](assets/screenshots/jenkins-build-11-success.png)

### 3. Ansible - Production Promotion

![Ansible Production Promotion](assets/screenshots/ansible-production-promotion.png)

### 4. Production Deployment Verification

![Production Verification](assets/screenshots/production-verification.png)

## Ansible Automation

The project uses Ansible to automate server configuration and application deployment.

Important playbooks include:

- `ansible/setup-server.yml` - Installs and configures Nginx.
- `ansible/deploy.yml` - Deploys the application container.
- `ansible/deploy-candidate.yml` - Deploys the candidate application version.
- `ansible/promote-candidate.yml` - Promotes the candidate to production.

The promotion playbook includes a backup and rescue mechanism to restore the previous Nginx configuration if a promotion task fails within its protected block.

## Requirements

- Ansible Core
- community.docker collection 3.13.1
- Docker Engine
- Python Docker SDK
- Jenkins
- AWS account
- Git and GitHub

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
|
|-- Dockerfile
|-- Jenkinsfile
|-- README.md
|-- .gitignore
```

*The repository structure may include additional application and configuration files.*

## Deployment

Configure the Ansible inventory using `ansible/inventory.example`.

Run the server setup playbook:

```bash
ansible-playbook -i inventory ansible/setup-server.yml
```

Deploy the application:

```bash
ansible-playbook -i inventory ansible/deploy.yml
```

## Future Enhancements

- AWS RDS integration
- Application Load Balancer
- Auto Scaling
- Route 53
- CloudWatch and SNS monitoring
- AWS Lambda automation
- AWS Secrets Manager
- Prometheus and Grafana monitoring
- Security improvements

## Project Status

| Phase | Status |
|---|---|
| Day 1 - AWS Infrastructure | Completed |
| Day 2 - Ansible and Docker | Completed |
| Day 3 - Jenkins CI/CD | Completed |
| Day 4 - AWS Integrations | Completed |
| Day 5 - Monitoring and Security | Planned |

---

## Author

**Jeevan Jacob**

B.Tech - Artificial Intelligence and Data Science

GitHub: [jeevan11jacob-svg](https://github.com/jeevan11jacob-svg)

LinkedIn: [Jeevan Jacob](https://linkedin.com/in/jeevan-jacob1)
