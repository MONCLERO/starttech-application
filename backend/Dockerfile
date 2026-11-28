
# ==========================================
# STAGE 1: BUILD
# ==========================================

FROM golang:1.25-alpine AS builder

WORKDIR /app

# Install certificates and Git for dependency downloads
RUN apk add --no-cache git ca-certificates

# Copy dependency definitions first for better build caching
COPY go.mod go.sum ./

# Download Go dependencies
RUN go mod download

# Copy application source code
COPY . .

# Compile Go source into a Linux executable
RUN CGO_ENABLED=0 GOOS=linux go build \
    -trimpath \
    -ldflags="-s -w" \
    -o much-to-do ./cmd/api

# ==========================================
# STAGE 2: PRODUCTION
# ==========================================

FROM alpine:3.22

# Install certificates and create non-root user
RUN apk add --no-cache ca-certificates \
    && adduser -D -u 10001 appuser

WORKDIR /app

# Copy compiled application binary
COPY --from=builder --chown=appuser:appuser /app/much-to-do ./much-to-do

# Include environment example for reference only
COPY --from=builder --chown=appuser:appuser /app/.env.example ./.env.example

# Run as non-root user
USER appuser

# Application port
EXPOSE 8080

# Start application
ENTRYPOINT ["./much-to-do"]
