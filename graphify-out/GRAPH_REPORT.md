# Graph Report - ticket-worskpace  (2026-05-31)

## Corpus Check
- 8 files · ~11,072 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 220 nodes · 213 edges · 13 communities
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `9d35a037`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- [[_COMMUNITY_Community 0|Community 0]]
- [[_COMMUNITY_Community 1|Community 1]]
- [[_COMMUNITY_Community 2|Community 2]]
- [[_COMMUNITY_Community 3|Community 3]]
- [[_COMMUNITY_Community 4|Community 4]]
- [[_COMMUNITY_Community 5|Community 5]]
- [[_COMMUNITY_Community 6|Community 6]]
- [[_COMMUNITY_Community 7|Community 7]]
- [[_COMMUNITY_Community 8|Community 8]]
- [[_COMMUNITY_Community 9|Community 9]]
- [[_COMMUNITY_Community 10|Community 10]]
- [[_COMMUNITY_Community 11|Community 11]]
- [[_COMMUNITY_Community 12|Community 12]]

## God Nodes (most connected - your core abstractions)
1. `Infraestructura Docker - Ticket Blockchain Portal` - 12 edges
2. `Integration Map - Ticket Blockchain Portal` - 11 edges
3. `Workspace Mapping - Ticket Blockchain Portal` - 9 edges
4. `Context Map - Ticket Blockchain Portal` - 8 edges
5. `Bounded Contexts` - 8 edges
6. `System Landscape - Ticket Blockchain Portal` - 8 edges
7. `Detalle por Proyecto` - 8 edges
8. `Ticket Blockchain Portal - Workspace` - 7 edges
9. `Detalle de Relaciones` - 7 edges
10. `Integraciones Service-to-Service` - 7 edges

## Surprising Connections (you probably didn't know these)
- None detected - all connections are within the same source files.

## Import Cycles
- None detected.

## Communities (13 total, 0 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.04
Nodes (47): accessCodeLifespan, accessCodeLifespanLogin, accessCodeLifespanUserAction, accessTokenLifespan, accessTokenLifespanForImplicitFlow, actionTokenGeneratedByAdminLifespan, actionTokenGeneratedByUserLifespan, bruteForceProtected (+39 more)

### Community 1 - "Community 1"
Cohesion: 0.06
Nodes (30): 1. ms-ticket-management → ms-ticket-payment, 2. ms-ticket-management → ms-ticket-cripto, 3. ms-ticket-management → AWS S3, 4. ms-ticket-user → Keycloak, 5. ms-ticket-payment → Mercado Pago, 6. ms-ticket-cripto → Polygon Network, Circuit Breaker, Configuracion Actual (`gateway-ticket/RouteConfig.kt`) (+22 more)

### Community 2 - "Community 2"
Cohesion: 0.09
Nodes (22): 1. Configurar variables de entorno, 2. Construir y levantar todos los servicios, 3. Verificar servicios, 4. Acceder a los servicios, Actualizar configuracion de Keycloak, Bases de Datos, Comandos Utiles, Desarrollo sin Docker (+14 more)

### Community 3 - "Community 3"
Cohesion: 0.10
Nodes (20): 1. Identity & Access Context, 1. PaymentServiceAdapter (en ms-ticket-management), 2. CriptoServiceAdapter (en ms-ticket-management), 2. Event & Catalog Context, 3. KeycloakAuthAdapter (en ms-ticket-user), 3. Purchase & Order Context, 4. Payment Context, 5. Blockchain Context (+12 more)

### Community 4 - "Community 4"
Cohesion: 0.10
Nodes (20): Backend Services, CI/CD, Convenciones de Nomenclatura, Detalle por Proyecto, Docker / Docker Compose, fr-ticket, fr-ticket-admin, Frontends (+12 more)

### Community 5 - "Community 5"
Cohesion: 0.10
Nodes (19): Backend Services, Backend Services, Bases de Datos, Contenedores del Sistema, Decisiones Arquitectonicas Clave, Detalle de Contenedores, Diagrama de Contexto, Estado del Workspace (+11 more)

### Community 6 - "Community 6"
Cohesion: 0.12
Nodes (17): 1. ms-ticket-user (Puerto: 8380), 2. ms-ticket-management (Puerto: 8280), 3. ms-ticket-payment (Puerto: 8182), 4. ms-ticket-cripto (Puerto: 8183), API Contracts, Endpoints, Endpoints, Endpoints de Administracion (+9 more)

### Community 7 - "Community 7"
Cohesion: 0.15
Nodes (12): 1. Configurar variables de entorno, 2. Levantar toda la infraestructura, 3. Acceder a los servicios, Arquitectura, Backend Services, Documentacion de Arquitectura, Estructura del Workspace, Frontends (+4 more)

### Community 8 - "Community 8"
Cohesion: 0.29
Nodes (7): 1. Gateway → Identity & Access (Conformist), 2. Gateway → Todos los Microservicios (Open Host Service), 3. Purchase & Order → Payment (Customer-Supplier), 4. Purchase & Order → Blockchain (Customer-Supplier), 5. Event & Catalog → Blockchain (Customer-Supplier), 6. Frontends → Gateway (Conformist), Detalle de Relaciones

### Community 9 - "Community 9"
Cohesion: 0.33
Nodes (6): 1. Gateway → ms-ticket-payment, 2. Gateway → ms-ticket-cripto, 3. Gateway Security → ms-ticket-payment y ms-ticket-cripto, 4. fr-ticket → Gateway, 5. fr-ticket-admin → Gateway, Pending Integrations

### Community 10 - "Community 10"
Cohesion: 0.33
Nodes (6): Error de conexion a PostgreSQL, Keycloak no importa el realm, Los microservicios no se conectan a Keycloak, Los servicios no se conectan entre si, Puerto en uso, Troubleshooting

### Community 11 - "Community 11"
Cohesion: 0.50
Nodes (4): Health Checks, Logging, Metrics, Observabilidad

### Community 12 - "Community 12"
Cohesion: 0.67
Nodes (3): defaultRole, description, name

## Knowledge Gaps
- **174 isolated node(s):** `id`, `realm`, `displayName`, `displayNameHtml`, `enabled` (+169 more)
  These have ≤1 connection - possible missing edges or undocumented components.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Integration Map - Ticket Blockchain Portal` connect `Community 1` to `Community 9`, `Community 11`, `Community 6`?**
  _High betweenness centrality (0.058) - this node is a cross-community bridge._
- **Why does `API Contracts` connect `Community 6` to `Community 1`?**
  _High betweenness centrality (0.031) - this node is a cross-community bridge._
- **Why does `Infraestructura Docker - Ticket Blockchain Portal` connect `Community 2` to `Community 10`?**
  _High betweenness centrality (0.014) - this node is a cross-community bridge._
- **What connects `id`, `realm`, `displayName` to the rest of the system?**
  _174 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.041666666666666664 - nodes in this community are weakly interconnected._
- **Should `Community 1` be split into smaller, more focused modules?**
  _Cohesion score 0.06451612903225806 - nodes in this community are weakly interconnected._
- **Should `Community 2` be split into smaller, more focused modules?**
  _Cohesion score 0.08695652173913043 - nodes in this community are weakly interconnected._