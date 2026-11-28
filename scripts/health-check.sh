
#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="starttech"
DEPLOYMENT="backend-api"
SELECTOR="app=backend-api"

echo "Checking backend deployment rollout..."

kubectl rollout status deployment/"$DEPLOYMENT" \
  -n "$NAMESPACE" \
  --timeout=300s

echo "Waiting for backend Pods to become Ready..."

kubectl wait \
  --for=condition=Ready \
  pod \
  -l "$SELECTOR" \
  -n "$NAMESPACE" \
  --timeout=120s

echo "Checking backend Pods..."
kubectl get pods -n "$NAMESPACE" -l "$SELECTOR" -o wide

echo "Checking backend Service..."
kubectl get service backend-service -n "$NAMESPACE"

echo "Checking backend Service endpoints..."
kubectl get endpoints backend-service -n "$NAMESPACE"

echo "Checking backend Ingress..."
kubectl get ingress backend-ingress -n "$NAMESPACE"

echo "Backend Kubernetes health checks completed."
