# Infraestructura Docker - Ticket Blockchain Portal

Este directorio contiene toda la infraestructura Docker necesaria para ejecutar el ecosistema completo del Ticket Blockchain Portal en desarrollo local.

## Estructura

```
infra/
└── docker/
    ├── Dockerfile.spring-boot          # Dockerfile generico para servicios Spring Boot
    ├── init-db/                        # Scripts de inicializacion de PostgreSQL
    │   └── 01-init-databases.sql       # Creacion de bases de datos
    └── keycloak/
        └── realms/
            └── ticket-realm.json       # Export del realm Ticket para Keycloak
```

## Requisitos

- Docker >= 20.10
- Docker Compose >= 2.0
- 4GB+ de RAM disponible
- Java 21 (solo para desarrollo local sin Docker)

## Servicios

| Servicio | Contenedor | Puerto Externo | Descripcion |
|----------|------------|----------------|-------------|
| PostgreSQL | `ticket-postgres` | 5432 | Base de datos compartida |
| Keycloak | `ticket-keycloak` | 8080 | Identity Provider (OAuth2/OIDC) |
| Gateway | `ticket-gateway` | 8180 | API Gateway (Spring Cloud Gateway) |
| ms-ticket-user | `ticket-ms-user` | 8380 | Gestion de usuarios y autenticacion |
| ms-ticket-management | `ticket-ms-management` | 8280 | Eventos, catalogo, compras, QR |
| ms-ticket-payment | `ticket-ms-payment` | 8182 | Procesamiento de pagos (Mercado Pago) |
| ms-ticket-cripto | `ticket-ms-cripto` | 8183 | Blockchain (Polygon, NFTs) |
| fr-ticket-admin | `ticket-fr-admin` | 3001 | Panel de administracion (Next.js) |

## Bases de Datos

| Base de Datos | Owner | Datos |
|---------------|-------|-------|
| `ms_ticket_user` | ms-ticket-user | Usuarios, perfiles, roles |
| `ticket_db` | ms-ticket-management, ms-ticket-payment, ms-ticket-cripto | Eventos, ordenes, pagos, wallets, contratos, minteos |
| `keycloak_db` | Keycloak | Identidades, sesiones, clientes |

## Inicio Rapido

### 1. Configurar variables de entorno

```bash
# Copiar el archivo de ejemplo
cp .env.example .env

# Editar con los valores necesarios (especialmente secrets)
nano .env
```

### 2. Construir y levantar todos los servicios

```bash
# Construir imagenes y levantar servicios
docker compose up --build -d

# Ver logs en tiempo real
docker compose logs -f
```

### 3. Verificar servicios

```bash
# Ver estado de todos los contenedores
docker compose ps

# Verificar health checks
docker compose ps --format "table {{.Name}}\t{{.Status}}"
```

### 4. Acceder a los servicios

| Servicio | URL | Credenciales |
|----------|-----|--------------|
| Keycloak Admin Console | http://localhost:8080 | admin / admin |
| Gateway Swagger | http://localhost:8180/v1/ms-ticket-user/swagger-ui.html | - |
| User Service Swagger | http://localhost:8380/v1/ms-ticket-user/swagger-ui.html | - |
| Management Swagger | http://localhost:8280/v1/ms-ticket-management/swagger-ui.html | - |
| Payment Swagger | http://localhost:8182/v1/ms-ticket-payment/swagger-ui.html | - |
| Cripto Swagger | http://localhost:8183/v1/ms-ticket-cripto/swagger-ui.html | - |
| Admin Frontend | http://localhost:3001 | - |

## Usuarios de Prueba (Keycloak)

El realm Ticket viene preconfigurado con los siguientes usuarios:

| Username | Password | Rol | Email |
|----------|----------|-----|-------|
| `admin` | `Admin123!` | ADMINISTRADOR | admin@ticketblockchain.com |
| `validador` | `Validador123!` | VALIDADOR | validador@ticketblockchain.com |
| `comprador` | `Comprador123!` | COMPRADOR | comprador@ticketblockchain.com |

## Comandos Utiles

### Detener servicios

```bash
# Detener todos los servicios
docker compose down

# Detener y eliminar volumenes (¡cuidado! se pierden los datos)
docker compose down -v
```

### Reconstruir un servicio especifico

