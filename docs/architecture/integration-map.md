# Integration Map - Ticket Blockchain Portal

## Overview

Este documento define todas las integraciones entre sistemas, protocolos, contratos y politicas de comunicacion del ecosistema Ticket Blockchain Portal.

---

## Gateway Routing

### Configuracion Actual (`gateway-ticket/RouteConfig.kt`)

| Ruta Gateway | Target | Puerto | Estado |
|--------------|--------|--------|--------|
| `/v1/ms-ticket-user/**` | `http://localhost:8380` | 8380 | ✅ Configurado |
| `/v1/ms-ticket-management/**` | `http://localhost:8280` | 8280 | ✅ Configurado |
| `/v1/ms-ticket-payment/**` | `http://localhost:8182` | 8182 | ✅ Configurado |
| `/v1/ms-ticket-cripto/**` | `http://localhost:8183` | 8183 | ✅ Configurado |

### Seguridad del Gateway (`gateway-ticket/SecurityConfig.kt`)

| Ruta | Auth | Notas |
|------|------|-------|
| `/v1/ms-ticket-user/auth/**` | Publica | Login y registro |
| `GET /v1/ms-ticket-management/events` | Publica | Catalogo publico |
| `GET /v1/ms-ticket-management/events/**` | Publica | Detalle evento publico |
| `/v1/ms-ticket-user/api-docs/**` | Publica | Swagger |
| `/v1/ms-ticket-management/api-docs/**` | Publica | Swagger |
| Todas las demas | JWT requerido | OAuth2 Resource Server |

**JWT Claims extraidos:**
- `roles` → `ROLE_{role}`
- `local_user_id` → Identificador de usuario

---

## API Contracts

### 1. ms-ticket-user (Puerto: 8380)

**OpenAPI Source:** `projects/ms-ticket-user/src/main/resources/openapi.yaml`

#### Endpoints

| Metodo | Path | Auth | Descripcion | Request | Response |
|--------|------|------|-------------|---------|----------|
| `POST` | `/auth/login` | Publica | Autenticar usuario | `LoginRequest` (username, password) | `LoginResponse` (token, user) |
| `POST` | `/auth/register` | Publica | Registrar nuevo usuario | `UserRegistrationRequest` (email, password, firstName, lastName, documentType, documentNumber) | `201 Created` |
| `GET` | `/me` | JWT | Obtener perfil propio | - | `UserResponse` |
| `PUT` | `/me` | JWT | Actualizar perfil propio | `UpdateProfileRequest` (firstName, lastName, currentPassword, newPassword) | `200 OK` |
| `GET` | `/admin/users` | JWT + ADMIN | Listar usuarios | Query params | Lista de usuarios |

#### Error Contract

| Status Code | Escenario |
|-------------|-----------|
| `400` | Validacion de campos |
| `401` | Credenciales invalidas / JWT invalido |
| `404` | Usuario no encontrado |
| `409` | Email o documento duplicado |
| `500` | Error interno |

---

### 2. ms-ticket-management (Puerto: 8280)

**OpenAPI Source:** `projects/ms-ticket-management/src/main/resources/openapi.yaml`

#### Endpoints Publicos (Catalogo)

| Metodo | Path | Auth | Descripcion | Request | Response |
|--------|------|------|-------------|---------|----------|
| `GET` | `/events` | Publica | Listar eventos | Query: `status`, `sort` | `List<Event>` |
| `GET` | `/events/{eventId}` | Publica | Detalle de evento | Path: `eventId` | `EventDetail` |

#### Endpoints de Compra

| Metodo | Path | Auth | Descripcion | Request | Response |
|--------|------|------|-------------|---------|----------|
| `POST` | `/purchase/checkout` | JWT | Iniciar flujo de compra | `CheckoutRequest` (eventId, locationId, mpToken, payerEmail) | `CheckoutResponse` (orderId, paymentStatus) |
| `GET` | `/users/{userId}/tickets` | JWT | Ver boletas de usuario | Path: `userId` | `List<UserTicketView>` |
| `GET` | `/tickets/qr/{orderId}` | JWT | Obtener QR dinamico | Path: `orderId` | QR data (rotativo cada 30s) |

#### Endpoints de Administracion

| Metodo | Path | Auth | Descripcion | Request | Response |
|--------|------|------|-------------|---------|----------|
| `POST` | `/events/create` | JWT + ADMIN | Crear evento | Multipart: evento + imagenes | `Event` creado |
| `PUT` | `/events/{eventId}` | JWT + ADMIN | Actualizar evento | Path: `eventId`, Body: datos | `Event` actualizado |

