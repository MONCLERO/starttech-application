
#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="starttech"

echo "Deploying backend application..."

# Validate required environment variables
: "${BACKEND_IMAGE:?BACKEND_IMAGE is required}"
: "${REDIS_ADDR:?REDIS_ADDR is required}"
: "${ALLOWED_ORIGINS:?ALLOWED_ORIGINS is required}"
: "${MONGO_URI:?MONGO_URI is required}"
: "${DB_NAME:?DB_NAME is required}"
: "${COOKIE_DOMAINS:?COOKIE_DOMAINS is required}"
: "${JWT_SECRET_KEY:?JWT_SECRET_KEY is required}"

# Ensure required tools are available
command -v kubectl >/dev/null 2>&1 || {
  echo "Error: kubectl is not installed"
  exit 1
}

command -v envsubst >/dev/null 2>&1 || {
  echo "Error: envsubst is not installed"
  exit 1
}

# Create namespace
kubectl apply -f k8s/namespace.yaml

# Create/update Kubernetes Secret from GitHub Actions environment
SECRET_ARGS=(
  --from-literal=MONGO_URI="$MONGO_URI"
  --from-literal=DB_NAME="$DB_NAME"
  --from-literal=JWT_SECRET_KEY="$JWT_SECRET_KEY"
)

# Redis password is optional
if [[ -n "${REDIS_PASSWORD:-}" ]]; then
  SECRET_ARGS+=(--from-literal=REDIS_PASSWORD="$REDIS_PASSWORD")
fi

kubectl create secret generic backend-secrets \
  --namespace "$NAMESPACE" \
  "${SECRET_ARGS[@]}" \
  --dry-run=client -o yaml | kubectl apply -f -

# Substitute ConfigMap variables and apply
envsubst '${REDIS_ADDR} ${COOKIE_DOMAINS} ${ALLOWED_ORIGINS}' \
  < k8s/configmap.yaml | kubectl apply -f -

# Substitute backend image and apply Deployment
envsubst '${BACKEND_IMAGE}' \
  < k8s/deployment.yaml | kubectl apply -f -

# Apply Service and Ingress
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/ingress.yaml

# Wait for rollout
kubectl rollout status deployment/backend-api \
  -n "$NAMESPACE" \
  --timeout=300s

echo "Backend deployment completed."
