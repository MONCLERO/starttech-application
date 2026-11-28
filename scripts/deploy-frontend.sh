
#!/usr/bin/env bash
set -euo pipefail

# AWS configuration
AWS_REGION="${AWS_REGION:-us-east-1}"

# Validate required deployment variables
: "${FRONTEND_BUCKET:?FRONTEND_BUCKET is required}"
: "${CLOUDFRONT_DISTRIBUTION_ID:?CLOUDFRONT_DISTRIBUTION_ID is required}"

# Resolve project directories
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
FRONTEND_DIR="$PROJECT_ROOT/frontend"

# Verify that the frontend build exists
if [[ ! -f "$FRONTEND_DIR/dist/index.html" ]]; then
  echo "Error: frontend build not found."
  echo "Run npm run build before deploying."
  exit 1
fi

echo "Deploying frontend application..."

cd "$FRONTEND_DIR"

# Upload static assets with long-lived caching
echo "Uploading frontend assets to S3..."

aws s3 sync dist/ "s3://${FRONTEND_BUCKET}" \
  --delete \
  --exclude "index.html" \
  --cache-control "public,max-age=31536000,immutable" \
  --region "$AWS_REGION"

# Upload index.html without caching
echo "Uploading index.html..."

aws s3 cp dist/index.html "s3://${FRONTEND_BUCKET}/index.html" \
  --cache-control "no-cache,no-store,must-revalidate" \
  --content-type "text/html" \
  --region "$AWS_REGION"

# Invalidate CloudFront cache
echo "Invalidating CloudFront cache..."

aws cloudfront create-invalidation \
  --distribution-id "$CLOUDFRONT_DISTRIBUTION_ID" \
  --paths "/*"

echo "Frontend deployment completed!"
