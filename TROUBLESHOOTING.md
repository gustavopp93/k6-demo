# Troubleshooting - k6 Dashboard No Muestra Datos

## 🔍 Diagnóstico Rápido

### 1. Verifica que hayas ejecutado un test primero

**El dashboard NO mostrará datos si no has ejecutado ningún test de k6.**

```bash
# Ejecuta el test más simple primero
./run-smoke-test.sh
```

Después de que termine el test, refresca Grafana.

### 2. Verifica el nombre correcto del dashboard

El dashboard que creamos se llama:
- ✅ **"k6 Load Testing Dashboard"**
- ❌ NO "Web Analytics Dashboard"

### 3. Ejecuta el script de diagnóstico

```bash
./troubleshoot.sh
```

## 🛠️ Soluciones Comunes

### Problema: "Web Analytics Dashboard" no muestra datos

**Causa**: Estás viendo un dashboard diferente al que creamos.

**Solución**: Busca el dashboard correcto:
1. Ve a Grafana: http://localhost:3000
2. Click en el menú de Dashboards (icono de 4 cuadrados)
3. Busca "k6 Load Testing Dashboard"

### Problema: Dashboard existe pero sin datos

**Causa**: No has ejecutado ningún test todavía.

**Solución**:
```bash
# 1. Asegúrate que tu Django app corre en localhost:8080
# 2. Ejecuta un test
./run-smoke-test.sh

# 3. Espera a que termine (30 segundos)
# 4. Refresca Grafana
```

### Problema: "InfluxDB_k6" datasource no encontrado

**Causa**: El datasource no se provisionó correctamente.

**Solución 1 - Reinicia los servicios**:
```bash
./stop-monitoring.sh
./start-monitoring.sh
```

**Solución 2 - Verifica manualmente**:
1. Ve a Grafana > Connections > Data sources
2. Busca "InfluxDB_k6"
3. Si no existe, créalo manualmente:
   - Type: InfluxDB
   - Name: InfluxDB_k6
   - URL: http://influxdb:8086
   - Query Language: Flux
   - Organization: k6-org
   - Token: k6-admin-token-secret
   - Default Bucket: k6-metrics

### Problema: Dashboard no se importó automáticamente

**Causa**: La provisión automática puede fallar a veces.

**Solución - Importa manualmente**:
1. Ve a Grafana > Dashboards > New > Import
2. Click en "Upload JSON file"
3. Selecciona: `grafana/dashboards/k6-dashboard.json`
4. Selecciona el datasource: "InfluxDB_k6"
5. Click "Import"

### Problema: Queries en el dashboard fallan

**Causa**: El bucket de InfluxDB puede no estar creado.

**Solución - Verifica InfluxDB**:
```bash
# Accede a InfluxDB UI
open http://localhost:8086

# Login:
# Username: admin
# Password: admin123456

# Verifica que existe:
# - Organization: k6-org
# - Bucket: k6-metrics
```

### Problema: "No data" después de ejecutar tests

**Causa**: k6 puede no estar enviando datos a InfluxDB.

**Solución - Verifica la salida del test**:
Cuando ejecutas un test, deberías ver al final:
```
✓ status is 200
✓ response time < 500ms
...
```

Si ves errores de conexión a InfluxDB, verifica:
```bash
# Verifica que InfluxDB esté corriendo
docker compose ps influxdb

# Debe mostrar "healthy"
```

## 📋 Checklist Completo

Sigue estos pasos en orden:

- [ ] InfluxDB está corriendo: `docker compose ps`
- [ ] Grafana está corriendo: `docker compose ps`
- [ ] Puedes acceder a Grafana: http://localhost:3000
- [ ] El datasource "InfluxDB_k6" existe en Grafana
- [ ] Tu Django app está corriendo en localhost:8080
- [ ] Has ejecutado al menos un test: `./run-smoke-test.sh`
- [ ] El test completó sin errores
- [ ] Estás viendo el dashboard correcto: "k6 Load Testing Dashboard"
- [ ] El rango de tiempo en Grafana incluye cuando corriste el test (ej: "Last 15 minutes")

## 🔄 Reset Completo (Último Recurso)

Si nada funciona, haz un reset completo:

```bash
# 1. Para y elimina todo
docker compose down -v

# 2. Reinicia
./start-monitoring.sh

# 3. Espera 20 segundos para que todo inicie

# 4. Verifica servicios
docker compose ps

# 5. Ejecuta un test
./run-smoke-test.sh

# 6. Ve a Grafana y busca "k6 Load Testing Dashboard"
```

## 📊 Cómo se ve cuando funciona

Cuando todo está bien, deberías ver:

1. **Panel "Virtual Users"**: Muestra 1-5 usuarios subiendo y bajando
2. **Panel "HTTP Request Duration"**: Muestra tiempos de respuesta en milisegundos
3. **Panel "Avg Response Time"**: Un gauge con el promedio
4. **Panel "Failed Requests"**: Ojalá 0
5. **Panel "Requests/sec"**: Throughput del test
6. **Panel "Total Requests"**: Número total de requests hechos

## 🆘 Si Aún No Funciona

Ejecuta y comparte la salida de:
```bash
./troubleshoot.sh > debug-output.txt
```

Y también:
```bash
docker compose logs influxdb > influxdb-logs.txt
docker compose logs grafana > grafana-logs.txt
```

Esto ayudará a identificar el problema exacto.