#### Error Contract

| Status Code | Escenario |
|-------------|-----------|
| `400` | Validacion de campos |
| `401` | JWT invalido o ausente |
| `403` | Sin permisos de admin |
| `404` | Evento/orden no encontrado |
| `409` | Stock insuficiente |
| `422` | Regla de negocio violada |
| `500` | Error interno |

---

### 3. ms-ticket-payment (Puerto: 8182)

**OpenAPI Source:** `projects/ms-ticket-payment/src/main/resources/openapi.yaml`

#### Endpoints

| Metodo | Path | Auth | Descripcion | Request | Response |
|--------|------|------|-------------|---------|----------|
| `POST` | `/payment` | JWT | Crear pago | `PaymentRequest` (eventId, seatId, payerEmail, transactionAmount, installments, token) | `CreatePaymentResponse` (uuid, mpPaymentId, status) |
| `GET` | `/payment/{uuid}` | JWT | Consultar estado de pago | Path: `uuid` | `PaymentStatus` (status, mpStatus, amount) |
| `POST` | `/payment/{uuid}/refund` | JWT + ADMIN | Reembolsar pago | Path: `uuid` | `RefundResponse` (uuid, status, refundedAmount) |

#### Error Contract

| Status Code | Escenario |
|-------------|-----------|
| `400` | Token MP invalido / validacion |
| `401` | JWT invalido |
| `404` | Pago no encontrado |
| `502` | Error en Mercado Pago |
| `500` | Error interno |

---

### 4. ms-ticket-cripto (Puerto: 8183)

**OpenAPI Source:** `projects/ms-ticket-cripto/src/main/resources/openapi.yaml`

#### Endpoints de Wallets

| Metodo | Path | Auth | Descripcion | Request | Response |
|--------|------|------|-------------|---------|----------|
| `POST` | `/wallets/generate` | JWT | Generar wallet para usuario | `WalletGenerateRequest` (email) | `WalletGenerateResponse` (walletAddress, status, keystore) |
| `GET` | `/wallets/status` | JWT | Consultar estado de wallet | - | `WalletStatusResponse` |

#### Endpoints de Contratos

| Metodo | Path | Auth | Descripcion | Request | Response |
|--------|------|------|-------------|---------|----------|
| `POST` | `/contracts/deploy` | JWT + ADMIN | Desplegar contrato para evento | `JobStatusRequest` (eventId, eventName, eventSymbol, maxSupply) | `JobStatusResponse` (jobId, status) |
| `GET` | `/contracts/status/{jobId}` | JWT | Consultar estado de deploy | Path: `jobId` | `JobStatusResponse` (contractAddress, txHash, status) |

#### Endpoints de Minteo

| Metodo | Path | Auth | Descripcion | Request | Response |
|--------|------|------|-------------|---------|----------|
| `POST` | `/tickets/mint` | JWT | Iniciar minteo de boleta NFT | `MintRequest` (walletAddress, metadata: eventId, orderId, seatInfo) | `MintResponse` (transactionId, status) |
| `GET` | `/tickets/mint/{transactionId}` | JWT | Consultar estado de minteo | Path: `transactionId` | `MintResponse` (tokenId, txHash, status) |

#### Error Contract

| Status Code | Escenario |
|-------------|-----------|
| `400` | Parametros invalidos |
| `401` | JWT invalido |
| `404` | Wallet/contrato no encontrado |
| `500` | Error en blockchain |

---

## Integraciones Service-to-Service

### 1. ms-ticket-management → ms-ticket-payment

| Atributo | Valor |
|----------|-------|
| **Tipo** | Sync REST |
| **Adapter** | `PaymentServiceAdapter.kt` |
| **Base URL** | `${PAYMENT_SERVICE_URL:http://localhost:8182/v1/ms-ticket-payment}` |
| **Timeout** | 30s (default RestClient) |
| **Retry** | No implementado (manejar en saga) |
| **Idempotencia** | Via `externalReference` (orderId) |
| **Endpoints usados** | `POST /payment`, `GET /payment/{uuid}`, `POST /payment/{uuid}/refund` |

**DTOs de intercambio:**
```kotlin
// Request
data class PaymentCreateRequest(
    val eventId: String,
    val seatId: String,
    val payerEmail: String,
    val transactionAmount: BigDecimal,
    val installments: Int,
    val token: String,
    val externalReference: String
)

// Response
data class PaymentCreateResponse(
    val uuid: UUID,
    val mpPaymentId: String?,
    val status: String
)
```

