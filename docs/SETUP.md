# JupyterHub Classroom - Detailed Setup Guide

This guide provides comprehensive instructions for setting up and configuring JupyterHub Classroom.

## Table of Contents

- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Configuration](#configuration)
- [Advanced Setup](#advanced-setup)
- [Troubleshooting](#troubleshooting)

## Prerequisites

### System Requirements

**Hardware:**
- **Minimum**: 4GB RAM, 2 CPU cores, 20GB disk space
- **Recommended**: 8GB+ RAM, 4+ CPU cores, 50GB+ disk space
- **Production**: Scale based on expected users (1GB RAM per concurrent user)

**Software:**
- Docker >= 28.3.2
- Docker Compose V2 (bundled with Docker Desktop)
- Git
- Bash shell (built-in on Linux/macOS, WSL2 on Windows)

### Platform-Specific Setup

#### macOS
```bash
# Install Docker Desktop
# Download from: https://www.docker.com/products/docker-desktop

# Verify installation
docker --version
docker compose version
```

#### Linux (Ubuntu/Debian)
```bash
# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Add user to docker group
sudo usermod -aG docker $USER
newgrp docker

# Verify installation
docker --version
docker compose version
```

#### Windows
```bash
# 1. Install WSL2
wsl --install

# 2. Install Docker Desktop for Windows
# Download from: https://www.docker.com/products/docker-desktop

# 3. Enable WSL2 integration in Docker Desktop settings

# 4. Verify in WSL2 terminal
docker --version
docker compose version
```

## Installation

### Step 1: Navigate to Directory

```bash
cd /path/to/ExCITE/JupyterHubClassroom
```

### Step 2: Configure Environment

```bash
# Copy environment template
cp .env.example .env

# Generate crypto key
CRYPT_KEY=$(openssl rand -hex 32)
echo "JUPYTERHUB_CRYPT_KEY=${CRYPT_KEY}" >> .env

# Edit configuration
nano .env  # or vim, code, etc.
```

**Required Changes:**
```bash
# Change default database password
POSTGRES_PASSWORD=YOUR_STRONG_PASSWORD_HERE

# Optional: Change admin username
JUPYTERHUB_ADMIN=your-admin-username
```

### Step 3: Run Automated Setup

```bash
./scripts/setup.sh
```

This script will:
1. Check prerequisites
2. Build Docker images (may take 10-15 minutes)
3. Start services
4. Display access information

### Step 4: Create Admin Account

1. Open http://localhost:8000
2. Click "Sign Up"
3. Create account with username matching `JUPYTERHUB_ADMIN` in `.env`
4. Complete registration

### Step 5: Verify Installation

```bash
# Check service status
docker compose ps

# Expected output:
# NAME              STATUS          PORTS
# jupyterhub-hub    Up (healthy)    0.0.0.0:8000->8000/tcp
# jupyterhub-db     Up (healthy)    5432/tcp

# View logs
docker compose logs -f hub
```

## Configuration

### User Management

#### Enable/Disable Self-Registration

Edit `jupyterhub_config.py`:
```python
# Allow anyone to sign up
c.NativeAuthenticator.open_signup = True

# Require admin approval (recommended for production)
c.NativeAuthenticator.open_signup = False
```

#### Password Requirements

```python
# Minimum password length
c.NativeAuthenticator.minimum_password_length = 8

# Check against common passwords
c.NativeAuthenticator.check_common_password = True

# Failed login attempts before lockout
c.NativeAuthenticator.allowed_failed_logins = 3

# Lockout duration (seconds)
c.NativeAuthenticator.seconds_before_next_try = 600
```

#### Create Additional Admins

```bash
# Interactive mode
./scripts/create-admin.sh

# Direct mode
./scripts/create-admin.sh instructor-name
```

### Resource Management

#### Per-User Limits

Edit `jupyterhub_config.py`:
```python
# Maximum resources per user
c.DockerSpawner.cpu_limit = 2.0        # 2 CPU cores
c.DockerSpawner.mem_limit = '2G'       # 2GB RAM

# Guaranteed minimum resources
c.DockerSpawner.cpu_guarantee = 0.5    # 0.5 CPU cores
c.DockerSpawner.mem_guarantee = '512M' # 512MB RAM
```

**Capacity Planning:**
- Each user consumes ~500MB-2GB RAM when active
- Calculate: `Total RAM / mem_limit = Max concurrent users`
- Example: 16GB server ÷ 2GB per user = 8 concurrent users

#### Idle Server Timeout

```python
# In jupyterhub_config.py, modify idle-culler service
'--timeout=3600'  # 1 hour (3600 seconds)

# Common values:
# - 1 hour: 3600
# - 2 hours: 7200
# - 30 minutes: 1800
# - 4 hours: 14400
```

### Network Configuration

#### Change Port

Edit `.env`:
```bash
JUPYTERHUB_PORT=8888  # Change from default 8000
```

Restart services:
```bash
docker compose down
docker compose up -d
```

#### Bind to Specific IP

Edit `jupyterhub_config.py`:
```python
# Bind to specific interface (advanced)
c.JupyterHub.hub_ip = '10.0.0.1'  # Replace with your IP
```

### Database Configuration

#### Increase Connection Pool

For high-traffic deployments, edit `jupyterhub_config.py`:
```python
c.JupyterHub.db_url = (
    f'postgresql+psycopg2://{postgres_user}:{postgres_password}@'
    f'{postgres_host}:5432/{postgres_db}'
    f'?pool_size=20&max_overflow=40'
)
```

#### Backup Database

```bash
# Manual backup
docker compose exec db pg_dump -U jupyterhub jupyterhub > backup.sql

# Restore backup
docker compose exec -T db psql -U jupyterhub jupyterhub < backup.sql
```

## Advanced Setup

### SSL/HTTPS Configuration

#### Option 1: Using Traefik (Recommended)

1. Install Traefik separately
2. Configure docker-compose.yml:

```yaml
services:
  hub:
    labels:
      - "traefik.enable=true"
      - "traefik.http.routers.jupyterhub.rule=Host(`jupyter.yourdomain.com`)"
      - "traefik.http.routers.jupyterhub.entrypoints=websecure"
      - "traefik.http.routers.jupyterhub.tls.certresolver=letsencrypt"
    networks:
      - traefik-network
      - jupyterhub-network

networks:
  traefik-network:
    external: true
```

#### Option 2: Using nginx

```nginx
server {
    listen 443 ssl;
    server_name jupyter.yourdomain.com;

    ssl_certificate /path/to/cert.pem;
    ssl_certificate_key /path/to/key.pem;

    location / {
        proxy_pass http://localhost:8000;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;

        # WebSocket support
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
    }
}
```

Update `jupyterhub_config.py`:
```python
c.JupyterHub.bind_url = 'http://0.0.0.0:8000'
c.JupyterHub.base_url = '/'
```

### Custom Notebook Image

#### Add Packages

Edit `Dockerfile.notebook`:
```dockerfile
# After existing pip install commands, add:
RUN pip install --no-cache-dir \
    your-package-1 \
    your-package-2 \
    your-package-3
```

#### Add System Packages

```dockerfile
USER root

RUN apt-get update && apt-get install -y \
    package-name \
    another-package \
    && rm -rf /var/lib/apt/lists/*

USER ${NB_UID}
```

#### Rebuild Image

```bash
docker build -f Dockerfile.notebook -t jupyterhub-notebook:latest .
docker compose restart hub
```

### External Database

To use an external PostgreSQL server, edit `.env`:
```bash
POSTGRES_HOST=your-database-server.com
POSTGRES_PORT=5432
POSTGRES_DB=jupyterhub
POSTGRES_USER=jupyterhub
POSTGRES_PASSWORD=your-password
```

Remove the `db` service from `docker-compose.yml`.

### Shared Storage

#### Add Shared Directory

Edit `docker-compose.yml`:
```yaml
services:
  hub:
    environment:
      DOCKER_VOLUME_MOUNTS: >-
        jupyterhub-user-{username}:/home/jovyan/work
        jupyterhub-shared:/home/jovyan/shared:ro
```

Edit `jupyterhub_config.py`:
```python
c.DockerSpawner.volumes = {
    'jupyterhub-user-{username}': '/home/jovyan/work',
    'jupyterhub-shared': {
        'bind': '/home/jovyan/shared',
        'mode': 'ro'  # Read-only
    }
}
```

Create shared volume:
```bash
docker volume create jupyterhub-shared
```

## Troubleshooting

### Services Won't Start

**Check Docker daemon:**
```bash
docker ps
# If error: Start Docker Desktop or run: sudo systemctl start docker
```

**Check port conflicts:**
```bash
# macOS/Linux
lsof -i :8000

# Kill conflicting process or change JUPYTERHUB_PORT in .env
```

**Check logs:**
```bash
docker compose logs hub
docker compose logs db
```

### Database Connection Errors

**Test database connectivity:**
```bash
docker compose exec hub pg_isready -h db -U jupyterhub
```

**Reset database:**
```bash
docker compose down
docker volume rm jupyterhub-postgres-data
docker compose up -d
```

### Image Build Failures

**Clear Docker cache:**
```bash
docker system prune -a
docker build --no-cache -f Dockerfile.notebook -t jupyterhub-notebook:latest .
```

**Check disk space:**
```bash
df -h
docker system df
```

### User Spawner Fails

**Check DockerSpawner logs:**
```bash
docker compose logs hub | grep -A 20 "Spawning server"
```

**Common fixes:**
- Ensure notebook image exists: `docker images | grep jupyterhub-notebook`
- Check resource availability: `docker stats`
- Verify network exists: `docker network ls | grep jupyterhub`

### Performance Issues

**Monitor resources:**
```bash
# System resources
top

# Docker resources
docker stats

# Disk usage
docker system df
```

**Optimization strategies:**
1. Reduce per-user resource limits
2. Decrease idle timeout
3. Increase host RAM
4. Use faster storage (SSD)
5. Limit concurrent spawns in `jupyterhub_config.py`:
   ```python
   c.JupyterHub.concurrent_spawn_limit = 5
   ```

### Backup and Restore

**Full backup:**
```bash
./scripts/backup-volumes.sh
```

**Manual restore:**
```bash
# Extract backup
tar xzf backups/jupyterhub-backup-TIMESTAMP.tar.gz
cd jupyterhub-backup-TIMESTAMP

# Restore database
docker compose exec -T db psql -U jupyterhub jupyterhub < database.sql

# Restore hub data
docker run --rm \
    -v jupyterhub-hub-data:/target \
    -v "$PWD":/backup \
    alpine \
    sh -c "cd /target && tar xzf /backup/hub-data.tar.gz"

# Restore user volumes
for user_archive in users/*.tar.gz; do
    username=$(basename "$user_archive" .tar.gz)
    docker volume create "jupyterhub-user-${username}"
    docker run --rm \
        -v "jupyterhub-user-${username}":/target \
        -v "$PWD/users":/backup \
        alpine \
        sh -c "cd /target && tar xzf /backup/${username}.tar.gz"
done
```

## Next Steps

- Review [INSTRUCTOR_GUIDE.md](INSTRUCTOR_GUIDE.md) for user management and nbgitpuller
- Share [STUDENT_GUIDE.md](STUDENT_GUIDE.md) with students
- Set up regular backups (cron job or scheduled task)
- Configure SSL/HTTPS for production use
- Implement monitoring and alerting
