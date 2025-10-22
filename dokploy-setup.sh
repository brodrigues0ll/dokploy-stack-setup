#!/bin/bash
set -e

echo "🚀 Iniciando configuração da stack Dokploy..."

# Diretório base
BASE_DIR="./DATA/AppData/dokploy"

echo "📂 Criando estrutura de diretórios..."
mkdir -p $BASE_DIR/{postgres,redis,config,docker-config,traefik/dynamic}

echo "⚡ Ajustando permissões..."
chmod -R 777 $BASE_DIR

# Criar docker-compose.yml
echo "📄 Criando docker-compose.yml..."
cat > docker-compose.yml <<EOL
version: "3.8"

services:
  postgres:
    image: postgres:16
    container_name: dokploy-postgres
    restart: always
    environment:
      POSTGRES_USER: dokploy
      POSTGRES_PASSWORD: amukds4wi9001583845717ad2
      POSTGRES_DB: dokploy
    volumes:
      - ./DATA/AppData/dokploy/postgres:/var/lib/postgresql/data
    networks:
      - dokploy-network

  redis:
    image: redis:7
    container_name: dokploy-redis
    restart: always
    volumes:
      - ./DATA/AppData/dokploy/redis:/data
    networks:
      - dokploy-network

  traefik:
    image: traefik:v3.5.0
    container_name: dokploy-traefik
    restart: always
    command:
      - "--providers.file.directory=/etc/traefik/dynamic"
      - "--providers.file.watch=true"
      - "--entrypoints.web.address=:80"
      - "--entrypoints.websecure.address=:443"
      - "--api.dashboard=true"
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
      - ./DATA/AppData/dokploy/traefik/traefik.yml:/etc/traefik/traefik.yml
      - ./DATA/AppData/dokploy/traefik/dynamic:/etc/traefik/dynamic
    networks:
      - dokploy-network

  dokploy:
    image: dokploy/dokploy:latest
    container_name: dokploy
    restart: always
    depends_on:
      - postgres
      - redis
      - traefik
    environment:
      DATABASE_URL: postgres://dokploy:amukds4wi9001583845717ad2@postgres:5432/dokploy
      REDIS_URL: redis://redis:6379
      PORT: 3000
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
      - ./DATA/AppData/dokploy/config:/etc/dokploy
      - ./DATA/AppData/dokploy/docker-config:/root/.docker
    ports:
      - "4080:3000"
    networks:
      - dokploy-network

networks:
  dokploy-network:
    driver: bridge
EOL

# Criar traefik.yml
echo "📄 Criando traefik.yml..."
cat > $BASE_DIR/traefik/traefik.yml <<EOL
api:
  dashboard: true

log:
  level: INFO

entryPoints:
  web:
    address: ":80"
  websecure:
    address: ":443"

providers:
  docker: {}
  file:
    directory: /etc/traefik/dynamic
    watch: true
EOL

# Criar dynamic config.yml
echo "📄 Criando dynamic config.yml..."
cat > $BASE_DIR/traefik/dynamic/config.yml <<EOL
http:
  routers:
    dokploy:
      rule: "Host(\`localhost\`)"
      service: dokploy
      entryPoints:
        - web

  services:
    dokploy:
      loadBalancer:
        servers:
          - url: "http://dokploy:3000"
EOL

# Subir stack
echo "🚀 Subindo a stack com docker-compose..."
docker-compose up -d

echo "✅ Stack Dokploy configurada e em execução!"
echo "Acesse: http://localhost:4080"
