#!/bin/bash

curl -o ebs-policy.json https://raw.githubusercontent.com/kubernetes-sigs/aws-ebs-csi-driver/master/docs/example-iam-policy.json
aws iam create-policy \
  --policy-name AmazonEKS_EBS_CSI_Driver_Policy \
  --policy-document file://ebs-policy.json

eksctl create iamserviceaccount \
  --name ebs-csi-controller-sa \
  --namespace kube-system \
  --cluster demo-eks \
  --attach-policy-arn arn:aws:iam::356638456655:policy/AmazonEKS_EBS_CSI_Driver_Policy \
  --approve \
  --override-existing-serviceaccounts

aws eks create-addon \
  --cluster-name demo-eks \
  --addon-name aws-ebs-csi-driver \
  --resolve-conflicts OVERWRITE
