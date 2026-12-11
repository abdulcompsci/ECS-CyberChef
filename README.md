# CyberChef AWS ECS Fargate Deployment

## Contents
## Contents

- [Project Overview](#project-overview)
  - [Application Demo](#application-demo)
  - [Technology Stack](#technology-stack)
- [Architecture](#architecture)
- [Implementation](#implementation)
- [Monitoring and Alerting](#monitoring-and-alerting)
- [Design Decisions & Trade-offs](#design-decisions--trade-offs)
- [Lessons Learned](#lessons-learned)
- [Running Locally](#running-locally)
  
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
For containerising CyberChef the idea was to produce a lightweight and portable container image without including unnecessary dependencies in runtime stage, so I implemented a multi stage docker build separating the build process and run.

**Build Stage:**

I chose Node.js Alpine as the base image for the build stage because it provides a lightweight environment whilst ensuring compatibility with CyberChef, which requires Node.js and npm to install its dependencies and build the application.

Alpine also provides a smaller base image compared to standard Node.js images, reducing its storage requirements and the amount of data downloaded when pulling the image.

**Run Stage:**

I chose unprivileged Nginx Alpine as the base image for the runtime stage because CyberChef operates client-side, meaning Node.js is no longer required once the application has been built.

Ngninx is also suited well for static web pages since it can serve compiled HTML, CSS and JavaScript files directly to the user's browser without requiring Node.js or its build dependencies, therefore the final image contains fewer components and less storage space.

I also chose the unprivileged version of Nginx because it runs as a non-root user, limiting the permissions available within the container and reducing the potential impact of security vulnerabilities.

<img width="522" height="56" alt="Screenshot 2026-12-10 at 16 37 19" src="https://github.com/user-attachments/assets/dc838aa2-d9ae-4006-ae7b-db4204e1df34" />

As a result the final image has a local disk usage of 223 MB and a compressed size of 73.9 MB.


### Infrastructure as Code

**Infrastructure provisioning:**

I chose Terraform to provision and manage my infrastructure, allowing me to define its desired state through code rather than manually configuring resources in the AWS Management Console.

This makes the infrastructure reproducible and easier to maintain. It also allows proposed infrastructure changes to be reviewed using terraform plan before they are applied, reducing the risk of unintended modifications.

**Module Architecture:**

I structured my Terraform configuration using modules, separating the infrastructure into individual modules based on their responsibilities. This follows the principle of separation of concerns making the configuration easier to maintain and modify without unnecessarily affecting  unrelated components.

I also used variables and outputs to pass values between modules rather than hardcoding them throughout my configuration. This follows the DRY (Don't Repeat Yourself) principle which improves the reusability.For example in the VPC module it displays the subnet IDs as outputs, which are then used by the ALB and ECS modules. This allows modules to automatically reference the resources created by other modules, rather than requiring me to manually enter their values.



**Terraform Folder Structure:**

```text
infra/
├── .terraform.lock.hcl
├── main.tf
├── modules/
│   ├── acm/
│   ├── alb/
│   ├── ecr/
│   ├── ecs/
│   ├── iam/
│   ├── route53/
│   └── vpc/
├── output.tf
├── provider.tf
└── variables.tf
```

**Remote State Management**

I configured Amazon S3 as the remote backend for Terraform to store the state file rather than on my local machine.This is important because infrastructure provisioning was integrated into GitHub Actions pipeline, where each workflow runs in a environment allowing it to access the existing state of Terraform and manage previously provisioned resources instead of losing track of them.

Although this is an individual project, I wanted to follow practices related to collaborative environments where typically multiple engineers will access a shared state file and manage the same infrastructure.

**State locking**

When configuring my S3 as my remote backend I also implemented S3 native State locking which prevents multiple Terraform operations from modifying the same state simultaneously.For example, if two deployment pipelines attempt to modify the infrastructure at the same time, state locking ensures that only one operation can modify the state at a time, preventing multiple operations from overwriting each other's changes or a corrupt state.

### CI/CD
**Pipeline Overview**
I chose GitHub Actions to automate the build, deployment and destruction processes rather than manually executing them, making them more consistent and repeatable. The reason for opting for GitHub Actions rather than other platforms is its accessibility to integrate with my source code on GitHub and its integration with AWS through OIDC.

I separated the pipelines into three workflows (build, deploy and destroy), allowing me to execute them independently, providing greater control and making it easier to identify and troubleshoot issues.


**Build Pipeline**

The purpose of the build pipeline is to automate the process of building the Docker image, scanning it for vulnerabilities and publishing it to Amazon ECR.Once the image has been pushed to ECR, the pipeline updates the ECS task definition to reference the newly pushed image and updates the ECS service, which replaces the existing tasks with new ones. 

Grype Scanning was implemented as part of a security scan of the container image, before it is pushed to ECR, it is scanned to highlight and detect any vulnerabilities that should the developer be aware of before deployment.

When tagging and pushing images to ECR, i used the Git commit SHA to provide traceability between the image and its source code. Instead of using the latest tag, which can reference different image versions over time, using the Git commit SHA allows me to identify the exact commit from which an image was built, making it easier to troubleshoot issues and roll back to previous versions if needed.

<img width="900" height="500" alt="Screenshot 2026-12-11 at 08 19 42" src="https://github.com/user-attachments/assets/40615255-023d-4187-9847-1f5db24bd9cd" />

**Deploy Pipeline**

The purpose of the deployment pipeline is to automate the provisioning and changes of my AWS infrastructure using Terraform, removing the need to manually execute Terraform commands from my machine.

Before applying any infrastructure changes, I added several validation checks using terraform fmt, terraform validate and TFLint. The purpose of these checks is to maintain consistent formatting, identify any invalid configurations and detect issues before provisioning resources.

The pipeline then executes terraform plan to determine the planned infrastructure changes and then terraform apply to implement them.

I also added a deployment verification step to check if the application is accessible following the deployment.

<img width="900" height="500" alt="Screenshot 2026-12-09 at 08 38 35" src="https://github.com/user-attachments/assets/4b6cc1b8-fc93-4456-a894-57bcb33d8ecc" />

**Destroy Pipeline**

The purpose of the destroy pipeline is to automate the deletion of AWS resources provisioned through Terraform rather than manually deleting individual resources through the AWS Console.

This is particularly useful for short lived environments such as development and testing, allowing to remove resources when they are no longer needed to avoid big AWS costs.



### Security

## Monitoring and Alerting

## Design Decisions & Trade-offs

## Running Locally


## Lessons Learned
