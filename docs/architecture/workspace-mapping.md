# Workspace Mapping - Ticket Blockchain Portal

## Overview

Este documento mapea todos los repositorios y proyectos dentro del workspace de solucion `ticket-worskpace`.

**Raiz del workspace:** `/home/cristiansrc/Documentos/Proyectos/ticket-worskpace`

**Estructura:**
```
ticket-worskpace/
├── .git/                          # Repo de arquitectura (workspace root)
├── .gitignore                     # Ignora projects/**
├── README.md
├── docs/
│   └── architecture/
│       ├── system-landscape.md    # Modelo C4, contexto general
│       ├── context-map.md         # Bounded Contexts DDD
│       ├── integration-map.md     # APIs, contratos, protocolos
│       └── workspace-mapping.md   # Este archivo
└── projects/                      # Sub-repositorios (ignorados por .git raiz)
    ├── gateway-ticket/
    ├── ms-ticket-user/
    ├── ms-ticket-management/
    ├── ms-ticket-payment/
    ├── ms-ticket-cripto/
    ├── fr-ticket-admin/
    └── fr-ticket/
```

---

## Mapeo de Proyectos

### Backend Services

| Proyecto | Ruta Relativa | Stack | Puerto | Bounded Context | Remote Repo | Estado |
|----------|---------------|-------|--------|-----------------|-------------|--------|
| `gateway-ticket` | `projects/gateway-ticket` | Spring Cloud Gateway + Kotlin | 8180 | Gateway / Routing | `https://gitlab.com/criptopass1-group/gateway-ticket` | ✅ Operativo |
| `ms-ticket-user` | `projects/ms-ticket-user` | Spring Boot + Kotlin + Keycloak | 8380 | Identity & Access | `https://gitlab.com/criptopass1-group/ms-ticket-user` | ✅ Operativo |
| `ms-ticket-management` | `projects/ms-ticket-management` | Spring Boot + Kotlin + Flyway | 8280 | Event & Catalog + Purchase & Order | *(por definir)* | ✅ Operativo |
| `ms-ticket-payment` | `projects/ms-ticket-payment` | Spring Boot + Kotlin + MercadoPago | 8182 | Payment | *(por definir)* | ✅ Operativo |
| `ms-ticket-cripto` | `projects/ms-ticket-cripto` | Spring Boot + Kotlin + Web3j | 8183 | Blockchain | *(por definir)* | ✅ Operativo |

### Frontends

| Proyecto | Ruta Relativa | Stack | Puerto | Bounded Context | Remote Repo | Estado |
|----------|---------------|-------|--------|-----------------|-------------|--------|
| `fr-ticket-admin` | `projects/fr-ticket-admin` | Next.js + Refine + shadcn/ui | 3001 | Admin Portal | *(por definir)* | ✅ Operativo |
| `fr-ticket` | `projects/fr-ticket` | Next.js 15 + React 19 + Tailwind CSS v4 | 3000 | Public Portal | *(por definir)* | ✅ Operativo |

---

## Detalle por Proyecto

### gateway-ticket

**Responsabilidad:** API Gateway centralizado. Routing, autenticacion OAuth2, CORS, seguridad perimetral.

**Owner Tecnico:** Equipo Backend
**Owner Funcional:** Equipo de Plataforma

**Decisiones clave:**
- Spring Cloud Gateway (WebFlux, reactivo)
- OAuth2 Resource Server con Keycloak
- Rutas con prefijo `/v1/{service}/**`
- Rutas publicas: auth, catalogo, swagger

**Archivos clave:**
- `src/main/kotlin/com/gateway/ticket/config/RouteConfig.kt` - Routing
- `src/main/kotlin/com/gateway/ticket/config/SecurityConfig.kt` - Seguridad
- `src/main/kotlin/com/gateway/ticket/config/CorsConfig.kt` - CORS
- `src/main/resources/application.yaml` - Configuracion

**Pendientes:**
- [ ] Agregar ruta para `ms-ticket-payment`
- [ ] Agregar ruta para `ms-ticket-cripto`
- [ ] Agregar rutas publicas de Swagger para payment y cripto
- [ ] Implementar rate limiting
- [ ] Agregar correlation ID propagation

---

### ms-ticket-user

**Responsabilidad:** Gestion de identidades, autenticacion, registro y perfiles de usuario. Integracion con Keycloak.

**Owner Tecnico:** Equipo Backend
**Owner Funcional:** Equipo de Producto

**Decisiones clave:**
- Keycloak como Identity Provider
- Unsigned JWT para auth interna (dev)
- Provision automatica de usuarios en Keycloak
- Base de datos propia (`ms_ticket_user`)

