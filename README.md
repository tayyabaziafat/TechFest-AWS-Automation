
# Automated Tech Fest Website Deployment on AWS

## Project Overview
This project automates the deployment of a University Tech Fest website using Terraform and Ansible.

Terraform creates AWS infrastructure, while Ansible configures the EC2 instances and deploys the website.

## Technologies Used
- AWS
- Terraform
- Ansible
- Ubuntu
- Nginx
- GitHub
- Amazon S3
- Application Load Balancer

## Architecture
- One VPC with CIDR 10.0.0.0/16
- Two public subnets in different Availability Zones
- One Internet Gateway
- One public route table
- Two Ubuntu EC2 instances
- Security Groups
- One Application Load Balancer
- One S3 remote state bucket

## Network Design
The VPC uses 10.0.0.0/16.
Two public subnets use 10.0.1.0/24 and 10.0.2.0/24.

The subnets are located in separate Availability Zones for better availability.

## Web Server
Nginx is selected because it is lightweight and efficient.

Ansible deploys the website template to both EC2 instances.

## Security
- SSH is restricted to the administrator's IP.
- HTTP traffic is accepted through the load balancer.
- Private SSH keys are never uploaded to GitHub.
- Terraform state is stored in an encrypted S3 bucket.
- Gitignore prevents sensitive files from being committed.

## Extra Feature
A dynamic Jinja2 website template displays the hostname of each EC2 instance.

This allows us to verify load balancing.

## Deployment Commands

Initialize:
terraform init

Validate:
terraform validate

Preview:
terraform plan

Deploy:
terraform apply

Test Ansible:
ansible -i ansible/inventory.ini webservers -m ping

Run playbook:
ansible-playbook -i ansible/inventory.ini ansible/playbook.yml

Destroy:
terraform destroy

## Cost Management
Small EC2 instances are used to reduce costs.
Unused resources are removed using terraform destroy.

The S3 state bucket is managed separately.
# TechFest-AWS-Automation
