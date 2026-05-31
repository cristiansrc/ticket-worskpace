# Context Map - Ticket Blockchain Portal

## Bounded Contexts

### 1. Identity & Access Context

**Microservicio:** `ms-ticket-user`
**Owner Tecnico:** Equipo Backend
**Owner Funcional:** Equipo de Producto

**Responsabilidad:** Gestion de identidades, autenticacion, registro y perfiles de usuario.

**Modelo de Dominio:**
- `User`: Usuario del sistema con email, nombre, documento, roles y estado.
- `UserStatus`: ACTIVE, INACTIVE

**Lenguaje Ubicuo:**
| Termino | Significado |
|---------|-------------|
| Usuario | Persona registrada en la plataforma |
| Perfil | Datos personales del usuario (nombre, documento) |
| Rol | Permiso asignado (COMPRADOR, ADMINISTRADOR, VALIDADOR) |
| Credenciales | Username/password gestionados en Keycloak |

**APIs:**
- `POST /auth/login` - Autenticacion
- `POST /auth/register` - Registro
- `GET /me` - Obtener perfil propio
- `PUT /me` - Actualizar perfil propio
- `GET /admin/users` - Listar usuarios (admin)

---

### 2. Event & Catalog Context

**Microservicio:** `ms-ticket-management`
**Owner Tecnico:** Equipo Backend
**Owner Funcional:** Equipo de Producto / Operaciones

**Responsabilidad:** Gestion de eventos, catalogo publico, ubicaciones, imagenes y disponibilidad de boletas.

**Modelo de Dominio:**
- `Event`: Evento con nombre, fecha, lugar, descripciones, estado e imagenes.
- `EventLocation`: Ubicacion/seccion dentro de un evento con precio y capacidad.
- `EventStatus`: DRAFT, PUBLISHED, IN_PROGRESS, COMPLETED, CANCELLED
- `EventImage`: Imagen del evento (main o galeria) almacenada en S3.

**Lenguaje Ubicuo:**
| Termino | Significado |
|---------|-------------|
| Evento | Actividad con fecha, lugar y boletas |
| Ubicacion | Zona/seccion con precio y capacidad |
| Catalogo | Lista publica de eventos disponibles |
| Stock | Boletas disponibles por ubicacion |

**APIs:**
- `GET /events` - Listar eventos (publico)
- `GET /events/{eventId}` - Detalle de evento (publico)
- `POST /events/create` - Crear evento (admin)
- `PUT /events/{eventId}` - Actualizar evento (admin)

---

### 3. Purchase & Order Context

**Microservicio:** `ms-ticket-management` (mismo servicio, contexto diferente)
**Owner Tecnico:** Equipo Backend
**Owner Funcional:** Equipo de Producto

**Responsabilidad:** Flujo de compra, gestion de ordenes, generacion de QR dinamico.

**Modelo de Dominio:**
- `Order`: Orden de compra con userId, eventId, locationId, estado de pago y blockchain.
- `PaymentStatus`: PENDING, APPROVED, REJECTED, REFUNDED
- `BlockchainStatus`: PENDING, CONFIRMED, FAILED
- `QrValidationResult`: Resultado de validacion de QR con firma HMAC.

**Lenguaje Ubicuo:**
| Termino | Significado |
|---------|-------------|
| Orden | Registro de compra iniciada |
| Checkout | Proceso de compra completo |
| QR Dinamico | Codigo rotativo con firma para validacion |
| Ticket NFT | Boleta minteada en blockchain |

**APIs:**
- `POST /purchase/checkout` - Iniciar flujo de compra
- `GET /users/{userId}/tickets` - Ver boletas de un usuario
- `GET /tickets/qr/{orderId}` - Obtener QR dinamico

**Nota:** Este contexto comparte base de datos con Event & Catalog pero tiene modelos y responsabilidades diferentes. Idealmente deberian separarse en el futuro.

---

### 4. Payment Context

**Microservicio:** `ms-ticket-payment`
**Owner Tecnico:** Equipo Backend
**Owner Funcional:** Equipo de Finanzas / Producto

**Responsabilidad:** Procesamiento de pagos, integracion con Mercado Pago, reembolsos.

**Modelo de Dominio:**
- `Payment`: Transaccion de pago con datos de Mercado Pago.
- `PaymentStatusEnum`: pending, approved, in_process, rejected, cancelled, refunded

**Lenguaje Ubicuo:**
| Termino | Significado |
|---------|-------------|
| Pago | Transaccion procesada |
| Preference | Preferencia de pago en Mercado Pago |
| Reembolso | Devolucion total del monto cobrado |
| External Reference | Identificador unico de la orden en MP |

