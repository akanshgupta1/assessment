# Demo App Deployment on Amazon EKS

A complete guide to deploying a **Flask + MongoDB** demo application on **Amazon EKS** using **Terraform**, **Helm**, and **AWS ECR**.

---

## About the Project

This project provides an end-to-end deployment pipeline for a **Flask REST API** connected to **MongoDB**, running on an **Amazon EKS Cluster**.

It demonstrates:
- Infrastructure provisioning via **Terraform**
- Application deployment using **Helm**
- Persistent storage configuration with **EBS CSI Driver**
- Container image management via **ECR**

---


## Tech Stack

- **AWS Services**: EKS, ECR, IAM, S3, DynamoDB
- **IaC**: Terraform
- **Kubernetes**: Helm, kubectl
- **Application**: Flask (Python)
- **Database**: MongoDB (Bitnami Helm Chart)
- **Storage**: AWS EBS CSI Driver

---

## Folder Structure

```bash
assessment
├── codebase
│   ├── app.py
│   ├── Dockerfile
│   ├── requirements.txt
│   └── validate
│       └── validate_script.sh
├── deploy
│   ├── charts
│   │   ├── demo-app
│   │   │   ├── Chart.yaml
│   │   │   ├── templates
│   │   │   │   ├── _helpers.tpl
│   │   │   │   ├── configmap.yaml
│   │   │   │   ├── deployment.yaml
│   │   │   │   ├── hpa.yaml
│   │   │   │   ├── secret.yaml
│   │   │   │   └── service.yaml
│   │   │   └── values.yaml
│   │   └── mongoDB
│   │       ├── help.txt
│   │       └── values.dev.yml
│   └── infra
│       ├── scripts
│       │   ├── ebs-policy.json
│       │   ├── remote_backend.sh
│       │   └── setup_ebs_csi.sh
│       └── terraform
│           ├── backend.tf
│           ├── eks.tf
│           ├── k8s.tf
│           ├── main.tf
│           ├── outputs.tf
│           ├── variables.tf
│           └── vpc.tf
└── README.md
```

---

## Getting Started

Follow the steps below to deploy the **demo-app** on an **EKS (Elastic Kubernetes Service)** cluster.

---

## 1. Setup Infrastructure

### Steps

a. Navigate to the `deploy/infra/scripts` folder and run the following script to configure the remote backend on your AWS account:

```
cd deploy/infra/scripts
sh remote_backend.sh
```

b. Move to the Terraform directory and apply the backend infrastructure setup:

```
cd ../terraform
terraform plan
terraform apply -auto-approve
```

c. Add the newly created Kubernetes cluster to your kubeconfig:

```
aws eks update-kubeconfig --region <region> --name <cluster-name>
```

d. *(Only if required)* Install and authorize the **EBS CSI controller** and **EBS CSI driver**:

```
cd ../scripts
sh setup_ebs_csi.sh
```

---

## 2. 🍃 Deploy MongoDB via Bitnami Helm Chart

a. The `demo` namespace and MongoDB secret were already created via Terraform code.

b. Check if a storage class already exists and verify its type:

```
kubectl get storageclass
```

c. Install MongoDB using the Bitnami Helm chart:

```
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update
helm install mongo -f values.dev.yml bitnami/mongodb -n demo
```

d. *(Optional)* Follow `deploy/charts/mongoDB/help.txt` to check mongodb status & connection.

e. Create a Kubernetes secret for **MONGO_URI** (refer `help.txt` for example).

---

## 3. 🚀 Deploy Sample Application

### a. Build & Push App Image to AWS ECR

Authenticate with ECR, build, tag, and push the Docker image:

```bash
$ aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <account-ID>.dkr.ecr.us-east-1.amazonaws.com

$ docker build -t demo-app:latest ./

$ docker tag demo-app:latest <account-ID>.dkr.ecr.us-east-1.amazonaws.com/demo-app-ecr:latest

$ docker push <account-ID>.dkr.ecr.us-east-1.amazonaws.com/demo-app-ecr:latest
```

### b. Deploy app to k8s via helm

```
$ helm upgrade --install demo-app charts/demo-app -n demo
```

### c. Run Validation script to test application.

```
sh codebase/validate/validate_script.sh
```