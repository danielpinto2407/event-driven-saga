# 🚀 Guía de Configuración e Inicio Rápido

Esta guía te ayudará a levantar el proyecto completo en tu máquina local.

## 📋 Prerequisitos

Asegúrate de tener instalado:

- ✅ **Java 17+** ([Descargar](https://adoptium.net/))
- ✅ **Maven 3.8+** ([Descargar](https://maven.apache.org/download.cgi))
- ✅ **Docker** y **Docker Compose** ([Descargar](https://www.docker.com/products/docker-desktop))
- ✅ **Git** ([Descargar](https://git-scm.com/downloads))

Verifica las versiones:
```bash
java -version    # Debe mostrar Java 17 o superior
mvn -version     # Debe mostrar Maven 3.8 o superior
docker --version # Debe mostrar Docker instalado
docker-compose --version
```

## 📁 Estructura de Archivos de Configuración

```
microservices-event-driven-saga/
├── order-service/src/main/resources/
│   ├── application.yml              # Configuración para desarrollo local
│   ├── application-docker.yml       # Configuración para Docker
│   └── db/migration/
│       ├── V1__create_orders_table.sql
│       └── V2__create_saga_state_table.sql
│
├── payment-service/src/main/resources/
│   ├── application.yml
│   ├── application-docker.yml
│   └── db/migration/
│       └── V1__create_payments_table.sql
│
├── inventory-service/src/main/resources/
│   ├── application.yml
│   ├── application-docker.yml
│   └── db/migration/
│       ├── V1__create_inventory_tables.sql
│       └── V2__insert_sample_products.sql
│
├── notification-service/src/main/resources/
│   ├── application.yml
│   ├── application-docker.yml
│   └── db/migration/
│       └── V1__create_notifications_table.sql
│
└── api-gateway/src/main/resources/
    ├── application.yml
    └── application-docker.yml
```

## 🎯 Opción 1: Inicio Rápido con Docker Compose (Recomendado)

### Paso 1: Clonar el repositorio

```bash
git clone https://github.com/tu-usuario/microservices-event-driven-saga.git
cd microservices-event-driven-saga
```

### Paso 2: Compilar todos los servicios

```bash
mvn clean install -DskipTests
```

Este comando:
- Compila el `shared-kernel`
- Compila todos los microservicios
- Crea los archivos JAR necesarios

### Paso 3: Construir las imágenes Docker

```bash
docker-compose build
```

### Paso 4: Levantar toda la infraestructura

```bash
docker-compose up -d
```

Este comando levanta:
- ✅ Zookeeper
- ✅ Kafka + Kafka UI
- ✅ 4 bases de datos PostgreSQL
- ✅ API Gateway
- ✅ Order Service
- ✅ Payment Service
- ✅ Inventory Service
- ✅ Notification Service

### Paso 5: Verificar que todo esté corriendo

```bash
docker-compose ps
```

Deberías ver todos los contenedores con estado `Up`.

### Paso 6: Verificar health de los servicios

```bash
# API Gateway
curl http://localhost:8080/actuator/health

# Order Service
curl http://localhost:8081/actuator/health

# Payment Service
curl http://localhost:8082/actuator/health

# Inventory Service
curl http://localhost:8083/actuator/health

# Notification Service
curl http://localhost:8084/actuator/health
```

### Paso 7: Acceder a las interfaces web

- **Kafka UI**: http://localhost:8090
- **API Gateway Health**: http://localhost:8080/actuator/health
- **API Gateway Routes**: http://localhost:8080/actuator/gateway/routes

### Paso 8: Ver logs en tiempo real

```bash
# Ver logs de todos los servicios
docker-compose logs -f

# Ver logs de un servicio específico
docker-compose logs -f order-service
docker-compose logs -f kafka
```

### Para detener todo

```bash
docker-compose down

# Para eliminar también los volúmenes (datos de DB)
docker-compose down -v
```

## 🔧 Opción 2: Desarrollo Local (Sin Docker para servicios)

Esta opción es útil para desarrollo activo donde quieres hacer cambios y reiniciar rápidamente.

### Paso 1: Levantar solo la infraestructura

```bash
docker-compose up -d zookeeper kafka postgres-order postgres-payment postgres-inventory postgres-notification kafka-ui
```

### Paso 2: Compilar shared-kernel

```bash
cd shared-kernel
mvn clean install
cd ..
```

### Paso 3: Ejecutar servicios individualmente

Abre **5 terminales diferentes**:

**Terminal 1 - API Gateway:**
```bash
cd api-gateway
mvn spring-boot:run
```

**Terminal 2 - Order Service:**
```bash
cd order-service
mvn spring-boot:run
```

**Terminal 3 - Payment Service:**
```bash
cd payment-service
mvn spring-boot:run
```

**Terminal 4 - Inventory Service:**
```bash
cd inventory-service
mvn spring-boot:run
```

**Terminal 5 - Notification Service:**
```bash
cd notification-service
mvn spring-boot:run
```

### Ventajas de este enfoque:
- ✅ Cambios instantáneos con Spring DevTools
- ✅ Debugging fácil desde tu IDE
- ✅ No necesitas reconstruir imágenes Docker

## 📊 Puertos Utilizados

| Servicio | Puerto | Descripción |
|----------|--------|-------------|
| API Gateway | 8080 | Punto de entrada único |
| Order Service | 8081 | Gestión de pedidos |
| Payment Service | 8082 | Procesamiento de pagos |
| Inventory Service | 8083 | Gestión de inventario |
| Notification Service | 8084 | Envío de notificaciones |
| Kafka UI | 8090 | Interfaz web para Kafka |
| Kafka | 9092 | Broker de mensajería |
| Zookeeper | 2181 | Coordinación de Kafka |
| PostgreSQL Order | 5432 | Base de datos órdenes |
| PostgreSQL Payment | 5433 | Base de datos pagos |
| PostgreSQL Inventory | 5434 | Base de datos inventario |
| PostgreSQL Notification | 5435 | Base de datos notificaciones |

## 🧪 Probar el Sistema

### 1. Crear una orden (Happy Path)

```bash
curl -X POST http://localhost:8080/api/orders \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -d '{
    "customerId": "customer-123",
    "items": [
      {
        "productId": "product-1",
        "quantity": 2,
        "price": 1299.99
      }
    ]
  }'
```

### 2. Monitorear eventos en Kafka UI

1. Abre http://localhost:8090
2. Navega a **Topics**
3. Observa los eventos en:
   - `order.created`
   - `inventory.reserved`
   - `payment.processed`
   - `order.confirmed`

### 3. Consultar el estado de la orden

```bash
curl http://localhost:8080/api/orders/{orderId} \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### 4. Verificar el inventario

```bash
curl http://localhost:8080/api/inventory/products/product-1 \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

## 🐛 Troubleshooting

### Problema: Contenedor no inicia

```bash
# Ver logs del contenedor problemático
docker-compose logs nombre-servicio

# Reiniciar un servicio específico
docker-compose restart nombre-servicio
```

### Problema: Puerto ya en uso

```bash
# En Linux/Mac - Ver qué está usando el puerto
lsof -i :8080

# En Windows
netstat -ano | findstr :8080

# Matar el proceso o cambiar el puerto en application.yml
```

### Problema: Base de datos no se conecta

```bash
# Verificar que PostgreSQL esté corriendo
docker-compose ps | grep postgres

# Conectarse manualmente para verificar
docker exec -it postgres-order psql -U orderuser -d orderdb
```

### Problema: Kafka no se conecta

```bash
# Verificar Kafka y Zookeeper
docker-compose logs kafka
docker-compose logs zookeeper

# Reiniciar Kafka
docker-compose restart kafka
```

### Problema: Servicios no se ven entre sí en Docker

```bash
# Verificar la red Docker
docker network ls
docker network inspect microservices-event-driven-saga_ecommerce-network
```

## 🔄 Comandos Útiles

```bash
# Recompilar un servicio específico
cd order-service && mvn clean install -DskipTests

# Reconstruir imagen Docker de un servicio
docker-compose build order-service

# Reiniciar un servicio
docker-compose restart order-service

# Ver uso de recursos
docker stats

# Limpiar todo (cuidado: elimina volúmenes)
docker-compose down -v
docker system prune -a

# Ejecutar tests
mvn test

# Ejecutar tests de integración
mvn verify

# Ver cobertura de código
mvn jacoco:report
# El reporte estará en target/site/jacoco/index.html
```

## 📝 Siguiente Paso

Una vez que todo esté corriendo, revisa:

1. [Documentación de API](docs/api-documentation.md)
2. [Arquitectura del Sistema](docs/architecture-diagram.md)
3. [Patrón Saga](docs/saga-pattern.md)
4. [Arquitectura Hexagonal](docs/hexagonal-architecture.md)

## 💡 Tips para Desarrollo

1. **Hot Reload**: Usa Spring DevTools en tu IDE
2. **Debugging**: Configura remote debugging en puerto 5005
3. **Database**: Usa DBeaver o pgAdmin para explorar las bases de datos
4. **Kafka**: Usa Kafka UI (http://localhost:8090) para monitorear eventos
5. **Logs**: Configura niveles de log en `application.yml` según necesites

## 🆘 ¿Necesitas Ayuda?

Si encuentras problemas:
1. Revisa los logs: `docker-compose logs -f`
2. Verifica la documentación en `/docs`
3. Abre un issue en GitHub
4. Revisa las configuraciones en `application.yml`

---

**¡Listo! 🎉** El sistema debería estar corriendo. Ahora puedes empezar a desarrollar o probar el flujo completo del Saga Pattern.