**APIs:**
- `POST /payment` - Crear pago
- `GET /payment/{uuid}` - Consultar estado
- `POST /payment/{uuid}/refund` - Reembolsar pago

---

### 5. Blockchain Context

**Microservicio:** `ms-ticket-cripto`
**Owner Tecnico:** Equipo Blockchain
**Owner Funcional:** Equipo de Producto

**Responsabilidad:** Interaccion con Polygon: wallets, contratos inteligentes, minteo de NFTs.

**Modelo de Dominio:**
- `Wallet`: Billetera del usuario en Polygon con address y keystore.
- `Contract`: Smart contract ERC-721 desplegado para un evento.
- `Mint`: Proceso de minteo de un NFT (boleta) en blockchain.
- `WalletStatus`: PENDING, ACTIVE, FAILED
- `ContractStatus`: PENDING_CONFIRMATION, DEPLOYED, FAILED
- `MintStatus`: PENDING, IN_PROGRESS, CONFIRMED, FAILED

**Lenguaje Ubicuo:**
| Termino | Significado |
|---------|-------------|
| Wallet | Billetera digital en Polygon |
| Contrato | Smart contract ERC-721 por evento |
| Minteo | Creacion de NFT en blockchain |
| TokenId | Identificador unico del NFT |
| TxHash | Hash de transaccion en blockchain |
| Job | Tarea asincrona de deploy o minteo |

**APIs:**
- `POST /wallets/generate` - Generar wallet para usuario
- `GET /wallets/status` - Consultar estado de wallet
- `POST /contracts/deploy` - Desplegar contrato para evento
- `GET /contracts/status/{jobId}` - Consultar estado de deploy
- `POST /tickets/mint` - Iniciar minteo de boleta
- `GET /tickets/mint/{transactionId}` - Consultar estado de minteo

---

### 6. Admin Portal Context

**Frontend:** `fr-ticket-admin`
**Owner Tecnico:** Equipo Frontend
**Owner Funcional:** Equipo de Operaciones

**Responsabilidad:** Panel de administracion para gestion de eventos, usuarios, validacion QR y dashboard.

**Stack:** Next.js 15 + Refine + shadcn/ui + Tailwind CSS v4

**Funcionalidades Implementadas:**
- ✅ CRUD de eventos (crear, editar, publicar)
- ✅ Listado y gestion de usuarios
- ✅ Login con Keycloak
- ✅ Panel de administracion con Refine

**Funcionalidades Pendientes:**
- Validacion de QR en puerta
- Dashboard de ventas y estadisticas
- Gestion de imagenes de eventos (S3)

**Integracion:**
- Consume APIs via Gateway en `http://localhost:8180`
- JWT Bearer token en header `Authorization`
- Rutas autenticadas: todas requieren rol `ADMINISTRADOR`

---

### 7. Public Portal Context

**Frontend:** `fr-ticket` ✅ FUNCIONAL
**Owner Tecnico:** Equipo Frontend
**Owner Funcional:** Equipo de Producto

**Responsabilidad:** Portal publico de venta de boletas para compradores.

**Stack:** Next.js 15 + React 19 + TypeScript + Tailwind CSS v4 + Axios + Mercado Pago SDK

**Funcionalidades Implementadas:**
- ✅ Catalogo publico de eventos (home page con grid de eventos)
- ✅ Detalle de evento con seleccion de ubicacion y cantidad
- ✅ Registro y login de usuarios
- ✅ Checkout con integracion Mercado Pago
- ✅ Perfil de usuario y "Mis Boletas"
- ✅ Visualizacion de QR dinamico para validacion
- ✅ Proteccion de rutas autenticadas
- ✅ Integracion con Gateway via API client centralizado

**Variables de Entorno:**
| Variable | Default | Descripcion |
|----------|---------|-------------|
| `NEXT_PUBLIC_API_URL` | `http://localhost:8180` | URL del API Gateway |
| `NEXT_PUBLIC_MP_PUBLIC_KEY` | *(requerido)* | Public key de Mercado Pago |

**Integracion:**
- Consume APIs via Gateway en `http://localhost:8180`
- Rutas publicas: `/v1/ms-ticket-management/events/**`
- Rutas autenticadas: `/v1/ms-ticket-user/auth/**`, `/v1/ms-ticket-management/purchase/**`, `/v1/ms-ticket-management/users/*/tickets/**`
- Token JWT almacenado en localStorage y propagado via header `Authorization`

---

## Context Map (Relaciones DDD)

