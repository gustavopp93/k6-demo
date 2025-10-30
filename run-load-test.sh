#!/bin/bash

# k6 Load Test Runner - MODERATE (max 5 users)
# Safe for local development testing

set -e

# Load environment variables
if [ -f .env ]; then
  export $(cat .env | grep -v '^#' | xargs)
fi

echo "🧪 Running k6 Load Test"
echo "Target: ${DJANGO_URL:-http://localhost:8080}"
echo "Load: 2-5 virtual users over 40 seconds"
echo ""
echo "⚠️  Prerequisites:"
echo "  - Django app running on ${DJANGO_URL:-http://localhost:8080}"
echo "  - InfluxDB running on ${INFLUXDB_URL:-http://localhost:8086}"
echo "  - Grafana running on http://localhost:3000"
echo ""

docker run --rm k6 run /tests/django-load-test.js

echo ""
echo "✅ Load test completed!"
echo "📊 View results in Grafana: http://localhost:3000"