---

### 2. ms-ticket-management → ms-ticket-cripto

| Atributo | Valor |
|----------|-------|
| **Tipo** | Sync REST |
| **Adapter** | `CriptoServiceAdapter.kt` |
| **Base URL** | `${CRIPTO_SERVICE_URL:http://localhost:8183/v1/ms-ticket-cripto}` |
| **Timeout** | 60s (blockchain operations) |
| **Retry** | No implementado (manejar en saga) |
| **Idempotencia** | Via userId (wallet) y orderId (mint) |
| **Endpoints usados** | `POST /wallets/generate`, `POST /tickets/mint`, `GET /tickets/mint/{transactionId}` |

**DTOs de intercambio:**
```kotlin
// Wallet Request
data class WalletGenerateRequest(
    val userId: UUID,
    val email: String
)

// Mint Request
data class MintRequest(
    val walletAddress: String,
    val metadata: Map<String, Any> // eventId, orderId, seatInfo
)
```

---

### 3. ms-ticket-management → AWS S3

| Atributo | Valor |
|----------|-------|
| **Tipo** | Sync REST (AWS SDK) |
| **Adapter** | `S3ImageStorageAdapter.kt` |
| **Bucket** | `${AWS_S3_BUCKET_NAME:ticket-events-bucket}` |
| **Region** | `${AWS_REGION:us-east-2}` |
| **Max File Size** | 10MB |
| **Uso** | Almacenar imagenes de eventos (main + galeria) |

---

### 4. ms-ticket-user → Keycloak

| Atributo | Valor |
|----------|-------|
| **Tipo** | Sync REST (Keycloak Admin API) |
| **Adapter** | `KeycloakAuthAdapter.kt`, `KeycloakAdminClient.kt` |
| **Realm** | `Ticket` |
| **Admin Client** | `gateway-client` |
| **Endpoints usados** | Login (password grant), Register (create user), Update profile |

---

### 5. ms-ticket-payment → Mercado Pago

| Atributo | Valor |
|----------|-------|
| **Tipo** | Sync REST (Mercado Pago SDK) |
| **Adapter** | `MercadoPagoAdapter.kt` |
| **Auth** | `MERCADO_PAGO_ACCESS_TOKEN` |
| **Endpoints usados** | Create payment, Get payment info, Refund payment |

---

### 6. ms-ticket-cripto → Polygon Network

| Atributo | Valor |
|----------|-------|
| **Tipo** | Sync JSON-RPC (Web3j) |
| **Adapter** | `PolygonWalletAdapter`, `PolygonContractAdapter`, `PolygonMintAdapter` |
| **Node URL** | `${BLOCKCHAIN_NODE_URL}` |
| **Funder Key** | `${BLOCKCHAIN_PRIVATE_KEY}` |
| **Wallet Factory** | `${WALLET_FACTORY_ADDRESS}` |
| **Contrato Solidity** | `src/main/resources/solidity/EventContract.sol` (ERC-721) |

---

## Politicas de Comunicacion

### Timeouts por Tipo de Integracion

| Tipo | Timeout | Justificacion |
|------|---------|---------------|
| Auth (Keycloak) | 10s | Operacion rapida |
| Catalogo (DB local) | 5s | Query simple |
| Pagos (Mercado Pago) | 30s | Procesamiento externo |
| Blockchain (Polygon) | 60s | Confirmacion de bloque |
| S3 (Imagenes) | 15s | Upload de archivos |

### Retry Policy

| Integracion | Retry | Backoff | Max Intentos |
|-------------|-------|---------|--------------|
| Keycloak | No | - | 1 (fail fast) |
| Mercado Pago | Si | Exponencial | 3 |
| Polygon | Si | Exponencial | 3 |
| S3 | Si | Exponencial | 3 |
| DB Local | No | - | 1 (transaccional) |

### Circuit Breaker

Actualmente **no implementado** en ningun microservicio. Recomendacion:

| Dependencia | Threshold | Timeout | Fallback |
|-------------|-----------|---------|----------|
| ms-ticket-payment | 5 fallos / 30s | 30s | Rechazar compra, mensaje al usuario |
| ms-ticket-cripto | 5 fallos / 30s | 60s | Rechazar compra, mensaje al usuario |
| Keycloak | 3 fallos / 30s | 10s | Rechazar auth, mensaje al usuario |