```
┌─────────────────────────────────────────────────────────────────────────────────────────────┐
│                                    Context Map                                              │
│                                                                                             │
│  ┌──────────────────┐                                                                       │
│  │  Identity &      │                                                                       │
│  │  Access Context  │                                                                       │
│  │  (ms-ticket-user)│                                                                       │
│  └────────┬─────────┘                                                                       │
│           │                                                                                 │
│           │ Published Language (JWT claims)                                                  │
│           │ Upstream: Identity & Access → Downstream: Todos los demas contextos              │
│           ▼                                                                                 │
│  ┌──────────────────────────────────────────────────────────────────────────────────────┐  │
│  │                              Gateway Context                                          │  │
│  │                           (gateway-ticket)                                            │  │
│  │                                                                                       │  │
│  │  Delega autenticacion a Keycloak y propaga JWT a todos los downstream contexts.       │  │
│  └──────────────────────────────────────────────────────────────────────────────────────┘  │
│           │                                                                                 │
│           ▼                                                                                 │
│  ┌──────────────────────┐    ┌──────────────────────┐    ┌──────────────────────────────┐  │
│  │  Event & Catalog     │    │  Purchase & Order    │    │        Payment Context        │  │
│  │  Context             │◀───│  Context             │───▶│   (ms-ticket-payment)         │  │
│  │  (ms-ticket-mgmt)    │    │  (ms-ticket-mgmt)    │    │                               │  │
│  └──────────────────────┘    └──────────┬───────────┘    └──────────────────────────────┘  │
│                                         │                                                   │
│                                         │ Customer-Supplier                                 │
│                                         │ Upstream: Purchase & Order                        │
│                                         │ Downstream: Blockchain                            │
│                                         ▼                                                   │
│                              ┌──────────────────────┐                                      │
│                              │   Blockchain Context  │                                      │
│                              │  (ms-ticket-cripto)   │                                      │
│                              └──────────────────────┘                                      │
│                                                                                             │
│  ┌──────────────────────┐    ┌──────────────────────┐                                      │
│  │   Admin Portal       │    │   Public Portal      │                                      │
│  │   (fr-ticket-admin)  │    │   (fr-ticket)        │                                      │
│  │                      │    │   [FUNCIONAL]        │                                      │
│  └──────────────────────┘    └──────────────────────┘                                      │
│           │                            │                                                   │
│           └────────────┬───────────────┘                                                   │
│                        ▼                                                                   │
│              Consumer de todos los contextos via Gateway                                   │
└─────────────────────────────────────────────────────────────────────────────────────────────┘
```

## Detalle de Relaciones

### 1. Gateway → Identity & Access (Conformist)

| Atributo | Valor |
|----------|-------|
| **Tipo** | Conformist |
| **Upstream** | Identity & Access (Keycloak) |
| **Downstream** | Gateway |
| **Descripcion** | Gateway consume el JWT emitido por Keycloak sin modificar el contrato. Extrae claims `roles` y `local_user_id`. |
| **Protocolo** | OAuth2 Resource Server (JWK Set URI) |

### 2. Gateway → Todos los Microservicios (Open Host Service)

| Atributo | Valor |
|----------|-------|
| **Tipo** | Open Host Service |
| **Upstream** | Gateway |
| **Downstream** | Todos los microservicios |
| **Descripcion** | Gateway expone rutas unificadas `/v1/{service}/**` y delega a cada microservicio. |
| **Protocolo** | HTTP (Spring Cloud Gateway routing) |

### 3. Purchase & Order → Payment (Customer-Supplier)

| Atributo | Valor |
|----------|-------|
| **Tipo** | Customer-Supplier |
| **Upstream** | Payment Context |
| **Downstream** | Purchase & Order Context |
| **Descripcion** | Purchase & Order necesita procesar pagos. Payment expone API REST para crear pagos, consultar estado y reembolsar. |
| **Protocolo** | REST API sync |
| **Idempotencia** | Requerida en creacion de pago (externalReference) |
| **Timeout** | 30s recomendado |
| **Compensacion** | Si el pago falla, la orden se marca como fallida |

### 4. Purchase & Order → Blockchain (Customer-Supplier)

| Atributo | Valor |
|----------|-------|
| **Tipo** | Customer-Supplier |
| **Upstream** | Blockchain Context |
| **Downstream** | Purchase & Order Context |
| **Descripcion** | Purchase & Order necesita generar wallet y mintear NFT despues del pago exitoso. |
| **Protocolo** | REST API sync |
| **Idempotencia** | Requerida en generacion de wallet y minteo |
| **Timeout** | 60s recomendado (blockchain es mas lento) |
| **Compensacion** | Si el minteo falla, se intenta reembolso automatico |

### 5. Event & Catalog → Blockchain (Customer-Supplier)

