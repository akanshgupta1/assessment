#!/bin/bash
# Script to create S3 bucket and DynamoDB table for Terraform remote backend

aws s3api create-bucket --bucket bureau-terraform-state-bucket --region us-east-1 --profile akansh070
aws dynamodb create-table --profile akansh070 \
  --table-name terraform-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --provisioned-throughput ReadCapacityUnits=1,WriteCapacityUnits=1 \
  --region us-east-1