**Archivos clave:**
- `src/main/kotlin/com/ms/ticket/user/infrastructure/adapter/input/rest/AuthController.kt`
- `src/main/kotlin/com/ms/ticket/user/infrastructure/adapter/input/rest/ProfileController.kt`
- `src/main/kotlin/com/ms/ticket/user/infrastructure/adapter/output/auth/KeycloakAuthAdapter.kt`
- `src/main/resources/openapi.yaml` - Contrato API
- `src/main/resources/db/migration/V1__Initial_User_Schema.sql`

**Pendientes:**
- [ ] Completar README del proyecto
- [ ] Agregar tests de integracion
- [ ] Implementar role management desde admin

---

### ms-ticket-management

**Responsabilidad:** Orquestador principal. Gestion de eventos, catalogo publico, flujo de compra, generacion de QR dinamico.

**Owner Tecnico:** Equipo Backend
**Owner Funcional:** Equipo de Producto / Operaciones

**Decisiones clave:**
- API Design First con OpenAPI
- Arquitectura hexagonal completa
- Orquesta pagos (ms-ticket-payment) y blockchain (ms-ticket-cripto)
- QR dinamico con HMAC-SHA256 (rota cada 30s)
- Imagenes en AWS S3
- Saga implicita para flujo de compra con compensacion (reembolso)

**Archivos clave:**
- `src/main/kotlin/com/ms/ticket/management/infrastructure/adapter/input/rest/CatalogController.kt`
- `src/main/kotlin/com/ms/ticket/management/infrastructure/adapter/input/rest/PurchaseFlowController.kt`
- `src/main/kotlin/com/ms/ticket/management/infrastructure/adapter/input/rest/AdminEventsController.kt`
- `src/main/kotlin/com/ms/ticket/management/infrastructure/adapter/output/payment/PaymentServiceAdapter.kt`
- `src/main/kotlin/com/ms/ticket/management/infrastructure/adapter/output/cripto/CriptoServiceAdapter.kt`
- `src/main/kotlin/com/ms/ticket/management/infrastructure/adapter/output/s3/S3ImageStorageAdapter.kt`
- `src/main/resources/openapi.yaml` - Contrato API
- `src/main/resources/db/migration/V1__V6__*.sql` - Migraciones

**Pendientes:**
- [ ] Separar Purchase & Order en contexto independiente (idealmente microservicio propio)
- [ ] Implementar circuit breaker para dependencias externas
- [ ] Agregar tests de integracion completos

---

### ms-ticket-payment

**Responsabilidad:** Procesamiento de pagos con Mercado Pago, consulta de estado, reembolsos.

**Owner Tecnico:** Equipo Backend
**Owner Funcional:** Equipo de Finanzas

**Decisiones clave:**
- Mercado Pago como unica pasarela (por ahora)
- API Design First con OpenAPI
- Arquitectura hexagonal
- Reembolso total (no parcial)

**Archivos clave:**
- `src/main/kotlin/com/ms/ticket/payment/infrastructure/adapter/input/rest/PaymentController.kt`
- `src/main/kotlin/com/ms/ticket/payment/infrastructure/adapter/output/mp/MercadoPagoAdapter.kt`
- `src/main/resources/openapi.yaml` - Contrato API
- `src/main/resources/db/migration/V1__create_payment_table.sql`

**Pendientes:**
- [ ] Completar README del proyecto
- [ ] Agregar tests de integracion
- [ ] Implementar webhook de Mercado Pago para notificaciones async
- [ ] Soporte para multiples pasarelas

---

### ms-ticket-cripto

**Responsabilidad:** Interaccion con Polygon: generacion de wallets, despliegue de contratos ERC-721, minteo de NFTs.

**Owner Tecnico:** Equipo Blockchain
**Owner Funcional:** Equipo de Producto

**Decisiones clave:**
- Polygon como blockchain (Layer 2 Ethereum)
- Web3j para interaccion con blockchain
- Un contrato por evento (ERC-721)
- Wallet factory para generacion de wallets
- Solidity contracts en `src/main/resources/solidity/`

**Archivos clave:**
- `src/main/kotlin/com/ms/ticket/cripto/infrastructure/adapter/input/rest/WalletController.kt`
- `src/main/kotlin/com/ms/ticket/cripto/infrastructure/adapter/input/rest/MintController.kt`
- `src/main/kotlin/com/ms/ticket/cripto/infrastructure/adapter/input/rest/ContractController.kt`
- `src/main/kotlin/com/ms/ticket/cripto/infrastructure/adapter/output/blockchain/PolygonWalletAdapter.kt`
- `src/main/kotlin/com/ms/ticket/cripto/infrastructure/adapter/output/blockchain/PolygonMintAdapter.kt`
- `src/main/kotlin/com/ms/ticket/cripto/infrastructure/adapter/output/blockchain/PolygonContractAdapter.kt`
- `src/main/resources/solidity/EventContract.sol`
- `src/main/resources/openapi.yaml` - Contrato API

