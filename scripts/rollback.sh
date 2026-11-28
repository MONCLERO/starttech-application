
#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="starttech"
DEPLOYMENT="backend-api"

echo "Rolling back backend deployment..."

kubectl rollout undo deployment/"$DEPLOYMENT" \
  -n "$NAMESPACE"

echo "Waiting for rollback to complete..."

kubectl rollout status deployment/"$DEPLOYMENT" \
  -n "$NAMESPACE" \
  --timeout=300s

echo "Checking backend Pods after rollback..."

kubectl get pods \
  -n "$NAMESPACE" \
  -l app=backend-api \
  -o wide

echo "Rollback completed successfully."
