# k6 Load Testing Demo

Scripts de testing de carga con k6 para probar aplicaciones Django. Los resultados se envían a InfluxDB para visualización en Grafana.

## 🎯 Arquitectura

Este repositorio contiene únicamente los **scripts de k6** para ejecutar pruebas de carga.

- **k6**: Herramienta de load testing (este repo)
- **InfluxDB + Grafana**: Configurados en el repositorio `grafana-demo`
- **Target**: Tu app Django (ejemplo: `localhost:8080`)

### Separación de responsabilidades:
- **k6-demo** (este repo): Scripts de pruebas y ejecución
- **grafana-demo**: Configuración de InfluxDB, Grafana, datasources y dashboards

## 🚀 Inicio Rápido

### Prerequisitos

Antes de ejecutar los tests, asegúrate de tener corriendo:

1. **Tu aplicación Django** (ejemplo: `localhost:8080`)
2. **Stack de monitoreo** (InfluxDB + Grafana) desde el repo `grafana-demo`

### 1. Configura las variables de entorno

```bash
cp .env.example .env
```

Edita `.env` y ajusta las URLs si es necesario:
- `DJANGO_URL`: URL de tu aplicación Django
- `INFLUXDB_URL`: URL de InfluxDB (debe coincidir con grafana-demo)
- `INFLUXDB_TOKEN`: Token de acceso (debe coincidir con grafana-demo)

### 2. Ejecuta tus tests

Empieza con el test más seguro:

```bash
./run-smoke-test.sh
```

### 3. Visualiza los resultados

Abre Grafana en: http://localhost:3000

Los resultados aparecerán automáticamente en el dashboard de k6.

## 📊 Tests Disponibles

### 1. Smoke Test (MÁS SEGURO) ✅
```bash
./run-smoke-test.sh
```
- **Virtual Users**: 1 usuario
- **Duración**: 30 segundos
- **Propósito**: Verificar que todo funciona
- **Impacto**: Mínimo

### 2. Load Test (MODERADO) ⚠️
```bash
./run-load-test.sh
```
- **Virtual Users**: 2-5 usuarios
- **Duración**: 40 segundos
- **Propósito**: Testing normal de carga
- **Impacto**: Bajo a moderado

### 3. Stress Test (CUIDADO) 🔥
```bash
./run-stress-test.sh
```
- **Virtual Users**: Hasta 20 usuarios
- **Duración**: 3.5 minutos
- **Propósito**: Encontrar límites del sistema
- **Impacto**: Alto - Monitorea tu CPU/RAM
- **Confirmación**: Te pedirá confirmación antes de ejecutar

## 🛡️ Precauciones de Seguridad

### ⚠️ IMPORTANTE - No rompas tu computadora

1. **Empieza pequeño**: Siempre ejecuta primero el smoke test
2. **Monitorea recursos**: Abre Activity Monitor/Task Manager mientras corres tests
3. **Load incremental**: No saltes directo al stress test
4. **App en localhost**: Estos tests están configurados para `localhost:8080` solamente
5. **Docker Desktop**: Asegúrate de tener recursos adecuados asignados en Docker Desktop

### 🎚️ Ajustar la carga

Si quieres cambiar la intensidad de los tests, edita los archivos en `tests/`:

```javascript
// Ejemplo: tests/django-load-test.js
export const options = {
  stages: [
    { duration: '10s', target: 2 },   // Ajusta estos valores
    { duration: '20s', target: 5 },   // según tu necesidad
    { duration: '10s', target: 0 },
  ],
};
```

## 📁 Estructura del Proyecto

```
k6-demo/
├── .env.example                # Variables de entorno de ejemplo
├── tests/                      # Scripts de k6
│   ├── django-smoke-test.js   # Test ligero (1 usuario)
│   ├── django-load-test.js    # Test moderado (2-5 usuarios)
│   └── django-stress-test.js  # Test de stress (hasta 20 usuarios)
├── results/                    # Resultados de tests locales
├── run-smoke-test.sh          # Ejecuta smoke test
├── run-load-test.sh           # Ejecuta load test
└── run-stress-test.sh         # Ejecuta stress test
```

**Nota**: Los archivos de configuración de Grafana e InfluxDB se encuentran en el repositorio `grafana-demo`.

## 🔧 Configuración Avanzada

### Cambiar el target URL

Edita el archivo `.env` y modifica la variable `DJANGO_URL`:

```bash
DJANGO_URL=http://host.docker.internal:3000
```

