#!/bin/bash

# k6 Smoke Test Runner - SAFE (1 user only)
# This is the safest test to run

set -e

# Load environment variables
if [ -f .env ]; then
  export $(cat .env | grep -v '^#' | xargs)
fi

echo "🧪 Running k6 Smoke Test (1 user, 30s)"
echo "Target: ${DJANGO_URL:-http://host.docker.internal:8080}"
echo ""
echo "⚠️  Prerequisites:"
echo "  - Django app running on ${DJANGO_URL:-http://host.docker.internal:8080}"
echo "  - InfluxDB running on ${INFLUXDB_URL:-http://host.docker.internal:8086}"
echo "  - Grafana running on http://localhost:3000"
echo ""

docker run --rm \
  -v "$(pwd)/tests:/tests" \
  -e DJANGO_URL="${DJANGO_URL:-http://host.docker.internal:8080}" \
  -e K6_OUT="influxdb=${INFLUXDB_URL:-http://host.docker.internal:8086}/${INFLUXDB_BUCKET:-k6-metrics}?org=${INFLUXDB_ORG:-k6-org}&token=${INFLUXDB_TOKEN:-k6-admin-token-secret}&insecure=${INFLUXDB_INSECURE:-true}" \
  grafana/k6:latest run /tests/django-smoke-test.js

echo ""
echo "✅ Smoke test completed!"
echo "📊 View results in Grafana: http://localhost:3000"
