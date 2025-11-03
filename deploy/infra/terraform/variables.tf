#############################################
# Global Vars
#############################################

variable "project_name" {
  description = "Project or environment name (used as prefix for resources)"
  type        = string
  default     = "demo-app"
}

variable "aws_region" {
  description = "AWS region to deploy infrastructure"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Deployment environment (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "tags" {
  description = "A map of tags to apply to resources"
  type        = map(string)
  default = {
    Project     = "demo-app"
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}

#############################################
# Network Vars
#############################################

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnets" {
  description = "List of public subnet CIDR blocks"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

variable "private_subnets" {
  description = "List of private subnet CIDR blocks"
  type        = list(string)
  default     = ["10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24"]
}

variable "availability_zones" {
  description = "List of AWS availability zones to use"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

#############################################
# EKS Cluster Vars
#############################################

variable "eks_cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
  default     = "demo-eks"
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version"
  type        = string
  default     = "1.33"
}

variable "desired_capacity" {
  description = "Desired number of worker nodes"
  type        = number
  default     = 2
}

variable "min_size" {
  description = "Minimum number of nodes in the node group"
  type        = number
  default     = 1
}

variable "max_size" {
  description = "Maximum number of nodes in the node group"
  type        = number
  default     = 4
}

variable "instance_type" {
  description = "EC2 instance type for worker nodes"
  type        = string
  default     = "t4g.medium"
}

#############################################
# K8s Secret Vars
#############################################

variable "mongo_root_password" {
  description = "Root password for MongoDB"
  type        = string
}

variable "mongo_user_password" {
  description = "User password for MongoDB"
  type        = string
}
