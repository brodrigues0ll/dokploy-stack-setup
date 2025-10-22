# Dokploy Stack Setup

This repository contains a setup script (`dokploy-setup.sh`) to deploy a Dokploy stack using Docker Compose. The stack includes Dokploy, Traefik, PostgreSQL, and Redis, configured to work together for a complete deployment environment.

## Prerequisites

Before running the script, ensure you have the following installed:

- **Docker**: Required to run the containers.
- **Docker Compose**: Required to orchestrate the services.
- **Git**: To clone the repository.

## Setup Instructions

1. **Clone the Repository**  
   Clone this repository to your local machine:

   ```bash
   git clone https://github.com/brodrigues0ll/dokploy-stack-setup.git
   cd dokploy-stack
   ```

2. **Make the Script Executable**  
   Grant execute permissions to the `dokploy-setup.sh` script:

   ```bash
   chmod +x dokploy-setup.sh
   ```

3. **Run the Setup Script**  
   Execute the script to set up the Dokploy stack:
   ```bash
   ./dokploy-setup.sh
   ```

## What the Script Does

The `dokploy-setup.sh` script automates the following tasks:

1. **Creates Directory Structure**  
   Sets up the necessary directories under `./DATA/AppData/dokploy/` for PostgreSQL, Redis, Traefik, and Dokploy configurations.

2. **Sets Permissions**  
   Applies `777` permissions to the created directories for accessibility.

3. **Generates Configuration Files**

   - Creates a `docker-compose.yml` file defining services for PostgreSQL, Redis, Traefik, and Dokploy.
   - Creates a `traefik.yml` file for Traefik configuration.
   - Creates a `config.yml` file for Traefik's dynamic routing to Dokploy.

4. **Deploys the Stack**  
   Uses `docker-compose up -d` to start all services in detached mode.

5. **Exposes the Application**  
   Once the stack is running, Dokploy is accessible at `http://localhost:4080`.

## Accessing the Application

After running the script, access the Dokploy dashboard at:

```
http://localhost:4080
```

## Services

- **PostgreSQL**: Database service for Dokploy (uses Postgres 16).
- **Redis**: In-memory data store for caching (uses Redis 7).
- **Traefik**: Reverse proxy and load balancer (uses Traefik v3.5.0).
- **Dokploy**: Main application service for deployment management.

## Configuration Details

- **Docker Compose**: Defines a bridge network (`dokploy-network`) for inter-service communication.
- **Traefik**: Configured to handle HTTP (port 80) and HTTPS (port 443) traffic, with a dashboard enabled.
- **Volumes**: Persistent storage for PostgreSQL, Redis, and configuration files is mapped to `./DATA/AppData/dokploy/`.
- **Environment Variables**:
  - PostgreSQL: Uses `dokploy` as the user and database, with a predefined password.
  - Redis: Uses the default port `6379`.
  - Dokploy: Connects to PostgreSQL and Redis via environment variables and exposes port `3000` (mapped to `4080` on the host).

## Notes

- Ensure ports `80`, `443`, and `4080` are not in use before running the script.
- The script uses a hardcoded PostgreSQL password (`amukds4wi9001583845717ad2`). For production, replace it with a secure password.
- Traefik's dashboard is enabled but not exposed by default. Modify the configuration if you need to access it.

## Troubleshooting

- **Port Conflicts**: If ports `80`, `443`, or `4080` are in use, stop conflicting services or modify the port mappings in `docker-compose.yml`.
- **Permission Issues**: Ensure the user running the script has permissions to access `/var/run/docker.sock` and the created directories.
- **Service Failures**: Check container logs using `docker-compose logs` to diagnose issues.

## Stopping the Stack

To stop the stack, run:

```bash
docker-compose down
```

To remove volumes and clean up:

```bash
docker-compose down -v
```

## Contributing

Feel free to submit issues or pull requests to improve this setup script or documentation.