| Atributo | Valor |
|----------|-------|
| **Tipo** | Customer-Supplier |
| **Upstream** | Blockchain Context |
| **Downstream** | Event & Catalog Context |
| **Descripcion** | Al crear un evento, se solicita deploy del contrato inteligente asociado. |
| **Protocolo** | REST API sync |
| **Compensacion** | Si el deploy falla, el evento se crea sin contractAddress |

### 6. Frontends → Gateway (Conformist)

| Atributo | Valor |
|----------|-------|
| **Tipo** | Conformist |
| **Upstream** | Gateway |
| **Downstream** | fr-ticket, fr-ticket-admin |
| **Descripcion** | Los frontends consumen las APIs expuestas por Gateway sin modificar el contrato. |
| **Protocolo** | HTTP/REST |
| **Auth** | JWT Bearer token en header Authorization |

---

## Shared Kernel

### JWT Claims (Shared entre todos los contextos)

Todos los microservicios comparten la interpretacion de los siguientes claims del JWT:

| Claim | Tipo | Descripcion |
|-------|------|-------------|
| `local_user_id` | String (UUID) | Identificador unico del usuario |
| `roles` | Array<String> | Roles del usuario (COMPRADOR, ADMINISTRADOR, VALIDADOR) |
| `email` | String | Email del usuario |
| `preferred_username` | String | Username del usuario |

### OpenAPI como Published Language

Todos los microservicios usan OpenAPI como contrato publicado entre capas:
- `ms-ticket-user`: `src/main/resources/openapi.yaml`
- `ms-ticket-management`: `src/main/resources/openapi.yaml`
- `ms-ticket-payment`: `src/main/resources/openapi.yaml`
- `ms-ticket-cripto`: `src/main/resources/openapi.yaml`

---

## Anti-Corruption Layers

### 1. PaymentServiceAdapter (en ms-ticket-management)

**Ubicacion:** `ms-ticket-management/infrastructure/adapter/output/payment/PaymentServiceAdapter.kt`

**Responsabilidad:** Traduce entre el modelo de dominio de ordenes y los DTOs del servicio de pagos. Aisla el dominio de management de los detalles de Mercado Pago.

### 2. CriptoServiceAdapter (en ms-ticket-management)

**Ubicacion:** `ms-ticket-management/infrastructure/adapter/output/cripto/CriptoServiceAdapter.kt`

**Responsabilidad:** Traduce entre el modelo de dominio de eventos/ordenes y los DTOs del servicio blockchain. Aisla el dominio de management de los detalles de Polygon y Web3j.

### 3. KeycloakAuthAdapter (en ms-ticket-user)

**Ubicacion:** `ms-ticket-user/infrastructure/adapter/output/auth/KeycloakAuthAdapter.kt`

**Responsabilidad:** Traduce entre el modelo de dominio de usuarios y las APIs de administracion de Keycloak. Aisla el dominio de user de los detalles del protocolo Keycloak Admin API.

---

## Data Ownership Matrix

| Dato | Owner | Base de Datos | Replicacion | Consistencia |
|------|-------|---------------|-------------|--------------|
| Usuarios | ms-ticket-user | `ms_ticket_user` | No | Strong |
| Eventos | ms-ticket-management | `ticket_db` | No | Strong |
| Ubicaciones | ms-ticket-management | `ticket_db` | No | Strong |
| Ordenes | ms-ticket-management | `ticket_db` | No | Strong |
| Pagos | ms-ticket-payment | `ticket_db` | No | Strong |
| Wallets | ms-ticket-cripto | `ticket_db` | No | Strong |
| Contratos | ms-ticket-cripto | `ticket_db` | No | Strong |
| Minteos | ms-ticket-cripto | `ticket_db` | No | Strong |
| Identidades | Keycloak | Keycloak DB | No | Strong |
| Imagenes | AWS S3 | S3 Bucket | No | Strong |

---

## Flujo de Consistencia Cross-Service

### Flujo de Compra (Saga implicita)

```
1. POST /purchase/checkout (ms-ticket-management)
   ├── 1a. Validar stock (local, strong consistency)
   ├── 1b. POST /payment (ms-ticket-payment) → sync
   │       └── Si falla → rollback local, error al cliente
   ├── 1c. POST /wallets/generate (ms-ticket-cripto) → sync
   │       └── Si falla → POST /payment/{uuid}/refund (compensacion)
   ├── 1d. POST /tickets/mint (ms-ticket-cripto) → sync
   │       └── Si falla → POST /payment/{uuid}/refund (compensacion)
   └── 1e. Guardar orden con estado (local, strong consistency)
```

**Tipo de consistencia:** Eventual con compensacion (saga con rollback manual)
**Idempotencia:** Requerida en todos los pasos externos
**Timeout total:** ~90s (30s pago + 60s blockchain)
