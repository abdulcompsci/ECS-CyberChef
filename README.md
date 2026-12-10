# CyberChef AWS ECS Fargate Deployment

## Contents

- [Project Overview](#project-overview)
- [Architecture](#architecture)
- [Implementation](#implementation)
- [Monitoring and Alerting](#monitoring-and-alerting)
- [Getting Started](#getting-started)
- [Design Decisions & Trade-offs](#design-decisions--trade-offs)
- [Lessons Learned](#lessons-learned)

## Project Overview

### What is this project
This project is an end to end deployment of Cyberchef, an open source web application for data encoding, decoding, encryption and analysis on AWS ECS Fargate. 

The main focus of this project is the DevOps implementation of it, from containerisation and infrastructure provisioning to automated deployments and monitoring. The infrastructure is designed with an emphasis on high availability, security and automation.
### Why CyberChef

The reason I chose CyberChef is the the amount of functionality it offers engineers through a single application. For example a security analyst investigating suspicious data,devops engineers decoding base 64 configurations to software engineers debugging and transforming data, showing its practicality across multiple areas of technology.

What I particularly like about CyberChef is how its makes complex operations easily accessible without requiring users to write custom scripts or rely on third party tools.Given its client side processing means its very useful when dealing with sensitive data, as users can perform operations without sending their data to an external processing server.


### Application Demo


https://github.com/user-attachments/assets/73c2991c-ed9b-4044-a015-c95f78e7bb20 






### Technology Stack

- **Cloud Platform:** AWS
- **Containerisation:** Docker
- **Container Orchestration:** ECS Fargate
- **Container Registry:** ECR
- **Infrastructure as Code:** Terraform
- **CI/CD:** GitHub Actions
- **Networking:** VPC, ALB, NAT Gateway
- **DNS & TLS:** Route 53, ACM
- **Security:** IAM, OIDC, Grype
- **Monitoring & Logging:** CloudWatch
- **Remote State:** S3
- **Version Control:** Git, GitHub


## Architecture
<p align="center">
  <img width="650" alt="CyberChef Architecture" src="https://github.com/user-attachments/assets/25cfb2d9-005b-4abe-8774-888954c6d4f3" />
</p>

## Implementation

### Containerisation

### Infrastructure as Code

### CI/CD

### Security

## Monitoring and Alerting

## Getting Started

### Prerequisites

### Running Locally

### Deploying to AWS

### Destroying the Infrastructure

## Design Decisions & Trade-offs

## Lessons Learned
