# System Landscape - Ticket Blockchain Portal

## Overview

Portal de venta de boletas en linea con tecnologia blockchain (Polygon) para la emision de tickets como NFTs. El sistema permite a usuarios comprar boletas para eventos, donde cada boleta es un token unico en blockchain con QR dinamico para validacion en puerta.

---

## Modelo C4 - Nivel 1: System Context

### Usuarios

| Actor | Descripcion |
|-------|-------------|
| **Comprador** | Usuario final que navega eventos, compra boletas y recibe NFTs en su wallet. |
| **Administrador** | Gestiona eventos, ubicaciones, inventario de boletas y valida QRs en puerta. |
| **Validador** | Personal en puerta que escanea QRs para validar acceso al evento. |

### Sistemas Externos

| Sistema | Descripcion | Tipo |
|---------|-------------|------|
| **Keycloak** | Servidor de identidad y gestion de autenticacion (OAuth2/OIDC). | External SaaS |
| **Mercado Pago** | Pasarela de pago para procesamiento de transacciones fiat. | External SaaS |
| **Polygon Network** | Blockchain Layer 2 para despliegue de contratos y minteo de NFTs. | External Blockchain |
| **AWS S3** | Almacenamiento de imagenes de eventos y galerias. | External Cloud |

### Diagrama de Contexto

```
┌─────────────┐     ┌─────────────────────────────────────────────────────┐
│  Comprador  │────▶│                                                     │
└─────────────┘     │                                                     │
                    │              Ticket Blockchain Portal                │
┌─────────────┐     │                                                     │
│Administrador│────▶│         (Gateway + Microservicios + Frontends)      │
└─────────────┘     │                                                     │
                    │                                                     │
┌─────────────┐     └──────────────────────┬──────────────────────────────┘
│ Validador   │────────────────────────────┤
└─────────────┘                            │
                                           │
                    ┌──────────────────────┼──────────────────────────────┐
                    │                      │                              │
              ┌─────▼─────┐        ┌──────▼──────┐        ┌──────────────▼──────────────┐
              │  Keycloak  │        │Mercado Pago │        │     Polygon Network         │
              │  (Auth)    │        │  (Pagos)    │        │     (Blockchain/NFTs)       │
              └───────────┘        └─────────────┘        └─────────────────────────────┘
                                                          
              ┌──────────────┐
              │   AWS S3     │
              │  (Imagenes)  │
              └──────────────┘
```

---

## Modelo C4 - Nivel 2: Containers

### Contenedores del Sistema

