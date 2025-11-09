"""
JupyterHub Configuration for Classroom Deployment
==================================================

This configuration file sets up JupyterHub for educational use with:
- NativeAuthenticator for simple username/password authentication
- DockerSpawner for spawning single-user notebook servers
- PostgreSQL for persistent metadata storage
- Per-user volume management
- nbgitpuller integration (via notebook image)
"""

import os
import sys

# ================================================
# Network Configuration
# ================================================
c.JupyterHub.hub_ip = '0.0.0.0'
c.JupyterHub.hub_connect_ip = 'jupyterhub-hub'
c.JupyterHub.port = 8000

# Allow access from any origin (for reverse proxy compatibility)
c.JupyterHub.bind_url = 'http://0.0.0.0:8000'

# ================================================
# Database Configuration
# ================================================
# Use PostgreSQL for persistent metadata storage
postgres_db = os.environ.get('POSTGRES_DB', 'jupyterhub')
postgres_user = os.environ.get('POSTGRES_USER', 'jupyterhub')
postgres_password = os.environ.get('POSTGRES_PASSWORD', 'changeme')
postgres_host = os.environ.get('POSTGRES_HOST', 'db')

c.JupyterHub.db_url = f'postgresql://{postgres_user}:{postgres_password}@{postgres_host}:5432/{postgres_db}'

# ================================================
# Authentication Configuration
# ================================================
# Use NativeAuthenticator for simple username/password authentication
from nativeauthenticator import NativeAuthenticator

c.JupyterHub.authenticator_class = NativeAuthenticator

# Allow users to self-register
c.NativeAuthenticator.open_signup = True

# Require email during signup (optional, set to False if not needed)
c.NativeAuthenticator.ask_email_on_signup = True

# Password requirements
c.NativeAuthenticator.minimum_password_length = 8
c.NativeAuthenticator.check_common_password = True

# Allow all authorized users to login (don't restrict to allowed_users list)
# This means: if user is authorized in database (is_authorized=true), they can login
c.NativeAuthenticator.allow_all = True

# Allow usernames to contain alphanumeric characters, hyphens, and underscores
c.NativeAuthenticator.allowed_failed_logins = 3
c.NativeAuthenticator.seconds_before_next_try = 600  # 10 minutes lockout

# ================================================
# Admin Configuration
# ================================================
# Set admin users from environment variable
admin_user = os.environ.get('JUPYTERHUB_ADMIN', 'admin')
c.Authenticator.admin_users = {admin_user}

# Allow admins to access user notebooks
c.JupyterHub.admin_access = True

# ================================================
# Spawner Configuration
# ================================================
# Use DockerSpawner to launch single-user notebook servers
c.JupyterHub.spawner_class = 'dockerspawner.DockerSpawner'

# Docker image for single-user notebook servers
c.DockerSpawner.image = os.environ.get('DOCKER_NOTEBOOK_IMAGE', 'jupyterhub-notebook:latest')

# Connect containers to the JupyterHub network
c.DockerSpawner.network_name = os.environ.get('DOCKER_NETWORK_NAME', 'jupyterhub-network')

# Remove containers when users stop their server
c.DockerSpawner.remove = True

# ================================================
# Volume Configuration
# ================================================
# Notebook directory inside containers
notebook_dir = os.environ.get('DOCKER_NOTEBOOK_DIR', '/home/jovyan/work')
c.DockerSpawner.notebook_dir = notebook_dir

# Mount per-user persistent volume
c.DockerSpawner.volumes = {
    'jupyterhub-user-{username}': notebook_dir
}

# ================================================
# Resource Limits
# ================================================
# Limit CPU and memory per user (adjust based on your server capacity)
c.DockerSpawner.cpu_limit = 2.0  # 2 CPU cores max
c.DockerSpawner.mem_limit = '2G'  # 2GB RAM max

# Minimum guaranteed resources
c.DockerSpawner.cpu_guarantee = 0.5  # 0.5 CPU cores guaranteed
c.DockerSpawner.mem_guarantee = '512M'  # 512MB RAM guaranteed

# ================================================
# Server Lifecycle
# ================================================
# Idle timeout: shut down inactive servers after 1 hour
c.JupyterHub.services = [
    {
        'name': 'idle-culler',
        'admin': True,
        'command': [
            sys.executable,
            '-m', 'jupyterhub_idle_culler',
            '--timeout=3600'  # 1 hour in seconds
        ],
    }
]

# Server start timeout (for slow image pulls)
c.DockerSpawner.start_timeout = 300  # 5 minutes

# HTTP timeout
c.DockerSpawner.http_timeout = 120  # 2 minutes

# ================================================
# Security Configuration
# ================================================
# Cookie secret for encrypting browser cookies
c.JupyterHub.cookie_secret_file = '/data/jupyterhub_cookie_secret'

# Crypto key for encrypting auth state
if os.environ.get('JUPYTERHUB_CRYPT_KEY'):
    c.CryptKeeper.keys = [os.environ['JUPYTERHUB_CRYPT_KEY'].encode()]

# ================================================
# UI Configuration
# ================================================
# Custom logo (optional, uncomment and provide logo path)
# c.JupyterHub.logo_file = '/srv/jupyterhub/logo.png'

# Default URL for users after login
c.Spawner.default_url = '/lab'  # Launch JupyterLab by default

# ================================================
# Logging Configuration
# ================================================
# Log level
c.JupyterHub.log_level = 'INFO'
c.Spawner.debug = False

# Log to file (optional)
# c.JupyterHub.extra_log_file = '/data/jupyterhub.log'

# ================================================
# User Environment
# ================================================
# Environment variables passed to single-user servers
c.Spawner.environment = {
    'JUPYTER_ENABLE_LAB': 'yes',
    'COURSE_REPO_URL': os.environ.get('COURSE_REPO_URL', 'https://github.com/ultraub/InformaticsLessons.git'),
    'COURSE_REPO_BRANCH': os.environ.get('COURSE_REPO_BRANCH', 'main'),
    'COURSE_REPO_NAME': os.environ.get('COURSE_REPO_NAME', 'InformaticsLessons'),
}

# ================================================
# Health Check
# ================================================
# Enable health check endpoint
c.JupyterHub.health_check_interval = 60

# ================================================
# Shutdown Configuration
# ================================================
# Clean up servers on shutdown
c.JupyterHub.cleanup_servers = False  # Keep servers running across hub restarts

# ================================================
# Custom Configuration
# ================================================
# Allow named servers (users can have multiple notebook servers)
c.JupyterHub.allow_named_servers = False

# Concurrent spawn limit
c.JupyterHub.concurrent_spawn_limit = 10

# Active server limit per user
c.JupyterHub.active_server_limit = 1

print("="*50)
print("JupyterHub Configuration Loaded")
print(f"Database: PostgreSQL at {postgres_host}")
print(f"Docker Network: {c.DockerSpawner.network_name}")
print(f"Docker Image: {c.DockerSpawner.image}")
print(f"Admin User: {admin_user}")
print("="*50)
