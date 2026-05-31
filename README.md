# Ticket Blockchain Portal - Workspace

Portal de venta de boletas en linea con tecnologia blockchain (Polygon) para la emision de tickets como NFTs.

## Arquitectura

El sistema sigue una arquitectura de microservicios con API Gateway, frontends separados y bounded contexts definidos segun DDD.

```
┌─────────────┐     ┌─────────────────────────────────────────────────────┐
│  Comprador  │───▶│                                                     │
└─────────────┘     │              Ticket Blockchain Portal               │
                    │         (Gateway + Microservicios + Frontends)      │
┌─────────────┐     │                                                     │
│Administrador│───▶│                                                     │
└─────────────┘     └──────────────────────┬──────────────────────────────┘
                                           │
                     ┌─────────────────────┼──────────────────────────────┐
                     │                     │                              │
               ┌─────▼─────┐        ┌──────▼──────┐        ┌──────────────▼──────────────┐
               │  Keycloak │        │Mercado Pago │        │     Polygon Network         │
               │  (Auth)   │        │   (Pagos)   │        │     (Blockchain/NFTs)       │
               └───────────┘        └─────────────┘        └─────────────────────────────┘
```

## Inicio Rapido con Docker

### 1. Configurar variables de entorno

```bash
cp .env.example .env
# Editar .env con los valores necesarios
```

### 2. Levantar toda la infraestructura

```bash
docker compose up --build -d
```

### 3. Acceder a los servicios

| Servicio | URL |
|----------|-----|
| Gateway | http://localhost:8180 |
| Keycloak | http://localhost:8080 |
| Portal Publico (Compradores) | http://localhost:3000 |
| Admin Frontend | http://localhost:3001 |

**Usuarios de prueba:**
- admin / Admin123! (ADMINISTRADOR)
- validador / Validador123! (VALIDADOR)
- comprador / Comprador123! (COMPRADOR)

Para mas detalles, ver [infra/docker/README.md](infra/docker/README.md).

## Documentacion de Arquitectura

Toda la documentacion enterprise se encuentra en `docs/architecture/`:

| Documento | Descripcion |
|-----------|-------------|
| [System Landscape](docs/architecture/system-landscape.md) | Modelo C4 (Nivel 1 y 2), actores, sistemas externos, contenedores |
| [Context Map](docs/architecture/context-map.md) | Bounded Contexts DDD, relaciones upstream/downstream, ACLs |
| [Integration Map](docs/architecture/integration-map.md) | APIs, contratos, protocolos, variables de entorno, migraciones |
| [Workspace Mapping](docs/architecture/workspace-mapping.md) | Mapeo de repositorios, owners, estado de cada proyecto |

## Proyectos

### Backend Services

| Proyecto | Stack | Puerto | Estado |
|----------|-------|--------|--------|
| [gateway-ticket](projects/gateway-ticket) | Spring Cloud Gateway + Kotlin | 8180 | ✅ Operativo |
| [ms-ticket-user](projects/ms-ticket-user) | Spring Boot + Kotlin + Keycloak | 8380 | ✅ Operativo |
| [ms-ticket-management](projects/ms-ticket-management) | Spring Boot + Kotlin + Flyway | 8280 | ✅ Operativo |
| [ms-ticket-payment](projects/ms-ticket-payment) | Spring Boot + Kotlin + MercadoPago | 8182 | ✅ Operativo |
| [ms-ticket-cripto](projects/ms-ticket-cripto) | Spring Boot + Kotlin + Web3j | 8183 | ✅ Operativo |

### Frontends

| Proyecto | Stack | Puerto | Estado |
|----------|-------|--------|--------|
| [fr-ticket-admin](projects/fr-ticket-admin) | Next.js + Refine + shadcn/ui | 3001 | ✅ Operativo |
| [fr-ticket](projects/fr-ticket) | Next.js 15 + React 19 + Tailwind CSS v4 | 3000 | ✅ Operativo |

## Stack Tecnologico

- **Backend:** Kotlin 2.2.x, Spring Boot 4.0.x, Java 21
- **Frontend:** Next.js 15, React 19, TypeScript, Tailwind CSS v4
- **Base de Datos:** PostgreSQL + Flyway migrations
- **Blockchain:** Polygon, Web3j, Solidity (ERC-721)
- **Identidad:** Keycloak (OAuth2/OIDC)
- **Pagos:** Mercado Pago SDK
- **Storage:** AWS S3
- **API:** OpenAPI Design First + SpringDoc Swagger

## Estructura del Workspace

```
ticket-worskpace/
├── docs/architecture/          # Documentacion enterprise
│   ├── system-landscape.md
│   ├── context-map.md
│   ├── integration-map.md
│   └── workspace-mapping.md
└── projects/                   # Sub-repositorios (cada uno con su propio .git)
    ├── gateway-ticket/
    ├── ms-ticket-user/
    ├── ms-ticket-management/
    ├── ms-ticket-payment/
    ├── ms-ticket-cripto/
    ├── fr-ticket-admin/
    └── fr-ticket/
```
