# ECS Project - Uptime Kuma

## Objectives

The objective of the project is as follows:

Build, containerise and deploy an application using Docker, Terraform and ECS, with HTTPS and a custom domain.

I am going to be deploying an open source application called Uptime Kuma, using the technologies listed above.

## What is Uptime Kuma and why did I choose it?

I have chosen the open source app Uptime Kuma. It is a self-hosted application that tracks the status of your website.

I have chosen this app because it contains problems like an external database. Also, the idea heavily relates to roles such as SRE, which do monitor applications heavily.

## Steps

1. Application Setup
2. Containerisation
3. Image Registry (ECR)
4. Set up Manually on AWS (ClickOps)
5. Set up IaC with Terraform
6. CI/CD Automation
7. HTTPS & DNS

## 1. Application Setup

```bash
cd app
npm run setup

node server/server.js
```

## 2. Containerisation

This is the Dockerfile:

```dockerfile
FROM node:22
WORKDIR /app
# Changes the ownership to node from root
COPY --chown=node:node /app/package*.json ./
RUN npm ci --legacy-peer-deps
COPY /app .
RUN mkdir /app/data && chown node:node /app/data
RUN npm run build
EXPOSE 3001
# Running the container as non-root user node
USER node
CMD [ "node", "server/server.js" ]
```

This Dockerfile now runs as a non-root user. This adds an extra layer of security, as it reduces the blast radius of a compromised container.

Then run these commands to build the image and run the container:

```bash
docker build -t <name_of_image> .
docker run -d -p 3001:3001 <name_of_image>
```

### App

<img width="1590" height="849" alt="Uptime Kuma running" src="https://github.com/user-attachments/assets/19c4b854-d46d-446a-bb4f-b9214a1f0bc5" />

## 3. Pushing Image to ECR

Steps:

1. Create an ECR repository
2. Follow the push commands:

```bash
aws ecr get-login-password --region <region> | docker login --username AWS --password-stdin XXXXX.dkr.ecr.<region>.amazonaws.com

docker build -t <image>:<tag> .

docker tag <image>:<tag> XXXXX.dkr.ecr.<region>.amazonaws.com/<image>:<tag>

docker push XXXXX.dkr.ecr.<region>.amazonaws.com/<image>:<tag>
```

## 5. Terraform

### What is Terraform?

Terraform is an IaC (Infrastructure as Code) tool that is used to automate the deployment of resources in the cloud. It uses API calls to achieve this.

### Why use Terraform?

Terraform is a widely recognised tool that is the industry standard in DevOps. Terraform is very good at keeping track of changes, making it easier to understand my existing infrastructure.

### How did I use Terraform to deploy my resources?

| Command | What it does |
| --- | --- |
| `terraform init` | Initialises the environment |
| `terraform validate` | Checks whether the Terraform code is correct |
| `terraform fmt` | Formats the code |
| `terraform plan` | Compares desired vs current state |
| `terraform apply` | Applies the changes |

### Infra

```
ecs-project/
├── app/
├── infra/
│   ├── .terraform/
│   ├── bootstrap/
│   ├── modules/
│   │   ├── acm/
│   │   │   ├── outputs.tf
│   │   │   ├── route53.tf
│   │   │   └── variables.tf
│   │   ├── alb/
│   │   │   ├── alb.tf
│   │   │   ├── outputs.tf
│   │   │   └── variables.tf
│   │   ├── ecr/
│   │   │   ├── ecr.tf
│   │   │   ├── outputs.tf
│   │   │   └── variables.tf
│   │   ├── ecs/
│   │   │   ├── ecs.tf
│   │   │   └── variables.tf
│   │   └── vpc/
│   │       ├── outputs.tf
│   │       ├── variables.tf
│   │       └── vpc.tf
│   ├── .terraform.lock.hcl
│   ├── main.tf
│   ├── outputs.tf
│   ├── provider.tf
│   ├── terraform.tfvars
│   └── variables.tf
```

### Remote State Bootstrap

I used a separate bootstrap configuration to create the S3 bucket that stores my Terraform state, with versioning and state locking enabled. This solves the "chicken and egg" problem: Terraform needs a backend to store its state, but that backend has to exist before Terraform can use it. Keeping it separate also makes the setup easier to understand and replicate.