```
┌─────────────────────────────────────────────────────────────────────────────────────────┐
│                        Ticket Blockchain Portal (System)                                │
│                                                                                         │
│  ┌──────────────────┐    ┌──────────────────────────────────────────────────────────┐  │
│  │   fr-ticket      │    │                    gateway-ticket                         │  │
│  │  (Portal Publico)│    │              (Spring Cloud Gateway)                       │  │
│  │   Next.js/React  │    │                    Puerto: 8180                           │  │
│  │   Puerto: 3000   │    │  OAuth2/JWT │ CORS │ Routing │ Rate Limiting             │  │
│  └────────┬─────────┘    └────────────────────────┬─────────────────────────────────┘  │
│           │                                        │                                     │
│  ┌────────▼─────────┐    ┌────────────────────────▼─────────────────────────────────┐  │
│  │ fr-ticket-admin  │    │               ms-ticket-user                              │  │
│  │  (Panel Admin)   │    │           (Spring Boot + Kotlin)                          │  │
│  │  Next.js/Refine  │    │              Puerto: 8380                                 │  │
│  │  Puerto: 3001    │    │  Auth │ Registro │ Perfil │ Gestion Usuarios             │  │
│  └────────┬─────────┘    └────────────────────────┬─────────────────────────────────┘  │
│           │                                        │                                     │
│           │    ┌───────────────────────────────────┼─────────────────────────────────┐  │
│           │    │                                   │                                  │  │
│           │    ┌─▼──────────────────┐  ┌──────────▼───────────────┐  ┌──────────────▼────────────┐│
│           │    │ms-ticket-management│  │    ms-ticket-payment     │  │     ms-ticket-cripto       ││
│           │    │ (Spring Boot+Kotlin)│  │  (Spring Boot + Kotlin)  │  │   (Spring Boot + Kotlin)   ││
│           │    │   Puerto: 8280      │  │     Puerto: 8182         │  │       Puerto: 8183         ││
│           │    │ Eventos │ Catalogo  │  │  Pagos │ MercadoPago     │  │  Wallets │ Contratos       ││
│           │    │ Compras │ QR        │  │  Reembolsos │ Estado     │  │  Minteo NFT │ Polygon      ││
│           │    └─────────┬───────────┘  └──────────┬───────────────┘  └──────────────┬─────────────┘│
│           │              │                          │                                  │             │
│           │    ┌─────────▼───────────┐  ┌──────────▼───────────────┐  ┌──────────────▼─────────────┐│
│           │    │  PostgreSQL         │  │     PostgreSQL           │  │      PostgreSQL            ││
│           │    │  (ticket_db)        │  │     (ticket_db)          │  │      (ticket_db)           ││
│           │    │  Eventos, Ordenes   │  │     Pagos                │  │      Wallets, Mints,       ││
│           │    │  Ubicaciones        │  │     Transacciones        │  │      Contratos             ││
│           │    └─────────────────────┘  └──────────────────────────┘  └────────────────────────────┘│
│           │                                                                                         │
│           │    ┌──────────────────────────────────────────────────────────────────────────────────┐ │
│           │    │  PostgreSQL (ms_ticket_user) - Usuarios y perfiles                               │ │
│           │    └──────────────────────────────────────────────────────────────────────────────────┘ │
│                                                                                                     │
└─────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

### Detalle de Contenedores

#### Frontends

| Contenedor | Tecnologia | Puerto | Descripcion | Estado |
|------------|------------|--------|-------------|--------|
| `fr-ticket` | Next.js + React + Tailwind | 3000 | Portal publico de venta de boletas. Catalogo, checkout, perfil de usuario, mis boletas. | ✅ Funcional |
| `fr-ticket-admin` | Next.js + Refine + shadcn/ui | 3001 | Panel de administracion. CRUD de eventos, gestion de usuarios, validacion QR, dashboard. | ✅ Funcional |

#### Backend Services

| Contenedor | Tecnologia | Puerto | Descripcion | Estado |
|------------|------------|--------|-------------|--------|
| `gateway-ticket` | Spring Cloud Gateway + Kotlin | 8180 | API Gateway. Routing, OAuth2 Resource Server, CORS, seguridad. | ✅ Funcional |
| `ms-ticket-user` | Spring Boot + Kotlin + Keycloak | 8380 | Gestion de usuarios: registro, login, perfil, provision Keycloak. | ✅ Funcional |
| `ms-ticket-management` | Spring Boot + Kotlin + Flyway | 8280 | Orquestador principal: eventos, catalogo, flujo de compra, QR dinamico. | ✅ Funcional |
| `ms-ticket-payment` | Spring Boot + Kotlin + MercadoPago SDK | 8182 | Procesamiento de pagos con Mercado Pago, reembolsos, estado de transacciones. | ✅ Funcional |
| `ms-ticket-cripto` | Spring Boot + Kotlin + Web3j + Solidity | 8183 | Blockchain: generacion de wallets, despliegue de contratos, minteo de NFTs en Polygon. | ✅ Funcional |

#### Bases de Datos

| Base de Datos | Motor | Owner | Datos |
|---------------|-------|-------|-------|
| `ms_ticket_management` | PostgreSQL | ms-ticket-management | Eventos, ubicaciones, ordenes, imagenes |
| `ticket_db` | PostgreSQL | ms-ticket-payment | Pagos, transacciones Mercado Pago |
| `ms_ticket_cripto` | PostgreSQL | ms-ticket-cripto | Wallets, contratos, minteos |
| `ms_ticket_user` | PostgreSQL | ms-ticket-user | Usuarios, perfiles, roles |

#### Servicios Externos

| Servicio | Protocolo | Uso |
|----------|-----------|-----|
| **Keycloak** | OAuth2/OIDC (HTTP) | Autenticacion, gestion de identidades, JWT |
| **Mercado Pago** | REST API (HTTPS) | Procesamiento de pagos, reembolsos |
| **Polygon Network** | JSON-RPC (HTTPS/WebSocket) | Deploy contratos, minteo NFT, consulta de transacciones |
| **AWS S3** | REST API (HTTPS) | Almacenamiento de imagenes de eventos |

---

## Ubiquitous Language

| Termino | Definicion |
|---------|------------|
| **Evento** | Actividad o espectaculo con fecha, lugar y boletas disponibles. |
| **Boleta/Ticket** | Entrada digital a un evento, representada como NFT en blockchain. |
| **Orden** | Registro de una compra iniciada por un usuario, incluye estado de pago y blockchain. |
| **Wallet** | Billetera digital del usuario en Polygon para almacenar NFTs de boletas. |
| **Minteo** | Proceso de crear un NFT en blockchain que representa una boleta. |
| **Contrato** | Smart contract ERC-721 desplegado en Polygon para un evento especifico. |
| **QR Dinamico** | Codigo QR con firma HMAC que rota cada 30 segundos para validacion en puerta. |
| **Ubicacion/Location** | Zona o seccion dentro de un evento con precio y capacidad definidos. |

---

## Decisiones Arquitectonicas Clave

| ID | Decision | Razon | Estado |
|----|----------|-------|--------|
| ADR-001 | API Gateway con Spring Cloud Gateway | Centralizar routing, auth y CORS para todos los microservicios | Aceptada |
| ADR-002 | Polygon como blockchain | Layer 2 de Ethereum con bajos costos de gas y compatibilidad EVM | Aceptada |
| ADR-003 | Mercado Pago como pasarela | Penetracion en mercado latinoamericano, SDK maduro | Aceptada |
| ADR-004 | Keycloak para identidad | Open source, OIDC estandar, gestion de realms y clientes | Aceptada |
| ADR-005 | API Design First con OpenAPI | Contrato como fuente de verdad, generacion automatica de interfaces | Aceptada |
| ADR-006 | Arquitectura Hexagonal por microservicio | Desacoplamiento de frameworks, testabilidad, boundaries claros | Aceptada |
| ADR-007 | QR dinamico con HMAC-SHA256 | Prevencion de fraude, rotacion cada 30s, validacion offline | Aceptada |
| ADR-008 | Un contrato inteligente por evento | Aislamiento, gestion independiente de supply por evento | Aceptada |

---

## Flujo Principal de Compra

```
Comprador → fr-ticket → gateway-ticket → ms-ticket-management
                                              │
                    ┌─────────────────────────┼─────────────────────────┐
                    ▼                         ▼                         ▼
              ms-ticket-user          ms-ticket-payment          ms-ticket-cripto
              (Auth/Perfil)           (Cobro MP)                 (Wallet + Mint NFT)
                                              │
                                              ▼
                                      Polygon Network (NFT minted)