O pásalo directamente al ejecutar:

```bash
docker run --rm \
  -v "$(pwd)/tests:/tests" \
  -e DJANGO_URL=http://host.docker.internal:3000 \
  grafana/k6:latest run /tests/django-load-test.js
```

### Ejecutar tests personalizados

```bash
docker run --rm \
  -v "$(pwd)/tests:/tests" \
  --env-file .env \
  grafana/k6:latest run /tests/tu-test-personalizado.js
```

### Ejecutar tests directamente con docker run

Si prefieres ejecutar los tests directamente sin usar los scripts bash:

```bash
# Load test
docker run --rm \
  --env-file .env \
  -v $(pwd)/tests:/tests \
  grafana/k6 run /tests/django-load-test.js

# Smoke test
docker run --rm \
  --env-file .env \
  -v $(pwd)/tests:/tests \
  grafana/k6 run /tests/django-smoke-test.js

# Stress test
docker run --rm \
  --env-file .env \
  -v $(pwd)/tests:/tests \
  grafana/k6 run /tests/django-stress-test.js
```

Esta opción carga automáticamente todas las variables del archivo `.env` en el contenedor.

### Conectar a InfluxDB remoto

Si InfluxDB está en otro servidor, actualiza en `.env`:

```bash
INFLUXDB_URL=http://tu-servidor:8086
INFLUXDB_TOKEN=tu-token-secret
```

## 📊 Métricas en el Dashboard

El dashboard de Grafana muestra:

- **Virtual Users**: Usuarios activos en tiempo real
- **HTTP Request Duration**: Tiempo de respuesta de requests
- **Avg Response Time**: Promedio de tiempo de respuesta
- **Failed Requests**: Cantidad de requests fallidos
- **Requests/sec**: Throughput del sistema
- **Total Requests**: Total de requests ejecutados

## 🧹 Limpieza

### Limpiar resultados locales
```bash
rm -rf results/*
```

**Nota**: Los tests se ejecutan con `docker run --rm`, por lo que los contenedores se eliminan automáticamente al finalizar. Para detener InfluxDB y Grafana, consulta el repositorio `grafana-demo`.

## 🐛 Troubleshooting

### "Connection refused" al ejecutar tests contra Django
- Verifica que tu Django app esté corriendo
- Verifica la URL en tu archivo `.env` (variable `DJANGO_URL`)
- Verifica que Docker pueda acceder a `host.docker.internal`

### "Connection refused" al enviar métricas a InfluxDB
- Verifica que el stack de `grafana-demo` esté corriendo
- Verifica que `INFLUXDB_URL` y `INFLUXDB_TOKEN` en `.env` coincidan con la configuración en `grafana-demo`
- Prueba acceder a http://localhost:8086 en tu navegador

### Grafana no muestra datos
- Espera unos segundos después de ejecutar el test
- Verifica que el datasource de InfluxDB esté correctamente configurado en Grafana
- Refresca el dashboard en Grafana

### Tests muy lentos o sistema se traba
- Para el test con `Ctrl+C`
- Reduce el número de usuarios virtuales en el script de test
- Verifica recursos disponibles en Docker Desktop

## 🔗 Integración con otros repos

Este proyecto está diseñado para integrarse con:

- **grafana-demo**: Stack de monitoreo (InfluxDB + Grafana + Dashboards)
  - Debe estar corriendo antes de ejecutar los tests
  - Proporciona la infraestructura para almacenar y visualizar métricas

- **Tu aplicación Django**: La aplicación objetivo de las pruebas
  - Debe estar corriendo en el puerto especificado en `DJANGO_URL`
  - Por defecto: `localhost:8080`

### Workflow de integración:

1. Inicia el stack de `grafana-demo` (InfluxDB + Grafana)
2. Inicia tu aplicación Django
3. Ejecuta los tests desde este repo (`k6-demo`)
4. Visualiza los resultados en Grafana

## 📝 Próximos Pasos

1. Personaliza los tests en `tests/` según tus endpoints
2. Ajusta los thresholds según tus requisitos
3. Crea dashboards adicionales en Grafana (en el repo `grafana-demo`)
4. Exporta y versiona tus dashboards personalizados

## 🤝 Contribuir

Siéntete libre de agregar más scripts de test personalizados.

## 📚 Recursos

- [k6 Documentation](https://k6.io/docs/)
- [InfluxDB Documentation](https://docs.influxdata.com/)
- [Grafana Documentation](https://grafana.com/docs/)