---

## CORS Configuration

### Gateway (`gateway-ticket`)

| Parametro | Valor |
|-----------|-------|
| `allowed-origin-patterns` | `${CORS_ALLOWED_ORIGIN_PATTERNS:http://localhost:*}` |
| `allowed-methods` | `GET,POST,PUT,PATCH,DELETE,OPTIONS` |
| `allowed-headers` | `*` |
| `exposed-headers` | `Authorization,Content-Disposition` |
| `allow-credentials` | `true` |
| `max-age-seconds` | `3600` |

### ms-ticket-management

Misma configuracion que Gateway. Debe incluir origenes de:
- `fr-ticket` (portal publico) - Puerto 3000
- `fr-ticket-admin` (panel admin) - Puerto 3001

---

## Variables de Entorno por Servicio

### gateway-ticket

| Variable | Default | Descripcion |
|----------|---------|-------------|
| `PORT` | `8180` | Puerto del servicio |
| `KEYCLOAK_URL` | `http://localhost:8080` | URL de Keycloak |
| `KEYCLOAK_REALM` | `Ticket` | Realm de Keycloak |
| `CORS_ALLOWED_ORIGIN_PATTERNS` | `http://localhost:*` | Patrones CORS |

### ms-ticket-user

| Variable | Default | Descripcion |
|----------|---------|-------------|
| `PORT` | `8380` | Puerto del servicio |
| `DB_HOST` | `localhost` | Host PostgreSQL |
| `DB_PORT` | `5432` | Puerto PostgreSQL |
| `DB_NAME` | `ms_ticket_user` | Nombre de BD |
| `DB_USER` | `postgres` | Usuario BD |
| `DB_PASSWORD` | `postgres` | Password BD |
| `KEYCLOAK_URL` | `http://localhost:8080` | URL de Keycloak |
| `KEYCLOAK_ADMIN_CLIENT_ID` | `gateway-client` | Client ID admin |
| `KEYCLOAK_ADMIN_CLIENT_SECRET` | *(sensible)* | Client Secret admin |
| `SECURITY_USER_ID_CLAIM` | `local-user-id` | Claim para userId |

### ms-ticket-management

| Variable | Default | Descripcion |
|----------|---------|-------------|
| `PORT` | `8280` | Puerto del servicio |
| `DB_HOST` | `localhost` | Host PostgreSQL |
| `DB_PORT` | `5432` | Puerto PostgreSQL |
| `DB_NAME` | `ticket_db` | Nombre de BD |
| `DB_USER` | `postgres` | Usuario BD |
| `DB_PASSWORD` | `postgres` | Password BD |
| `CRIPTO_SERVICE_URL` | `http://localhost:8183/v1/ms-ticket-cripto` | URL servicio cripto |
| `PAYMENT_SERVICE_URL` | `http://localhost:8182/v1/ms-ticket-payment` | URL servicio pago |
| `QR_SECRET_KEY` | `dev-only-change-me` | Clave para firma HMAC |
| `AWS_REGION` | `us-east-2` | Region AWS |
| `AWS_ACCESS_KEY_ID` | *(sensible)* | Access Key AWS |
| `AWS_SECRET_ACCESS_KEY` | *(sensible)* | Secret Key AWS |
| `AWS_S3_BUCKET_NAME` | `ticket-events-bucket` | Bucket S3 |

### ms-ticket-payment

| Variable | Default | Descripcion |
|----------|---------|-------------|
| `PORT` | `8182` | Puerto del servicio |
| `DB_HOST` | `localhost` | Host PostgreSQL |
| `DB_PORT` | `5432` | Puerto PostgreSQL |
| `DB_NAME` | `ticket_db` | Nombre de BD |
| `DB_USER` | `postgres` | Usuario BD |
| `DB_PASSWORD` | `postgres` | Password BD |
| `MERCADO_PAGO_ACCESS_TOKEN` | *(sensible)* | Token de Mercado Pago |

### ms-ticket-cripto

| Variable | Default | Descripcion |
|----------|---------|-------------|
| `PORT` | `8183` | Puerto del servicio |
| `DB_HOST` | `localhost` | Host PostgreSQL |
| `DB_PORT` | `5432` | Puerto PostgreSQL |
| `DB_NAME` | `ticket_db` | Nombre de BD |
| `DB_USER` | `postgres` | Usuario BD |
| `DB_PASSWORD` | `postgres` | Password BD |
| `KEYCLOAK_URL` | `http://localhost:8080` | URL de Keycloak |
| `BLOCKCHAIN_NODE_URL` | *(requerido)* | URL del nodo Polygon |
| `BLOCKCHAIN_PRIVATE_KEY` | *(sensible)* | Private key del funder |
| `WALLET_FACTORY_ADDRESS` | *(requerido)* | Address del factory contract |