```bash
# Reconstruir solo el gateway
docker compose up --build -d gateway-ticket

# Reconstruir solo un microservicio
docker compose up --build -d ms-ticket-user
```

### Ver logs

```bash
# Logs de todos los servicios
docker compose logs -f

# Logs de un servicio especifico
docker compose logs -f gateway-ticket

# Ultimas 100 lineas
docker compose logs --tail=100 gateway-ticket
```

### Ejecutar comandos dentro de contenedores

```bash
# Acceder a la base de datos
docker exec -it ticket-postgres psql -U postgres

# Acceder a un microservicio
docker exec -it ticket-ms-user sh

# Ver variables de entorno de un contenedor
docker exec ticket-gateway env
```

### Limpiar todo

```bash
# Detener servicios y eliminar imagenes
docker compose down --rmi local

# Eliminar volumenes
docker compose down -v

# Eliminar red
docker network rm ticket-network
```

## Keycloak - Configuracion

### Realm Ticket

El realm `Ticket` se importa automaticamente al iniciar Keycloak. Incluye:

- **Clientes configurados:**
  - `gateway-client` (confidential) - Para validacion de JWT en el Gateway
  - `fr-ticket-admin` (public) - Para el frontend de administracion
  - `fr-ticket` (public) - Para el frontend publico

- **Roles de Realm:**
  - `COMPRADOR` - Rol por defecto para compradores
  - `ADMINISTRADOR` - Rol para administradores del sistema
  - `VALIDADOR` - Rol para validadores en puerta

- **Protocol Mappers:**
  - `roles` - Mapea roles de realm al claim `roles` en el JWT
  - `local_user_id` - Mapea atributo de usuario al claim `local_user_id`
  - `email` - Mapea email al claim `email`
  - `preferred_username` - Mapea username al claim `preferred_username`

### Actualizar configuracion de Keycloak

Para actualizar la configuracion del realm:

1. Exportar el realm desde la consola de Keycloak:
   ```
   http://localhost:8080/admin/master/console/#/Ticket/realm-settings/export
   ```

2. Reemplazar el archivo `infra/docker/keycloak/realms/ticket-realm.json`

3. Reiniciar Keycloak:
   ```bash
   docker compose restart keycloak
   ```

## Troubleshooting

### Los servicios no se conectan entre si

Verificar que todos los servicios esten en la misma red Docker:

```bash
docker network inspect ticket-network
```

### Keycloak no importa el realm

Verificar que el archivo `ticket-realm.json` sea JSON valido:

```bash
cat infra/docker/keycloak/realms/ticket-realm.json | jq .
```

### Error de conexion a PostgreSQL

Verificar que las bases de datos se hayan creado:

```bash
docker exec -it ticket-postgres psql -U postgres -l
```

### Los microservicios no se conectan a Keycloak

Verificar que la URL de Keycloak sea accesible desde los contenedores:

```bash
docker exec ticket-gateway wget -qO- http://keycloak:8080/realms/Ticket/.well-known/openid-configuration
```

### Puerto en uso

Si un puerto ya esta en uso, cambiarlo en el archivo `.env`:

```bash
# Ejemplo: cambiar puerto externo del gateway
GATEWAY_EXTERNAL_PORT=9180
```

## Desarrollo sin Docker

Para desarrollo local sin Docker, cada servicio puede ejecutarse individualmente:

```bash
# PostgreSQL
docker run -d --name postgres -e POSTGRES_PASSWORD=postgres -p 5432:5432 postgres:16-alpine

# Keycloak
docker run -d --name keycloak -e KEYCLOAK_ADMIN=admin -e KEYCLOAK_ADMIN_PASSWORD=admin -p 8080:8080 quay.io/keycloak/keycloak:24.0 start-dev

# Luego ejecutar cada microservicio con Gradle
cd projects/gateway-ticket && ./gradlew bootRun
cd projects/ms-ticket-user && ./gradlew bootRun
# etc...
```

## Produccion

Esta configuracion es **solo para desarrollo**. Para produccion:

1. Usar imagenes optimizadas (multi-stage builds con JRE slim)
2. Configurar HTTPS para Keycloak y Gateway
3. Usar secrets management (Vault, AWS Secrets Manager)
4. Configurar health checks y readiness probes
5. Usar orchestration (Kubernetes, ECS, etc.)
6. Configurar backups de PostgreSQL
7. Habilitar metrics y logging centralizado
