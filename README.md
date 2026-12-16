# CyberChef AWS ECS Fargate Deployment

## Contents
- [Project Overview](#project-overview)
  - [What is this project?](#what-is-this-project)
  - [Why CyberChef?](#why-cyberchef)
  - [Why ECS?](#why-ecs)
  - [Intended Usage](#intended-usage)
  - [Application Demo](#application-demo)
  - [Technology Stack](#technology-stack)
- [Architecture](#architecture)
- [Implementation](#implementation)
  - [Containerisation](#containerisation)
  - [Infrastructure as Code](#infrastructure-as-code)
  - [CI/CD](#cicd)
- [Monitoring and Alerting](#monitoring-and-alerting)
- [Design Decisions & Trade-offs](#design-decisions--trade-offs)
- [Known Limitations](#known-limitations)
- [Running Locally](#running-locally)
  - [Prerequisites](#prerequisites)
- [Lessons Learned](#lessons-learned)
  
## Project Overview

### What is this project?
This project is an end to end deployment of Cyberchef, an open source web application for data encoding, decoding, encryption and analysis on AWS ECS Fargate. 

The main focus of this project is the DevOps implementation of it, from containerisation and infrastructure provisioning to automated deployments and monitoring. The infrastructure is designed with an emphasis on high availability, security and automation.
### Why CyberChef?

The reason I chose CyberChef is the the amount of functionality it offers engineers through a single application. For example a security analyst investigating suspicious data,devops engineers decoding base 64 configurations to software engineers debugging and transforming data, showing its practicality across multiple areas of technology.

What I particularly like about CyberChef is how its makes complex operations easily accessible without requiring users to write custom scripts or rely on third party tools.Given its client side processing means its very useful when dealing with sensitive data, as users can perform operations without sending their data to an external processing server.

I also see CyberChef being particularly useful as a shared tool across different engineering teams within an organisation. Rather than relying on separate tools for encoding, encryption, hash generation, file analysis and data manipulation, CyberChef brings these operations together through a single interface. Its recipe-based approach allows engineers to save and share sequences of operations, making it easier for others to reproduce the same results without having to understand or rewrite the underlying scripts. This is where I saw the value in self-hosting CyberChef, as it could provide teams with a consistent, centrally maintained tool for carrying out everyday technical tasks.

### Why ECS?
You might be wondering why I chose to host this application on ECS rather than EKS, Vercel or even S3 and CloudFront.

For me, the main focus of this project wasn't simply to host an application but to challenge myself and gain hands on experience with an end-to-end deployment.

What I particularly liked about ECS Fargate was that I could deploy and manage containers without having to provision and maintain the underlying servers myself.This allowed me to spend more time with the actual implementation.

Although there are simpler and cheaper ways to host CyberChef, I felt I would learn much more by taking this approach.

### Intended usage
When designing the infrastructure, I focused on supporting small-scale usage, similar to how CyberChef could be used as an internal engineering tool within an organisation, rather than a large public-facing service expecting thousands of concurrent users. Since CyberChef performs its operations directly within the user's browser, the main responsibility of the hosting infrastructure is to serve the application rather than handle its data processing.

### Application Demo


https://github.com/user-attachments/assets/73c2991c-ed9b-4044-a015-c95f78e7bb20 


### Technology Stack

- **Cloud Platform:** AWS
- **Containerisation:** Docker, Nginx, Node.js
- **Container Orchestration:** Amazon ECS Fargate
- **Container Registry:** Amazon ECR
- **Infrastructure as Code:** Terraform
- **CI/CD:** GitHub Actions
- **Networking:** VPC, Public and Private Subnets, Internet Gateway, NAT Gateways, Route Tables, Application Load Balancer, Target Groups
- **DNS & TLS:** Amazon Route 53, AWS Certificate Manager (ACM)
- **Domain Registration:** Cloudflare
- **Security:** IAM, OIDC, Security Groups
- **Vulnerability Scanning:** Grype
- **Monitoring & Logging:** Amazon CloudWatch
- **Infrastructure Validation:** Terraform Validate, TFLint
- **Remote State Management:** Amazon S3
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

<img width="750" alt="Screenshot 2026-12-10 at 16 37 19" src="https://github.com/user-attachments/assets/dc838aa2-d9ae-4006-ae7b-db4204e1df34" />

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

<img width="750" alt="Screenshot 2026-12-11 at 08 19 42" src="https://github.com/user-attachments/assets/40615255-023d-4187-9847-1f5db24bd9cd" />

**Deploy Pipeline**

The purpose of the deployment pipeline is to automate the provisioning and changes of my AWS infrastructure using Terraform, removing the need to manually execute Terraform commands from my machine.

Before applying any infrastructure changes, I added several validation checks using terraform fmt, terraform validate and TFLint. The purpose of these checks is to maintain consistent formatting, identify any invalid configurations and detect issues before provisioning resources.

The pipeline then executes terraform plan to determine the planned infrastructure changes and then terraform apply to implement them.

I also added a deployment verification step to check if the application is accessible following the deployment.

<img width="750" alt="Screenshot 2026-12-09 at 08 38 35" src="https://github.com/user-attachments/assets/4b6cc1b8-fc93-4456-a894-57bcb33d8ecc" />

**Destroy Pipeline**

The purpose of the destroy pipeline is to automate the deletion of AWS resources provisioned through Terraform rather than manually deleting individual resources through the AWS Console.

This is particularly useful for short lived environments such as development and testing, allowing to remove resources when they are no longer needed to avoid big AWS costs.

<img width="800" alt="Screenshot 2026-12-11 at 08 46 27" src="https://github.com/user-attachments/assets/35e583b5-5ada-4e00-a031-5e539ca31b14" />


## Monitoring and Alerting

**Application Health Monitoring**

I configured health checks within the ALB target group to continuously monitor the health of my ECS tasks by sending HTTP requests to the application root path on port 8080.

This allows the ALB to continuously check whether each ECS task is functioning correctly. If a task repeatedly fails its health checks, then the ALB marks it as unhealthy and stops routing incoming traffic to it, provided other healthy targets remain available. 

As shown below both ECS tasks are registered as healthy targets across two separate Availability Zones.

<img width="750" alt="ALB Target Group Health Checks" src="https://github.com/user-attachments/assets/95e3e5fb-240e-4a2f-b545-d729a5f54dac" />


**Centralised logging**

I configured the awslogs log driver within my ECS task definition to automatically forward container logs to Amazon CloudWatch Logs. This provides a centralised location where I can access logs from multiple ECS tasks without needing to access individual containers directly.

As ECS Fargate tasks are ephemeral, they can be stopped and replaced during deployments or failures. Without centralised logging, investigating issues from previously terminated containers becomes more difficult. So by forwarding logs to CloudWatch i can investigate logs even after the original container has been terminated.

As shown below, CloudWatch Logs is successfully collecting container logs, and keeps displaying HTTP health check requests from the ALB at 30 second intervals. The HTTP 200 status codes indicate that the application is responding successfully.

<img width="750" alt="Screenshot 2026-12-09 at 10 17 11" src="https://github.com/user-attachments/assets/1186e470-eff5-4ede-8474-709e1d2ff176" />

**Cloudwatch alarms**

CloudWatch alarm was implemented to monitor the average CPU utilisation of my ECS service and identify potential performance issues. The alarm is triggered when CPU utilisation reaches or exceeds 80% for two consecutive 1 minute evaluation periods.

The reason for configuring two evaluation periods rather than one was to prevent temporary spikes in CPU utilisation from triggering the alarm.

I also integrated the CloudWatch alarm with the ECS deployment rollback. If a new deployment triggers the alarm during deployment monitoring, ECS can automatically roll back to the previous successful deployment, reducing potential downtime.

As shown below, CPU utilisation remained significantly below the configured threshold of 80% throughout the displayed monitoring period resulting in the CloudWatch alarm maintaining an 'OK' state.

<img width="750" alt="Screenshot 2026-12-09 at 09 55 53" src="https://github.com/user-attachments/assets/e59953a8-107a-4d0f-98a0-0ee80e05ceea" />

## Design Decisions & Trade-offs

**Multi-AZ deployment**

I designed my infrastructure across two Availability Zones rather than relying on a single Availability Zone. This is because By distributing ECS tasks across separate Availability Zones, I reduce the risk of an Availability Zone failure making the entire application unavailable.

The trade off with is approach is that it introduces additional costs compared to using a single shared NAT gateway, as each gateway incurs hourly charges. It also adds complexity to the network configuration, as each private subnet requires routing to its NAT gateway. However, I wanted to gain practical experience in implementing infrastructure that prioritises availability and resilience

**Dedicated NAT Gateways**

Two Nat Gateways was implemented (one in each AZ) rather than using a single NAT gateway shared between both private subnets. This reduces cross-AZ dependencies and removes a single point of failure for outbound internet connectivity.

The main trade off with this approach is the additional cost, as each NAT gateway incurs hourly charges. A single NAT gateway would have been more cost effective but would have introduced a shared dependency between both Availability Zones.

**Fixed Capacity and Auto Scaling:**

I configured the ECS service with a fixed desired count of two tasks, distributed across two Availability Zones. Since CyberChef is a lightweight and client-side application, I chose a fixed capacity rather than introducing additional complexity through auto scaling.

The trade off with this approach is that the service cannot automatically increase its capacity in response to higher traffic or reduce its capacity during periods of low demand.However, in a production environment I would consider implementing ECS Service Auto Scaling using metrics such as CPU utilisation, ALB requests etc.

## Known Limitations

**Docker Image Vulnerabilities:**

The Grype vulnerability scan identified high-severity vulnerabilities within
my Docker image, which I have not yet addressed. The scan report is uploaded
as an artifact for further investigation, but the build
pipeline currently allows the image to be published to ECR despite these
findings.

Going forward, I would like to spend more time understanding the
vulnerabilities identified, investigating their causes and applying fixes
where possible. 

## Running Locally

### Prerequisites

Ensure the following tools are installed:

- Git
- Docker

### 1. Clone the repository

```bash
git clone https://github.com/abdulcompsci/ECS-CyberChef.git
cd ECS-CyberChef
```

### 2. Build the Docker image

```bash
docker build -t cyberchef .
```

### 3. Run the container

```bash
docker run -d --name cyberchef -p 8080:8080 cyberchef
```

### 4. Access the application

Open your browser and navigate to:

http://localhost:8080

### 5. Stop and remove the container

```bash
docker stop cyberchef
docker rm cyberchef
```

## Lessons Learned

This was a tough project, as it was an end-to-end deployment with various components connected to each other. It taught me so much, and there were some issues and things I'd like to discuss below.

CI/CD Pipelines:

When I started implementing CI/CD, I didn't initially realise how much it connects everything together. One thing I particularly struggled with was IAM permissions, from assuming IAM roles through OIDC to providing the correct permissions for Terraform to provision and modify my infrastructure.

After spending time reading documentation and going through discussions on Reddit, I started to understand why certain permissions were required and why my pipeline kept failing. Rather than just granting broader permissions to get the pipeline working, I wanted to understand what was actually causing the issue and which permissions were missing.

Vulnerability in docker pipeline:

When adding vulnerability scanning to my build pipeline, I noticed that the scan kept failing because high-severity vulnerabilities were being identified within my Docker image. Up until that point, my main focus was getting the image to build and the application to run successfully, so I hadn't given much thought to the vulnerabilities that could exist within the image itself.

This made me realise that just because an application builds and runs successfully doesn't necessarily mean it is secure. It also made me more conscious of the base images and dependencies I choose and the importance of regularly scanning images for vulnerabilities.

Overall, this  project helped me improve a lot technically and was a valuable learning experience, I'm looking forward to taking what I've learned into my next project and continuing to improve!



