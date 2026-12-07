-- osctrl-db.service: the role and database osctrl uses. osctrl-tls and osctrl-api log in over the
-- local socket as system user osctrl (peer), so the role has no password. Each is made only if missing.
SELECT 'CREATE ROLE osctrl LOGIN' WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'osctrl')\gexec
SELECT 'CREATE DATABASE osctrl OWNER osctrl' WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'osctrl')\gexec
