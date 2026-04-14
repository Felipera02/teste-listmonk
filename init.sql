-- Script de inicialização do Postgres para o Listmonk
-- A senha é passada em tempo de execução — nunca fica gravada neste arquivo.
--
-- Como rodar (PowerShell, dentro da pasta do projeto):
--
--   $env:PGPASSWORD = "senha_do_postgres_superuser"
--   psql -h 127.0.0.1 -U postgres -v db_password="SENHA_PARA_O_LISTMONK" -f init.sql
--
-- O script é idempotente: pode ser rodado mais de uma vez sem erros.
--
-- APÓS rodar pela primeira vez, adicione a linha abaixo no pg_hba.conf
-- (C:\Program Files\PostgreSQL\18\data\pg_hba.conf):
--
--   host    listmonk    listmonk    172.16.0.0/12   scram-sha-256
--
-- Depois recarregue: SELECT pg_reload_conf();

\set ON_ERROR_STOP off
CREATE USER listmonk WITH PASSWORD :'db_password';
\set ON_ERROR_STOP on

-- Garante a senha mesmo se o usuário já existia
ALTER USER listmonk WITH PASSWORD :'db_password';

\set ON_ERROR_STOP off
CREATE DATABASE listmonk OWNER listmonk ENCODING 'UTF8' TEMPLATE template0;
\set ON_ERROR_STOP on

GRANT ALL PRIVILEGES ON DATABASE listmonk TO listmonk;

\connect listmonk

GRANT ALL ON SCHEMA public TO listmonk;