- **Versioning** keeps previous copies of the state file, so I can recover if it is corrupted or overwritten.
- **State locking** stops two Terraform runs from changing the state at the same time.

### Modules

I split my Terraform code into modules, following best practice. This reduces redundant code, keeps each part of the infrastructure separate, and makes the project easier to maintain and replicate.

- `module.vpc` = VPC module
- `module.acm` = Route53 + ACM module
- `module.ecr` = ECR module
- `module.ecs` = ECS module
- `module.alb` = ALB module

## 6. CI/CD

This is the stage where we are going to automate the deployment of our application using GitHub Actions.

### What is CI/CD?

CI/CD stands for Continous Integration (CI) and Continous Deployment & Delivery (CD). It describes the series of steps the code goes through from the moment, the code
is commited . CI describes the process of multiple people (usually a Team) Integrating code changes into a shared repo such as GitHub. CD (Continous Deploymet) is about assuming that the code passes all stages of the production pipeline, the code is deployed. CD (Continous Delivery) ensures that a software can be realased , reliably at any time.

### Why use CI/CD?

There are many reasons why it's good to use CI/CD in your workflow

1. Collaboration = By intergrating work frequently , it encourages better colloboration . It creates a sense of responsibilty
2. Automation = This reduces manual errors and frees up time to focus on more important issues
3. Continous Feedback = You get feedback more frequently thus reducing error and improve code quality
4. Consistency = The CI/CD process ensures consistency as process is tested across different environment



### CI/CD Stages

#### 1. Build & Push

This pipeline will :

- Build Docker image and tag with SHA
- Push to ECR

````
name : Pushing Docker Image to AWS ECR.

on:
  push:
    branches: [main]
    paths-ignore:
      - '**.md'

 
permissions:
  id-token: write   
  contents: read 
  
jobs:
  build:

    runs-on: ubuntu-latest
    steps:
    - name: Checkout Code
      uses: actions/checkout@v6
  

    - uses: aws-actions/configure-aws-credentials@v6.3.3
      with:
        role-to-assume: ${{secrets.OIDC_ROLE_ARN}}
        aws-region: us-east-1
    
    
    - uses: aws-actions/amazon-ecr-login@v2
      id: ecr-login
    - 
     env:
          REGISTRY: ${{ steps.ecr-login.outputs.registry}}
          REPOSITORY: upime-ecs
          IMAGE_TAG: ${{ github.sha}}
    
     run: |
    
          docker build -t $REGISTRY/$REPOSITORY:$IMAGE_TAG .
          docker push $REGISTRY/$REPOSITORY:$IMAGE_TAG
    

    
````

<img width="1599" height="722" alt="GitHub Actions build and push workflow" src="https://github.com/user-attachments/assets/a11e152f-a378-4c05-b214-33111ff1efa3" />

#### OIDC

In order to give GitHub Actions access to my AWS account, so it can perform actions on AWS services such as ECR and ECS, I used an authentication protocol known as `OIDC` (OpenID Connect). This essentially gives my GitHub Actions short-term credentials to perform actions on my AWS services. There are no long-lived AWS keys to store or rotate. It can only do what its assigned IAM role allows.



## 2 . Terraform Init , Plan and Apply Pipeline 



````

name: Terraform Pipeline

on:
  workflow_run:
    workflows: [Pushing Docker Image to AWS ECR.]
    branches: [main]
    types:
      - completed


concurrency :
  group : ${{github.ref}}
  cancel-in-progress: false

permissions:
  id-token: write   
  contents: read 


jobs:
    build:
        if: ${{github.event.workflow_run.conclusion == 'success'}}
        runs-on: ubuntu-latest
        defaults:
          run:
            working-directory: ./infra
        steps:
        - name: Checkout Code
          uses: actions/checkout@v6
          with:
              ref: ${{github.event.workflow_run.head_sha}}
        
  

        - name: Show all files in current directory 
          run:  pwd && ls -al

        - name: OIDC Setup
          uses: aws-actions/configure-aws-credentials@v6.3.3
          with:
            role-to-assume: ${{secrets.OIDC_ROLE_ARN}}
            aws-region: us-east-1

        - name: Terraform Setup
          uses: hashicorp/setup-terraform@v4

       

        - name: Terraform Init
          run: terraform init

        - name: Terraform Validate
          run: terraform validate

        - name: Format Terraform Code
          run:  terraform fmt
          
        - name: Terraform Plan Setup
          env:
             TF_VAR_cidr_ipv4: ${{ secrets.CIDR_IPV4 }}
             TF_VAR_image_tag: ${{github.event.workflow_run.head_sha}}
            
          run: terraform plan -input=false -out=tfplan


        - name: terraform apply
          run: terraform apply -input=false -auto-approve tfplan

        
         
          
    
    
    
        

        
        

