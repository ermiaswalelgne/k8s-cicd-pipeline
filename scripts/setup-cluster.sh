#!/bin/bash
set -euo pipefail

# Quick setup guide for deploying to a Kubernetes cluster
# This script helps you get started - adjust for your cloud provider

echo "=== K8s CI/CD Pipeline - Cluster Setup ==="
echo ""

# Check prerequisites
echo "Checking prerequisites..."
command -v kubectl >/dev/null 2>&1 || { echo "kubectl not found. Install: https://kubernetes.io/docs/tasks/tools/"; exit 1; }
command -v docker >/dev/null 2>&1 || { echo "docker not found. Install: https://docs.docker.com/get-docker/"; exit 1; }

echo "kubectl: $(kubectl version --client --short 2>/dev/null)"
echo "docker: $(docker --version)"
echo ""

# Check cluster connection
echo "Checking cluster connection..."
if kubectl cluster-info >/dev/null 2>&1; then
    echo "Connected to cluster:"
    kubectl cluster-info | head -2
else
    echo "Not connected to a cluster."
    echo ""
    echo "Options:"
    echo "  Local:  minikube start"
    echo "  AWS:    aws eks update-kubeconfig --name <cluster>"
    echo "  Azure:  az aks get-credentials --resource-group <rg> --name <cluster>"
    echo "  GCP:    gcloud container clusters get-credentials <cluster>"
    exit 1
fi

echo ""
echo "=== Deploying ==="

# Create namespace if needed
kubectl create namespace production --dry-run=client -o yaml | kubectl apply -f -

# Apply manifests
kubectl apply -f k8s/base/

echo ""
echo "=== Status ==="
kubectl get all -l app=backend-api

echo ""
echo "Done! Next steps:"
echo "  1. Configure GitHub secrets (see README)"
echo "  2. Push to main to trigger the pipeline"