```

1. **Explorar catalogo**: `GET /events` (publico, sin auth)
2. **Ver detalle evento**: `GET /events/{id}` (publico, sin auth)
3. **Autenticarse**: `POST /auth/login` → Keycloak → JWT
4. **Checkout**: `POST /purchase/checkout` → valida stock → cobra MP → genera wallet → mintea NFT → genera QR
5. **Ver mis boletas**: `GET /users/{id}/tickets` (auth requerida)
6. **Validar en puerta**: `GET /tickets/qr/{orderId}` → QR dinamico con HMAC

---

## Estado del Workspace

### Backend Services

| Proyecto | Estado | Completitud | Notas |
|----------|--------|-------------|-------|
| `gateway-ticket` | ✅ Operativo | 100% | Routing configurado para todos los microservicios (user, management, payment, cripto). OAuth2 Resource Server con Keycloak. |
| `ms-ticket-user` | ✅ Operativo | 90% | Auth, registro, perfil implementados. Integracion Keycloak funcional. Admin CRUD de usuarios con roles y estados. OpenAPI en `src/main/resources/openapi.yaml`. |
| `ms-ticket-management` | ✅ Operativo | 90% | Catalogo, eventos, checkout, QR implementados. Specs SDD en `docs/specs/`. OpenAPI en `src/main/resources/openapi.yaml`. |
| `ms-ticket-payment` | ✅ Operativo | 85% | Pagos, reembolsos, estado implementados. OpenAPI en `src/main/resources/openapi.yaml`. |
| `ms-ticket-cripto` | ✅ Operativo | 85% | Wallets, contratos, minteo implementados. OpenAPI en `src/main/resources/openapi.yaml` con referencias a `openapi/`. |

### Frontends

| Proyecto | Estado | Completitud | Notas |
|----------|--------|-------------|-------|
| `fr-ticket` | ✅ Operativo | 75% | Portal publico con Next.js 15. Catalogo, detalle evento, login, registro, checkout, perfil, mis boletas, QR dinamico. Specs en `docs/specs/`. |
| `fr-ticket-admin` | ✅ Operativo | 70% | Panel admin con Refine. CRUD eventos, usuarios. Specs en `docs/specs/`. README pendiente de actualizar. |
