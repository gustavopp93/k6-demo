#!/bin/bash

# Troubleshooting script for k6 monitoring stack

echo "🔍 k6 Monitoring Stack - Troubleshooting"
echo "========================================"
echo ""

echo "1️⃣ Checking Docker services..."
docker compose ps
echo ""

echo "2️⃣ Checking InfluxDB health..."
docker compose exec influxdb influx ping 2>/dev/null
if [ $? -eq 0 ]; then
    echo "✅ InfluxDB is healthy"
else
    echo "❌ InfluxDB is not responding"
fi
echo ""

echo "3️⃣ Checking if k6-metrics bucket exists..."
docker compose exec influxdb influx bucket list --org k6-org --token k6-admin-token-secret 2>/dev/null | grep k6-metrics
if [ $? -eq 0 ]; then
    echo "✅ k6-metrics bucket exists"
else
    echo "❌ k6-metrics bucket not found"
fi
echo ""

echo "4️⃣ Checking for data in InfluxDB..."
echo "Running query to count measurements..."
docker compose exec influxdb influx query 'from(bucket: "k6-metrics") |> range(start: -1h) |> count()' --org k6-org --token k6-admin-token-secret 2>/dev/null
echo ""

echo "5️⃣ Services status:"
echo "   Grafana: http://localhost:3000"
echo "   InfluxDB: http://localhost:8086"
echo ""

echo "6️⃣ Expected dashboard name:"
echo "   'k6 Load Testing Dashboard'"
echo "   (NOT 'Web Analytics Dashboard')"
echo ""

echo "📝 Common issues:"
echo "   - If no data shows: Run a test first (./run-smoke-test.sh)"
echo "   - If dashboard not found: Import from grafana/dashboards/k6-dashboard.json"
echo "   - If datasource error: Check Grafana > Connections > Data sources > InfluxDB_k6"
echo ""
