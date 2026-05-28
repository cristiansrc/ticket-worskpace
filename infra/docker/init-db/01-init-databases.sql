-- =============================================================================
-- Script de inicializacion de bases de datos para PostgreSQL
-- =============================================================================
-- Este script se ejecuta automaticamente cuando el contenedor PostgreSQL
-- se inicia por primera vez. Crea las bases de datos necesarias para cada
-- microservicio.
-- =============================================================================

-- Crear base de datos para ms-ticket-user
SELECT 'CREATE DATABASE ms_ticket_user' WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'ms_ticket_user')\gexec
GRANT ALL PRIVILEGES ON DATABASE ms_ticket_user TO postgres;

-- Crear base de datos para ms-ticket-management
SELECT 'CREATE DATABASE ms_ticket_management' WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'ms_ticket_management')\gexec
GRANT ALL PRIVILEGES ON DATABASE ms_ticket_management TO postgres;

-- Crear base de datos para ms-ticket-payment
SELECT 'CREATE DATABASE ms_ticket_payment' WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'ms_ticket_payment')\gexec
GRANT ALL PRIVILEGES ON DATABASE ms_ticket_payment TO postgres;

-- Crear base de datos para ms-ticket-cripto
SELECT 'CREATE DATABASE ms_ticket_cripto' WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'ms_ticket_cripto')\gexec
GRANT ALL PRIVILEGES ON DATABASE ms_ticket_cripto TO postgres;

-- Crear base de datos para Keycloak
SELECT 'CREATE DATABASE keycloak_db' WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'keycloak_db')\gexec
GRANT ALL PRIVILEGES ON DATABASE keycloak_db TO postgres;