**Pendientes:**
- [ ] Completar README del proyecto
- [ ] Agregar tests de integracion
- [ ] Implementar eventos async para minteo (actualmente sync)
- [ ] Agregar monitoreo de transacciones blockchain

---

### fr-ticket-admin

**Responsabilidad:** Panel de administracion para gestion de eventos, usuarios, validacion QR y dashboard.

**Owner Tecnico:** Equipo Frontend
**Owner Funcional:** Equipo de Operaciones

**Stack Tecnologico:**
- Next.js 15 + App Router
- Refine framework para CRUD admin
- shadcn/ui + Radix UI para componentes
- Tailwind CSS v4
- Docker para deployment

**Arquitectura:**
```
src/
├── app/                    # Next.js App Router
│   ├── page.tsx            # Pagina principal (dashboard)
│   ├── events/             # CRUD de eventos
│   ├── users/              # Gestion de usuarios
│   ├── login/              # Login
│   └── layout.tsx          # Layout principal
├── components/             # Componentes reutilizables
├── services/               # Servicios de API via Gateway
├── providers/              # Refine y Auth providers
└── utils/                  # Utilidades
```

**Funcionalidades Implementadas:**
- ✅ CRUD de eventos (crear, editar, publicar)
- ✅ Listado y gestion de usuarios
- ✅ Login con Keycloak
- ✅ Panel de administracion con Refine

**Archivos clave:**
- `src/app/page.tsx` - Pagina principal
- `src/app/events/` - CRUD de eventos
- `src/app/users/` - Gestion de usuarios
- `src/app/login/` - Login
- `next.config.mjs` - Configuracion Next.js
- `Dockerfile` - Containerizacion

**Pendientes:**
- [ ] Completar README del proyecto con documentacion detallada
- [ ] Completar funcionalidades de validacion QR
- [ ] Dashboard de estadisticas
- [ ] Gestion de imagenes de eventos (S3)
- [ ] Agregar tests unitarios y de integracion

---

### fr-ticket

**Responsabilidad:** Portal publico de venta de boletas para compradores finales.

**Owner Tecnico:** Equipo Frontend
**Owner Funcional:** Equipo de Producto

**Stack Tecnologico:**
- Next.js 15 + App Router
- React 19 + TypeScript
- Tailwind CSS v4
- React Hook Form + Zod (validacion)
- Axios (API client)
- FontAwesome (iconos)
- Mercado Pago SDK React
- QRCode.react (generacion de QR)
- Embla Carousel (carrusel de imagenes)

**Arquitectura:**
```
src/
├── app/                    # Next.js App Router
│   ├── page.tsx            # Home - Catalogo de eventos
│   ├── events/[id]/        # Detalle de evento
│   ├── login/              # Login de usuarios
│   ├── register/           # Registro de usuarios
│   ├── checkout/           # Checkout y pago
│   ├── my-tickets/         # Mis boletas (auth requerida)
│   ├── profile/            # Perfil de usuario
│   ├── layout.tsx          # Layout principal
│   └── providers.tsx       # Providers de contexto
├── components/             # Componentes reutilizables
│   ├── auth/               # LoginForm, RegisterForm
│   ├── events/             # EventCard, EventDetail
│   ├── checkout/           # CheckoutForm, SeatSelector
│   ├── tickets/            # TicketCard, QRDisplay
│   ├── profile/            # ProfileForm
│   ├── layout/             # Header, Footer, Navbar
│   └── ui/                 # Spinner, Alert, Button, etc.
├── services/               # Servicios de API
│   ├── api-client.ts       # Axios client con interceptors
│   ├── auth.service.ts     # Login, registro, session
│   ├── events.service.ts   # Catalogo, detalle evento
│   ├── purchase.service.ts # Checkout
│   ├── tickets.service.ts  # Mis boletas, QR
│   └── profile.service.ts  # Perfil de usuario
├── contexts/               # React contexts (auth, etc.)
├── hooks/                  # Custom hooks (useEvents, useAuth, etc.)
├── types/                  # TypeScript interfaces
└── utils/                  # Utilidades
```

