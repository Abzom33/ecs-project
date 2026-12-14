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





##### Improvements 