````


This `terraform-deploy.yml` pipeline will now wait for the `docker.yml` to run first. This is done to ensure that the ECS Service will have a Image to pull from the ECR. This pipeline use  OIDC to give my Github Action permission to perform actions such as creating VPC , Clusters etc. Which is what will this pipeline will do. Then it will run the commands `terraform init` , `terraform plan` and `terraform apply`.This `terraform-deloy.yml` pipeline will automatically run when pushed to main. Then it will use OIDC to give my Github Action permission to perform actions such as creating VPC , Clusters etc. Which is what will this pipeline will do. Then it will run the commands `terraform init` , `terraform plan` and 
 `terraform apply`.

### Outcome:

<img width="1593" height="731" alt="Screenshot 2026-12-28 225348" src="https://github.com/user-attachments/assets/e079772a-e9b2-49ea-955a-5e4420d44a09" />



## Terraform destroy Pipeline 

This Pipeline workflow uses a `workflow_dispatch`. This means this workflow is triggered manually, you have to press the button "Run Workflow" in order to start it or else the pipeline will not run at all. This is great because we don't want run a terraform destroy automatically.

This is the Pipeline :

````
name: Terraform Destroy Pipeline

on:
    
           
    workflow_dispatch:
      inputs:
        confirm:
          description: 'Type "destroy" to confirm'
          required: true
          type: string
                 
concurrency :
  group : ${{github.ref}}
  cancel-in-progress: false

permissions:
  id-token: write   
  contents: read 


jobs:
    deploy:

        if: ${{inputs.confirm == 'destroy'}}
        runs-on: ubuntu-latest
        defaults:
          run:
            working-directory: ./infra
        steps:
        - name: Checkout Code
          uses: actions/checkout@v6
        
  

        - name: Show all files in current directory 
          run:  pwd && ls -al

        - name: OIDC Setup
          uses: aws-actions/configure-aws-credentials@v6.3.3
          with:
            role-to-assume: ${{secrets.OIDC_ROLE_ARN}}
            aws-region: us-east-1

        - name: Terraform Setup
          uses: hashicorp/setup-terraform@v4

       

        - name: Terraform Init
          run: terraform init
          
        - name: Terraform Plan Setup
          env:
             TF_VAR_cidr_ipv4: ${{ secrets.CIDR_IPV4 }}
             TF_VAR_IMAGE_TAG: destroy
            
          run: terraform plan -destroy -input=false -out=tfplan


        - name: terraform destroy
          run: terraform apply  -input=false  -auto-approve tfplan

      
````



### Adding Security Scanning

The reason why we want Security Scanning in our Pipeline is to prevent any security vulnrenabilities form leaving our code and to 
strenghten the security of our application. It also ensures that our code follows best practises and overall improve code quality.


We are using a widely popular Security Scanning tool known as Checkov. We are integrating this directly into our CI/CD.


### What is Checkov ?

Checkov is a code analysis tool that is used to scan for security vulnrenabilites for your code deployes any infrastructure. I choose this tool
because it is widely used tool that is known for its robust protocols and it works both in Terraform (IaC) and Docker. Which makes it perfect for 
my application that uses both Docker and Terraform.


## Implemetation


```

      - name: Checkov Github Actions
          uses: bridgecrewio/checkov-action@v12
          with:
            directory: ./infra
            output_format: cli,sarif
            output_file_path: console,results.sarif

      
        
        - name:  Upload SARIF file
          if: always() 
          uses: github/codeql-action/upload-sarif@v4
          with:
            sarif_file: results.sarif


```


## Results

It dected around 24 vulnrenabilites in our Terraform Code.


<img width="955" height="487" alt="image" src="https://github.com/user-attachments/assets/9a277355-a862-40cf-9721-4b19352525c1" />




Now it detects 0 vulrenabilites.