**Funcionalidades Implementadas:**
- ✅ Catalogo publico de eventos (home page con grid)
- ✅ Detalle de evento con seleccion de ubicacion y cantidad
- ✅ Registro y login de usuarios
- ✅ Checkout con integracion Mercado Pago
- ✅ Perfil de usuario (ver y actualizar datos)
- ✅ "Mis Boletas" con visualizacion de tickets
- ✅ QR dinamico para validacion en puerta
- ✅ Proteccion de rutas autenticadas
- ✅ Integracion con Gateway via API client centralizado

**Archivos clave:**
- `src/app/page.tsx` - Home page con catalogo
- `src/app/events/` - Detalle de eventos
- `src/app/checkout/` - Flujo de checkout
- `src/app/my-tickets/` - Mis boletas
- `src/app/profile/` - Perfil de usuario
- `src/services/api-client.ts` - API client con interceptors
- `src/services/auth.service.ts` - Servicio de autenticacion
- `src/services/events.service.ts` - Servicio de eventos
- `src/services/purchase.service.ts` - Servicio de compra
- `src/services/tickets.service.ts` - Servicio de boletas
- `Dockerfile` - Containerizacion

**Variables de Entorno:**
| Variable | Default | Descripcion |
|----------|---------|-------------|
| `NEXT_PUBLIC_API_URL` | `http://localhost:8180` | URL del API Gateway |
| `NEXT_PUBLIC_MP_PUBLIC_KEY` | *(requerido)* | Public key de Mercado Pago |

**Pendientes:**
- [ ] Agregar tests unitarios y de integracion
- [ ] Mejorar manejo de errores y estados de loading
- [ ] Agregar paginacion en catalogo de eventos
- [ ] Implementar busqueda y filtros de eventos

---

## .gitignore del Workspace

El `.gitignore` en la raiz del workspace debe ignorar los sub-repositorios:

```gitignore
# Sub-repositorios (cada uno tiene su propio .git)
projects/**
```

Esto mantiene el repo de arquitectura limpio y permite que cada proyecto tenga su propio lifecycle, branching y versionado.

---

## Convenciones de Nomenclatura

| Tipo | Patron | Ejemplo |
|------|--------|---------|
| Gateway | `gateway-{domain}` | `gateway-ticket` |
| Microservicio | `ms-{domain}-{capability}` | `ms-ticket-user`, `ms-ticket-payment` |
| Frontend | `fr-{domain}[-{variant}]` | `fr-ticket`, `fr-ticket-admin` |
| Base de datos | `{domain}_{capability}` | `ticket_db`, `ms_ticket_user` |
| Branch principal | `main` | Todos los repos |

---

## Remote Repositories

| Proyecto | Remote | Hosting |
|----------|--------|---------|
| `gateway-ticket` | `https://gitlab.com/criptopass1-group/gateway-ticket` | GitLab |
| `ms-ticket-user` | `https://gitlab.com/criptopass1-group/ms-ticket-user` | GitLab |
| `ms-ticket-management` | *(por configurar)* | *(por definir)* |
| `ms-ticket-payment` | *(por configurar)* | *(por definir)* |
| `ms-ticket-cripto` | *(por configurar)* | *(por definir)* |
| `fr-ticket-admin` | `https://gitlab.com/criptopass1-group/fr-ticket-admin` | GitLab |
| `fr-ticket` | *(por configurar)* | *(por definir)* |

---

## Infraestructura Compartida

### Docker / Docker Compose

**Servicios compartidos necesarios:**

| Servicio | Puerto | Uso |
|----------|--------|-----|
| PostgreSQL | 5432 | Bases de datos de microservicios |
| Keycloak | 8080 | Identity Provider |
| (Opcional) PgAdmin | 5050 | Administracion de BD |

### Variables de Entorno Compartidas

| Variable | Servicios que la usan | Descripcion |
|----------|----------------------|-------------|
| `DB_HOST` | Todos los MS | Host de PostgreSQL |
| `DB_PORT` | Todos los MS | Puerto de PostgreSQL |
| `DB_USER` | Todos los MS | Usuario de PostgreSQL |
| `DB_PASSWORD` | Todos los MS | Password de PostgreSQL |
| `KEYCLOAK_URL` | Gateway, ms-ticket-user, ms-ticket-cripto | URL de Keycloak |
| `NEXT_PUBLIC_API_URL` | fr-ticket, fr-ticket-admin | URL del API Gateway |
| `NEXT_PUBLIC_MP_PUBLIC_KEY` | fr-ticket | Public key de Mercado Pago |

---

## CI/CD

**Estado:** No configurado en el workspace.

**Recomendacion:**
- Cada repositorio debe tener su propio pipeline CI/CD
- Pipeline minimo: build + test + lint
- Pipeline completo: build + test + lint + docker build + deploy
- GitLab CI recomendado (los repos ya estan en GitLab)
