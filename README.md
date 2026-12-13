# CSIT 314 - Final Kubernetes Deployment

**Student:** Henry Otero

## Project Overview

This project deploys Jenkins, Nexus, MySQL, and a Spring Boot web application inside a Minikube Kubernetes cluster. Jenkins retrieves source code from GitHub, builds and tests the Java application, generates a JAR file, and uploads it to Nexus. The Spring Boot application connects to MySQL to store and retrieve information.

## GitHub Repository

https://github.com/HenryOTS/CSIT314-Kubernetes-Final

## Technologies Used

- Java 17
- Spring Boot
- Maven
- Git and GitHub
- Docker Desktop
- Minikube
- Kubernetes
- Jenkins
- Sonatype Nexus
- MySQL
- Bash

## Prerequisites

Install Docker Desktop, Git, Minikube, and kubectl. Windows users should also use Git Bash to execute the deployment script.

Docker Desktop must be running before starting the project.

## Project Setup

Clone the repository:

```bash
git clone https://github.com/HenryOTS/CSIT314-Kubernetes-Final.git
cd CSIT314-Kubernetes-Final
```

## Automatic Deployment

Navigate to the Kubernetes scripts directory:

```bash
cd k8s_deployment_scripts
chmod +x deploy.sh
```

On Windows using Git Bash:

```bash
sed -i 's/\r$//' deploy.sh
MSYS_NO_PATHCONV=1 ./deploy.sh
```

On macOS or Linux:

```bash
./deploy.sh
```

The script starts Minikube, builds the webapp container image, loads the image into Minikube, applies the Kubernetes manifests, and verifies the deployments, ConfigMaps, services, and persistent storage.

The script is configured to allocate 4 CPU cores and 12 GB of memory. Adjust the memory allocation if using a computer with less available RAM.

## Container Images

| Application | Image |
|---|---|
| Jenkins | jenkins/jenkins:lts-jdk21 |
| Nexus | sonatype/nexus3:latest |
| MySQL | mysql:8.4 |
| Spring Boot | final-webapp:1.0 |

## Manual Deployment Instructions

Run the following commands from the k8s_deployment_scripts directory unless otherwise specified.

Start Minikube:

```bash
minikube start -p final-project --driver=docker --cpus=4 --memory=12288
kubectl config use-context final-project
```

### Task 1 - Jenkins Deployment

```bash
kubectl apply -f jenkins-deployment.yaml
kubectl apply -f jenkins-service.yaml
kubectl rollout status deployment/jenkins
kubectl get pods
kubectl get service jenkins
```

Access Jenkins:

```bash
kubectl port-forward service/jenkins 8083:8080
```

URL: http://localhost:8083

Retrieve the initial administrator password:

```bash
kubectl exec deployment/jenkins -- cat /var/jenkins_home/secrets/initialAdminPassword
```

Install the suggested Jenkins plugins and complete the administrator setup.

### Task 2 - Nexus Deployment

Prepare persistent storage permissions:

```bash
minikube -p final-project ssh "sudo mkdir -p /mnt/nexus-data && sudo chown -R 200:200 /mnt/nexus-data"
```

Deploy Nexus:

```bash
kubectl apply -f nexus-deployment.yaml
kubectl apply -f nexus-service.yaml
kubectl rollout status deployment/nexus
kubectl get pods
kubectl get service nexus
```

Access Nexus:

```bash
kubectl port-forward service/nexus 8081:8081 8082:8082
```

URL: http://localhost:8081

Retrieve the initial administrator password:

```bash
kubectl exec deployment/nexus -- cat /nexus-data/admin.password
```

Sign in as admin, change the initial password, and complete the Nexus setup. The existing maven-snapshots hosted repository is used to store the Spring Boot JAR.

### Task 3 - MySQL Deployment

Apply the PV, PVC, and ConfigMap described in Tasks 7, 8, and 4 before deploying MySQL.

```bash
kubectl apply -f mysql-deployment.yaml
kubectl apply -f mysql-service.yaml
kubectl rollout status deployment/mysql
kubectl get pods
kubectl get service mysql-service
```

The MySQL database stores application data using persistent storage.

### Task 4 - MySQL ConfigMap

```bash
kubectl apply -f mysql-configmap.yaml
kubectl get configmap
```

The ConfigMap provides the database name, username, and demonstration password.

These credentials are intended only for this local classroom project. Production deployments should use Kubernetes Secrets for passwords.

### Task 5 - Jenkins Pipeline

Create a Jenkins credential with the following settings:

- Kind: Username with password
- Username: Nexus administrator username
- Password: Nexus administrator password
- ID: nexus-credentials

Create a Pipeline job named Kubernetes-Final using Pipeline script from SCM.

- SCM: Git
- Repository: https://github.com/HenryOTS/CSIT314-Kubernetes-Final.git
- Branch: */main
- Script Path: Jenkinsfile

The pipeline contains four stages:

1. Checkout
2. Build and Test
3. Archive JAR
4. Upload to Nexus

The generated JAR is uploaded to:

http://nexus:8081/repository/maven-snapshots/

Click Build Now and verify that all four stages complete successfully. The uploaded artifact can be viewed in the Nexus maven-snapshots repository.

### Task 6 - Webapp Deployment

From the project root, build and load the container image:

```bash
docker build -t final-webapp:1.0 -f Dockerfile .
minikube -p final-project image load final-webapp:1.0
minikube -p final-project image ls
```

Return to the Kubernetes scripts directory:

```bash
cd k8s_deployment_scripts
kubectl apply -f webapp-deployment.yaml
kubectl rollout status deployment/webapp
kubectl get pods
```

The webapp connects to MySQL through mysql-service using the Kubernetes Spring Boot profile.

Test the webapp:

```bash
kubectl port-forward deployment/webapp 8080:8080
```

In another terminal:

```bash
curl http://localhost:8080/
curl http://localhost:8080/final
curl http://localhost:8080/actuator/health
```

Windows PowerShell users should use curl.exe instead of curl.

The webapp was built directly from the project source and loaded into Minikube. Jenkins separately publishes the compiled JAR to Nexus.

### Task 7 - Persistent Volume

```bash
kubectl apply -f pv.yaml
kubectl get pv
```

The Persistent Volume provides 5 GiB of local storage for MySQL.

### Task 8 - Persistent Volume Claim