---

## Migraciones de Base de Datos (Flyway)

### ms-ticket-user

| Version | Script | Descripcion |
|---------|--------|-------------|
| V1 | `V1__Initial_User_Schema.sql` | Esquema inicial de usuarios |

### ms-ticket-management

| Version | Script | Descripcion |
|---------|--------|-------------|
| V1 | `V1__Initial_Schema_Events.sql` | Tabla de eventos |
| V2 | `V2__Orders_and_Tickets.sql` | Tablas de ordenes y tickets |
| V3 | `V3__Add_Event_Descriptions.sql` | Descripciones de eventos |
| V4 | `V4__Add_Status_and_Deleted_to_Events.sql` | Status y soft delete |
| V5 | `V5__Migrate_LiferayId_to_UUID.sql` | Migracion a UUID |
| V6 | `V6__Add_Event_Images.sql` | Imagenes de eventos |

### ms-ticket-payment

| Version | Script | Descripcion |
|---------|--------|-------------|
| V1 | `V1__create_payment_table.sql` | Tabla de pagos |

### ms-ticket-cripto

| Version | Script | Descripcion |
|---------|--------|-------------|
| V1 | `V1__create_contract_table.sql` | Tabla de contratos |
| V2 | `V2__create_mint_table.sql` | Tabla de minteos |
| V3 | `V3__create_wallets_table.sql` | Tabla de wallets |

---

## Observabilidad

### Health Checks

Todos los servicios Spring Boot exponen:
- `GET /actuator/health` - Estado de salud

### Logging

- Formato: Default Spring Boot
- Level: INFO (produccion), DEBUG (desarrollo)
- Correlation ID: **No implementado** - Recomendacion: agregar `X-Correlation-Id` en Gateway y propagar a todos los servicios.

### Metrics

- **No implementado** - Recomendacion: agregar Micrometer + Prometheus para metrics de:
  - Request rate por endpoint
  - Response time (p50, p95, p99)
  - Error rate
  - Blockchain transaction status
  - Payment status distribution

---

## Pending Integrations

### 1. Gateway → ms-ticket-payment

**Estado:** ✅ Configurado en `RouteConfig.kt`

### 2. Gateway → ms-ticket-cripto

**Estado:** ✅ Configurado en `RouteConfig.kt`

### 3. Gateway Security → ms-ticket-payment y ms-ticket-cripto

**Estado:** ✅ Rutas publicas de Swagger configuradas en `SecurityConfig.kt`

### 4. fr-ticket → Gateway

**Estado:** ✅ IMPLEMENTADO

**Integracion:**
- fr-ticket consume APIs via Gateway en `http://localhost:8180`
- API client centralizado con Axios (`services/api-client.ts`)
- Rutas publicas: `/v1/ms-ticket-management/events/**`
- Rutas autenticadas: `/v1/ms-ticket-user/auth/**`, `/v1/ms-ticket-management/purchase/**`, `/v1/ms-ticket-management/users/*/tickets/**`
- Token JWT almacenado en localStorage y propagado via header `Authorization`
- Servicios implementados: `auth.service.ts`, `events.service.ts`, `purchase.service.ts`, `tickets.service.ts`, `profile.service.ts`

**Variables de Entorno:**
| Variable | Default | Descripcion |
|----------|---------|-------------|
| `NEXT_PUBLIC_API_URL` | `http://localhost:8180` | URL del API Gateway |
| `NEXT_PUBLIC_MP_PUBLIC_KEY` | *(requerido)* | Public key de Mercado Pago |

---

### 5. fr-ticket-admin → Gateway

**Estado:** ✅ IMPLEMENTADO

**Integracion:**
- fr-ticket-admin consume APIs via Gateway en `http://localhost:8180`
- API client via Refine data provider
- Rutas autenticadas: todas requieren rol `ADMINISTRADOR`
- Funcionalidades: CRUD eventos, gestion de usuarios, validacion QR

**Variables de Entorno:**
| Variable | Default | Descripcion |
|----------|---------|-------------|
| `NEXT_PUBLIC_API_URL` | `http://localhost:8180` | URL del API Gateway |
