# 🚀 Microservices Event-Driven Architecture with Saga Pattern

[![Spring Boot](https://img.shields.io/badge/Spring%20Boot-3.2+-green.svg)](https://spring.io/projects/spring-boot)
[![Java](https://img.shields.io/badge/Java-17+-blue.svg)](https://www.oracle.com/java/)
[![Apache Kafka](https://img.shields.io/badge/Apache%20Kafka-3.6+-black.svg)](https://kafka.apache.org/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Sistema de e-commerce distribuido construido con **microservicios**, **arquitectura orientada a eventos**, **patrón Saga** para transacciones distribuidas y **arquitectura hexagonal** para cada servicio.

## 📋 Tabla de Contenidos

- [Características](#-características)
- [Arquitectura](#-arquitectura)
- [Tecnologías](#-tecnologías)
- [Estructura del Proyecto](#-estructura-del-proyecto)
- [Requisitos Previos](#-requisitos-previos)
- [Instalación y Ejecución](#-instalación-y-ejecución)
- [API Endpoints](#-api-endpoints)
- [Flujo del Saga Pattern](#-flujo-del-saga-pattern)
- [Seguridad](#-seguridad)
- [Testing](#-testing)
- [Documentación](#-documentación)

## ✨ Características

### Arquitectura y Patrones
- ✅ **Microservicios** independientes y escalables
- ✅ **Event-Driven Architecture** con Apache Kafka
- ✅ **Saga Pattern** (Orchestration) para transacciones distribuidas
- ✅ **Arquitectura Hexagonal** (Ports & Adapters) en cada servicio
- ✅ **API Gateway** centralizado con Spring Cloud Gateway
- ✅ **Sistema de compensación** automático ante fallos

### Seguridad
- ✅ **OAuth 2.0** / **JWT** para autenticación y autorización
- ✅ Endpoints protegidos con Spring Security
- ✅ Resource Server en cada microservicio

### Observabilidad
- ✅ Logs estructurados
- ✅ Trazabilidad de eventos (Correlation ID)
- ✅ Health checks

### DevOps
- ✅ **Docker** y **Docker Compose** para despliegue local
- ✅ Configuración externalizada
- ✅ Base de datos PostgreSQL por servicio

## 🏗️ Arquitectura

### Diagrama de Componentes

```
                                    ┌─────────────────┐
                                    │   API Gateway   │
                                    │  (OAuth2/JWT)   │
                                    └────────┬────────┘
                                             │
                    ┌────────────────────────┼────────────────────────┐
                    │                        │                        │
            ┌───────▼────────┐      ┌───────▼────────┐      ┌───────▼────────┐
            │ Order Service  │      │Payment Service │      │Inventory Svc   │
            │   (PostgreSQL) │      │   (PostgreSQL) │      │  (PostgreSQL)  │
            └───────┬────────┘      └───────┬────────┘      └───────┬────────┘
                    │                        │                        │
                    └────────────────────────┼────────────────────────┘
                                             │
                                    ┌────────▼────────┐
                                    │  Apache Kafka   │
                                    │   (Event Bus)   │
                                    └────────┬────────┘
                                             │
                                    ┌────────▼────────┐
                                    │ Notification    │
                                    │    Service      │
                                    └─────────────────┘
```

### Arquitectura Hexagonal (Por Servicio)

```
                    ┌─────────────────────────────────┐
                    │      Infrastructure Layer       │
                    │  ┌───────────────────────────┐  │
                    │  │  REST API (Controllers)   │  │ ◄─── Adaptadores de Entrada
                    │  │  Kafka Consumers          │  │
                    │  └───────────┬───────────────┘  │
                    └──────────────┼──────────────────┘
                                   │
                    ┌──────────────▼──────────────┐
                    │     Application Layer       │
                    │  ┌───────────────────────┐  │
                    │  │  Event Handlers       │  │
                    │  │  Saga Orchestrator    │  │
                    │  └───────────┬───────────┘  │
                    └──────────────┼──────────────┘
                                   │
                    ┌──────────────▼──────────────┐
                    │       Domain Layer          │
                    │  ┌───────────────────────┐  │
                    │  │  Business Logic       │  │ ◄─── Núcleo (Sin dependencias)
                    │  │  Domain Models        │  │
                    │  │  Ports (Interfaces)   │  │
                    │  └───────────┬───────────┘  │
                    └──────────────┼──────────────┘
                                   │
                    ┌──────────────▼──────────────┐
                    │     Infrastructure Layer     │
                    │  ┌───────────────────────┐  │
                    │  │  JPA Repositories     │  │ ◄─── Adaptadores de Salida
                    │  │  Kafka Producers      │  │
                    │  │  External Clients     │  │
                    │  └───────────────────────┘  │
                    └─────────────────────────────┘
```

## 🛠️ Tecnologías

### Backend
- **Java 17+**
- **Spring Boot 3.2+**
- **Spring Cloud Gateway** - API Gateway
- **Spring Security** - OAuth2 Resource Server
- **Spring Data JPA** - Persistencia
- **Spring Kafka** - Event Streaming

### Infraestructura
- **Apache Kafka 3.6+** - Message Broker
- **PostgreSQL 15+** - Base de datos
- **Docker & Docker Compose** - Containerización
- **Maven** - Gestión de dependencias

### Testing
- **JUnit 5** - Testing unitario
- **Mockito** - Mocking
- **Testcontainers** - Testing de integración

## 📁 Estructura del Proyecto

```
microservices-event-driven-saga/
├── api-gateway/              # Spring Cloud Gateway + OAuth2
├── order-service/            # Gestión de pedidos + Saga Orchestrator
├── payment-service/          # Procesamiento de pagos
├── inventory-service/        # Gestión de inventario
├── notification-service/     # Envío de notificaciones
├── shared-kernel/            # DTOs y eventos compartidos
├── docs/                     # Documentación técnica
└── docker-compose.yml        # Orquestación de servicios
```

### Arquitectura Hexagonal en cada Servicio

```
service/
└── src/main/java/com/ecommerce/{service}/
    ├── domain/                    # ⬡ HEXÁGONO (Núcleo)
    │   ├── model/                 # Entidades de dominio
    │   ├── port/
    │   │   ├── in/                # Puertos de entrada (Use Cases)
    │   │   └── out/               # Puertos de salida (Interfaces)
    │   └── service/               # Lógica de negocio
    ├── application/               # Orquestación
    │   └── eventhandler/          # Handlers de eventos Kafka
    └── infrastructure/            # Adaptadores
        ├── adapter/
        │   ├── in/                # REST, Kafka Consumers
        │   └── out/               # JPA, Kafka Producers
        └── config/                # Configuración Spring
```

## 📦 Requisitos Previos

- **JDK 17+** instalado
- **Maven 3.8+** instalado
- **Docker** y **Docker Compose** instalados
- **Git** instalado
- (Opcional) **Postman** o **curl** para probar APIs

## 🚀 Instalación y Ejecución

### 1. Clonar el repositorio

```bash
git clone https://github.com/tu-usuario/microservices-event-driven-saga.git
cd microservices-event-driven-saga
```

### 2. Construir todos los servicios

```bash
mvn clean install
```

### 3. Levantar la infraestructura (Kafka, PostgreSQL)

```bash
docker-compose up -d kafka zookeeper postgres-order postgres-payment postgres-inventory
```

### 4. Levantar los microservicios

**Opción A: Con Docker Compose (Todo en contenedores)**

```bash
docker-compose up -d
```

**Opción B: Ejecutar localmente (Desarrollo)**

```bash
# Terminal 1 - API Gateway
cd api-gateway && mvn spring-boot:run

# Terminal 2 - Order Service
cd order-service && mvn spring-boot:run

# Terminal 3 - Payment Service
cd payment-service && mvn spring-boot:run

# Terminal 4 - Inventory Service
cd inventory-service && mvn spring-boot:run

# Terminal 5 - Notification Service
cd notification-service && mvn spring-boot:run
```

### 5. Verificar que los servicios estén corriendo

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

## 🔌 API Endpoints

### Autenticación

```bash
POST /auth/token
Content-Type: application/json

{
  "username": "user@example.com",
  "password": "password"
}

Response:
{
  "access_token": "eyJhbGciOiJIUzI1NiIs...",
  "token_type": "Bearer",
  "expires_in": 3600
}
```

### Order Service (a través del API Gateway)

```bash
# Crear orden (Requiere autenticación)
POST http://localhost:8080/api/orders
Authorization: Bearer {token}
Content-Type: application/json

{
  "customerId": "customer-123",
  "items": [
    {
      "productId": "product-1",
      "quantity": 2,
      "price": 29.99
    }
  ]
}

# Obtener orden
GET http://localhost:8080/api/orders/{orderId}
Authorization: Bearer {token}

# Obtener todas las órdenes del usuario
GET http://localhost:8080/api/orders
Authorization: Bearer {token}
```

### Inventory Service

```bash
# Consultar stock de producto
GET http://localhost:8080/api/inventory/products/{productId}
Authorization: Bearer {token}
```

### Payment Service

```bash
# Consultar estado de pago
GET http://localhost:8080/api/payments/{paymentId}
Authorization: Bearer {token}
```

## 🔄 Flujo del Saga Pattern

### Caso de Éxito: Creación de Orden

```
1. Client → Order Service: POST /api/orders
2. Order Service: Crea orden con estado PENDING
3. Order Service → Kafka: OrderCreatedEvent
4. Inventory Service ← Kafka: Escucha OrderCreatedEvent
5. Inventory Service: Reserva stock
6. Inventory Service → Kafka: InventoryReservedEvent
7. Payment Service ← Kafka: Escucha InventoryReservedEvent
8. Payment Service: Procesa pago
9. Payment Service → Kafka: PaymentProcessedEvent
10. Order Service ← Kafka: Escucha PaymentProcessedEvent
11. Order Service: Actualiza orden a CONFIRMED
12. Order Service → Kafka: OrderConfirmedEvent
13. Notification Service ← Kafka: Escucha OrderConfirmedEvent
14. Notification Service: Envía email de confirmación
15. Client ← Order Service: Respuesta 201 Created
```

### Caso de Fallo: Compensación Automática

```
1. Client → Order Service: POST /api/orders
2. Order Service: Crea orden con estado PENDING
3. Order Service → Kafka: OrderCreatedEvent
4. Inventory Service: Reserva stock exitosamente
5. Inventory Service → Kafka: InventoryReservedEvent
6. Payment Service: ❌ Pago rechazado (fondos insuficientes)
7. Payment Service → Kafka: PaymentFailedEvent
8. Order Service ← Kafka: Escucha PaymentFailedEvent
9. Order Service → Kafka: ReleaseInventoryCommand (Compensación)
10. Inventory Service: Libera stock reservado
11. Order Service: Actualiza orden a CANCELLED
12. Notification Service: Envía email de orden cancelada
13. Client ← Order Service: Respuesta con estado de error
```

## 🔐 Seguridad

### OAuth 2.0 + JWT

Todos los endpoints protegidos requieren un token JWT válido:

```bash
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

### Configuración de Resource Server

Cada microservicio valida tokens JWT usando Spring Security OAuth2 Resource Server:

```yaml
spring:
  security:
    oauth2:
      resourceserver:
        jwt:
          issuer-uri: http://localhost:9000
          jwk-set-uri: http://localhost:9000/.well-known/jwks.json
```

### Roles y Permisos

- `ROLE_USER`: Operaciones básicas (crear órdenes, consultar)
- `ROLE_ADMIN`: Operaciones administrativas

## 🧪 Testing

### Ejecutar todos los tests

```bash
mvn test
```

### Tests por servicio

```bash
# Order Service
cd order-service && mvn test

# Payment Service
cd payment-service && mvn test
```

### Tests de Integración con Testcontainers

Los tests de integración utilizan Testcontainers para levantar PostgreSQL y Kafka:

```bash
mvn verify
```

## 📚 Documentación

- [Arquitectura Hexagonal](docs/hexagonal-architecture.md)
- [Patrón Saga](docs/saga-pattern.md)
- [Diagrama de Arquitectura](docs/architecture-diagram.md)
- [Guía de Setup Completa](docs/setup-guide.md)
- [API Documentation (OpenAPI)](http://localhost:8080/swagger-ui.html)

## 🎯 Decisiones de Diseño

### ¿Por qué Arquitectura Hexagonal?

- **Testabilidad**: El dominio es independiente de frameworks
- **Mantenibilidad**: Cambiar infraestructura no afecta lógica de negocio
- **Claridad**: Separación explícita de responsabilidades

### ¿Por qué Saga Orchestration y no Choreography?

- **Control centralizado**: Order Service coordina el flujo completo
- **Fácil visualización**: El estado del saga está en un solo lugar
- **Compensaciones claras**: Lógica de rollback centralizada
- **Mejor para workflows complejos** con múltiples pasos

### ¿Por qué PostgreSQL por servicio?

- **Autonomía**: Cada servicio gestiona su propia base de datos
- **Escalabilidad**: Bases de datos independientes se escalan individualmente
- **Resiliencia**: Fallo en una BD no afecta otros servicios

## 📝 Licencia

Este proyecto está bajo la Licencia MIT - ver [LICENSE](LICENSE) para más detalles.

## 👤 Autor

**Daniel Pinto**
- GitHub: [@tu-usuario](https://github.com/danielpinto2407)
- LinkedIn: [tu-perfil](https://www.linkedin.com/in/daniel-pinto-791773a1/)

## 🙏 Agradecimientos

- Patrón Saga inspirado en el paper de Chris Richardson
- Arquitectura Hexagonal basada en conceptos de Alistair Cockburn
- Comunidad de Spring Boot y Apache Kafka

---

⭐ Si este proyecto te fue útil, considera darle una estrella en GitHub!