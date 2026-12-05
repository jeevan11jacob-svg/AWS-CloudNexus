# AWS CloudNexus - Ansible Automation

This directory contains Ansible playbooks for configuring
and deploying the AWS CloudNexus application.

## Files

- ansible/setup-server.yml: Installs and enables Nginx.
- ansible/deploy.yml: Pulls the Docker image and manages the application container.
- ansible/inventory.example: Sample inventory configuration.

## Requirements

- Ansible Core
- community.docker collection 3.13.1
- Docker Engine
- Python Docker SDK

## Deployment

Configure your inventory using inventory.example.

Run:

ansible-playbook -i inventory ansible/setup-server.yml

ansible-playbook -i inventory ansible/deploy.yml
