# Archivos para mover a grafana-demo

Este documento lista los archivos y configuraciones que deben moverse del repositorio `k6-demo` al repositorio `grafana-demo`.

## 📦 Archivos a mover

### 1. Configuración de Docker Compose

**Servicios de InfluxDB y Grafana** del archivo `docker-compose.yml`:

```yaml
services:
  influxdb:
    image: influxdb:2.7-alpine
    container_name: k6-influxdb
    ports:
      - "8086:8086"
    environment:
      - DOCKER_INFLUXDB_INIT_MODE=setup
      - DOCKER_INFLUXDB_INIT_USERNAME=admin
      - DOCKER_INFLUXDB_INIT_PASSWORD=admin123456
      - DOCKER_INFLUXDB_INIT_ORG=k6-org
      - DOCKER_INFLUXDB_INIT_BUCKET=k6-metrics
      - DOCKER_INFLUXDB_INIT_ADMIN_TOKEN=k6-admin-token-secret
    volumes:
      - influxdb-data:/var/lib/influxdb2
      - influxdb-config:/etc/influxdb2
    networks:
      - monitoring-network
    healthcheck:
      test: ["CMD", "influx", "ping"]
      interval: 10s
      timeout: 5s
      retries: 5

  grafana:
    image: grafana/grafana:latest
    container_name: k6-grafana
    ports:
      - "3000:3000"
    environment:
      - GF_SECURITY_ADMIN_USER=admin
      - GF_SECURITY_ADMIN_PASSWORD=admin
      - GF_AUTH_ANONYMOUS_ENABLED=true
      - GF_AUTH_ANONYMOUS_ORG_ROLE=Admin
    volumes:
      - grafana-data:/var/lib/grafana
      - ./grafana/provisioning:/etc/grafana/provisioning
      - ./grafana/dashboards:/var/lib/grafana/dashboards
    networks:
      - monitoring-network
    depends_on:
      influxdb:
        condition: service_healthy

volumes:
  influxdb-data:
  influxdb-config:
  grafana-data:

networks:
  monitoring-network:
    driver: bridge
```

### 2. Directorio completo de Grafana

Mover el directorio completo `grafana/` con todo su contenido:

```
grafana/
├── dashboards/
│   └── k6-dashboard.json
└── provisioning/
    ├── dashboards/
    │   └── dashboard.yml
    └── datasources/
        └── influxdb.yml
```

### 3. Variables de entorno

Extraer del archivo `.env.example` las variables relacionadas con InfluxDB y Grafana:

```bash
# InfluxDB Configuration
INFLUXDB_USERNAME=admin
INFLUXDB_PASSWORD=admin123456
INFLUXDB_ORG=k6-org
INFLUXDB_BUCKET=k6-metrics
INFLUXDB_TOKEN=k6-admin-token-secret

# Grafana Configuration
GRAFANA_ADMIN_USER=admin
GRAFANA_ADMIN_PASSWORD=admin
```

### 4. Scripts de gestión (OPCIONAL)

Si se desea, se pueden crear scripts similares en grafana-demo:

- `start-monitoring.sh` → Script para iniciar InfluxDB + Grafana
- `stop-monitoring.sh` → Script para detener los servicios

## 🗑️ Archivos eliminados de k6-demo

Los siguientes archivos ya han sido eliminados o modificados en `k6-demo`:

- ✅ `start-monitoring.sh` - Eliminado
- ✅ `stop-monitoring.sh` - Eliminado
- ✅ `docker-compose.yml` - Modificado (solo queda servicio k6)
- ✅ `.env.example` - Modificado (solo variables de k6)
- ✅ README.md - Actualizado con nueva arquitectura

## 📋 Checklist de migración

Para el repositorio **grafana-demo**:

- [ ] Crear `docker-compose.yml` con servicios de InfluxDB y Grafana
- [ ] Mover directorio `grafana/` completo
- [ ] Crear archivo `.env.example` con variables de InfluxDB/Grafana
- [ ] Crear script `start-monitoring.sh`
- [ ] Crear script `stop-monitoring.sh`
- [ ] Actualizar README.md con instrucciones de uso
- [ ] Documentar cómo conectar k6-demo con grafana-demo

Para el repositorio **k6-demo**:

- [x] Actualizar `docker-compose.yml` (solo k6)
- [x] Actualizar `.env.example` (solo variables de k6)
- [x] Actualizar scripts de ejecución
- [x] Eliminar `start-monitoring.sh` y `stop-monitoring.sh`
- [x] Actualizar README.md
- [x] Crear este documento de migración
- [ ] Eliminar directorio `grafana/` una vez movido

## 🔗 Configuración de integración

Una vez completada la migración, la configuración debe ser:

### En grafana-demo:
```bash
# Iniciar stack de monitoreo
cd grafana-demo
./start-monitoring.sh
```

### En k6-demo:
```bash
# Configurar conexión
cp .env.example .env
# Editar .env con las credenciales correctas

# Ejecutar tests
./run-smoke-test.sh
```

## ⚠️ Importante

Asegúrate de que las siguientes configuraciones coincidan entre ambos repositorios:

- `INFLUXDB_ORG` (debe ser el mismo en ambos)
- `INFLUXDB_BUCKET` (debe ser el mismo en ambos)
- `INFLUXDB_TOKEN` (debe ser el mismo en ambos)
- Puerto de InfluxDB (por defecto 8086)
- Puerto de Grafana (por defecto 3000)
