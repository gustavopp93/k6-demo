#!/bin/bash

# k6 Load Test Runner - MODERATE (max 5 users)
# Safe for local development testing

set -e

# Load environment variables
if [ -f .env ]; then
  export $(cat .env | grep -v '^#' | xargs)
fi

echo "🧪 Running k6 Load Test"
echo "Target: ${DJANGO_URL:-http://host.docker.internal:8080}"
echo "Load: 2-5 virtual users over 40 seconds"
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
  grafana/k6:latest run /tests/django-load-test.js

echo ""
echo "✅ Load test completed!"
echo "📊 View results in Grafana: http://localhost:3000"
