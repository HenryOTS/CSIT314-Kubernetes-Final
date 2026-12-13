#!/bin/bash

set -e

cd "$(dirname "$0")"

echo "Starting Minikube..."
minikube start -p final-project --driver=docker --cpus=4 --memory=12288

kubectl config use-context final-project

echo "Preparing Nexus storage..."
minikube -p final-project ssh "sudo mkdir -p /mnt/nexus-data && sudo chown -R 200:200 /mnt/nexus-data"

echo "Building webapp image..."
docker build -t final-webapp:1.0 -f ../Dockerfile ..
minikube -p final-project image load final-webapp:1.0

echo "Creating persistent storage..."
kubectl apply -f pv.yaml
kubectl apply -f pvc.yaml

echo "Deploying MySQL..."
kubectl apply -f mysql-configmap.yaml
kubectl apply -f mysql-deployment.yaml
kubectl apply -f mysql-service.yaml

echo "Deploying Jenkins..."
kubectl apply -f jenkins-deployment.yaml
kubectl apply -f jenkins-service.yaml

echo "Deploying Nexus..."
kubectl apply -f nexus-deployment.yaml
kubectl apply -f nexus-service.yaml

echo "Deploying Spring Boot webapp..."
kubectl apply -f webapp-deployment.yaml
kubectl apply -f service.yaml

echo "Verifying deployments..."
kubectl rollout status deployment/mysql --timeout=300s
kubectl rollout status deployment/jenkins --timeout=300s
kubectl rollout status deployment/nexus --timeout=300s
kubectl rollout status deployment/webapp --timeout=300s

echo "Checking ConfigMaps..."
kubectl get configmaps

echo "Checking deployments and pods..."
kubectl get deployments
kubectl get pods

echo "Checking services..."
kubectl get services

echo "Checking persistent storage..."
kubectl get pv
kubectl get pvc

echo "All deployments completed successfully!"