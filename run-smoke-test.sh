#!/bin/bash

# k6 Smoke Test Runner - SAFE (1 user only)
# This is the safest test to run

set -e

# Load environment variables
if [ -f .env ]; then
  export $(cat .env | grep -v '^#' | xargs)
fi

echo "🧪 Running k6 Smoke Test (1 user, 30s)"
echo "Target: ${DJANGO_URL:-http://localhost:8080}"
echo ""
echo "⚠️  Prerequisites:"
echo "  - Django app running on ${DJANGO_URL:-http://localhost:8080}"
echo "  - InfluxDB running on ${INFLUXDB_URL:-http://localhost:8086}"
echo "  - Grafana running on http://localhost:3000"
echo ""

docker run --rm k6 run /tests/django-smoke-test.js

echo ""
echo "✅ Smoke test completed!"
echo "📊 View results in Grafana: http://localhost:3000"
