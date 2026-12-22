## ECS Project - Uptime Kuma

## Objectives

The objective of the project is as follows:

Build, containerise and deploy an application using Docker, Terraform, and ECS, with HTTPS and a custom domain .

I am going to be deploying an open source application called Uptime Kuma , then deploy the application using the technologies listed
above.

## What is Uptime Kuma and why did you choose it ?

 I have chosen the open source app Uptime Kuma . It is a self hosted application that tracks the status of your website.
 I have chosen this app because it contains problems like an external database. Also the idea heavily relates to roles such as SRE which do monitor applications heavily. 
    

## Steps

1. Application Setup
2. Containerisation
3. Image Registry (ECR)
4. Set up Manually on AWS (ClickOps)
5. Set up Iac with Terraform
6. CI/CD Automation
7. HTTPS & DNS 



#### 1.  Application Setup 

```
cd app
npm run setup

node server/server.js

```


#### 2. Containerisation

This is the Dockerfile :

```
FROM node:22
WORKDIR /app
COPY  --chown=node:node  /app/package*.json ./  ---> changes the ownership to node from root.
RUN  npm ci --legacy-peer-deps
COPY /app .
RUN mkdir /app/data && chown node:node /app/data
RUN npm run build
EXPOSE 3001
USER node  ---> Running the container as non root user node.
CMD [ "node", "server/server.js" ]

```
- This Dockerfile now run as non-root user . This adds an extra layer of security, as it reduces the blast radius for compromised container.


Then run these commands to build image & run container

```
docker build -t <name_of_image> .
docker run -d -p 3001:3001  <name_of_image>

```


#### App 
<img width="1590" height="849" alt="image" src="https://github.com/user-attachments/assets/19c4b854-d46d-446a-bb4f-b9214a1f0bc5" />





#### 3. Pushing image to ECR

Steps:

1. Create ECR Repository
2. Follow the push commands :

```

aws ecr get-login-password --region {Input region} | docker login --username AWS --password-stdin XXXXX.dkr.ecr.region.amazonaws.com

docker build -t <tag> .

docker tag image:tag XXXXX.dkr.ecr.region.amazonaws.com/image:tag

docker push XXXXX.dkr.ecr.region.amazonaws.com/image:tag

```



#### 3 Terraform 


#### What is Terraform ?

Terrraform is IaC (Infrastructure as Code) tool that is used to automate the deploymnent of resources in the Cloud . It uses API calls
to achieve this.


#### Why Use Terraform  ?

Terraform is a widely recongnised tool that is the industry standard in DevOps . Terraform is very good at keeping track changes, making it easier to understnad my
existing infrastructure.


### How did I use Terraform to deploy my resources 

```
terraform init - Intialize the environment
terraform validate - checks whether the terraform code is correct
terraform fmt - format the code
terraform plan - Compares desired vs current state 
terraform apply - Applies the changes

```


##### Infra 


````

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



`````


###  Remote State Bootstrap

I used a separate bootstrap configuration to create the S3 bucket that stores my Terraform state, with versioning and state locking enabled. This solves the "chicken and egg" problem: Terraform needs a backend to store its state, but that backend has to exist before Terraform can use it. Keeping it separate also makes the setup easier to understand and replicate.

- **Versioning** keeps previous copies of the state file, so I can recover if it is corrupted or overwritten.
- **State locking** stops two Terraform runs from changing the state at the same time.




## Modules

I split my Terraform code into modules, following best practice. This reduces redundant code, keeps each part of the infrastructure separate, and makes the project easier to maintain and replicate.

- `modules.vpc` = VPC Module
- `modules.acm` = Route53 + ACM Module
- `modules.ecr` = ECR module
- `modules.ecs` = ECS Module
- `modules.alb` = ALB Modules



### CI/CD

This is the stage, where we are going to automate the deployment of our application using GitHub Actions.


### What is CI/CD ?


### Why use CI/CD ?



### CI/CD Stages

1. Build & Push

- Build Docker image and tag with SHA
- Push to ECR


````

name : Pushing Docker Image to AWS ECR.

on:
  push:
    branches: [main]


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
          REGISTRY: ${{ steps.ecr-login.outputs.registry }}
          REPOSITORY: upime-ecs
          IMAGE_TAG: ${{ github.sha }}
     run: |

          docker build -t $REGISTRY/$REPOSITORY:$IMAGE_TAG .
          docker push $REGISTRY/$REPOSITORY:$IMAGE_TAG
    

    
````

<img width="1599" height="722" alt="image" src="https://github.com/user-attachments/assets/a11e152f-a378-4c05-b214-33111ff1efa3" />


In order to give Githubs Actions access to my AWS Account, in order to perform actions to AWS services such as ECR , ECS.
I used an authentication protocol known as `OIDC`(Open ID Connet). This essentially gives my Github Actions short-term crendentials to perform action on my AWS Services. It does 
not handle , rotate any Secrets. It only performs its role that was assigned by the OIDC Provider.





