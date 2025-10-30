#!/bin/bash

# k6 Stress Test Runner - HIGHER LOAD (max 20 users)
# ⚠️ WARNING: This will put more stress on your system
# Only run this if you're sure your system can handle it

set -e

# Load environment variables
if [ -f .env ]; then
  export $(cat .env | grep -v '^#' | xargs)
fi

echo "⚠️  WARNING: STRESS TEST"
echo "This will gradually increase load up to 20 virtual users"
echo "Target: ${DJANGO_URL:-http://localhost:8080}"
echo ""

read -p "Are you sure you want to continue? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
  echo "Stress test cancelled."
  exit 0
fi

echo ""
echo "🧪 Running k6 Stress Test"
echo "⚠️  Monitor your system resources (CPU, Memory)"
echo ""
echo "Prerequisites:"
echo "  - Django app running on ${DJANGO_URL:-http://localhost:8080}"
echo "  - InfluxDB running on ${INFLUXDB_URL:-http://localhost:8086}"
echo "  - Grafana running on http://localhost:3000"
echo ""

docker run --rm k6 run /tests/django-stress-test.js

echo ""
echo "✅ Stress test completed!"
echo "📊 View results in Grafana: http://localhost:3000"
