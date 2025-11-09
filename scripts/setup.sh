#!/usr/bin/env bash
# ================================================
# JupyterHub Classroom Setup Script
# ================================================
# Initial deployment script for JupyterHub Classroom

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ================================================
# Helper Functions
# ================================================
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# ================================================
# Prerequisites Check
# ================================================
check_prerequisites() {
    log_info "Checking prerequisites..."

    # Check Docker
    if ! command -v docker &> /dev/null; then
        log_error "Docker is not installed. Please install Docker first."
        exit 1
    fi
    log_success "Docker found: $(docker --version)"

    # Check Docker Compose
    if ! docker compose version &> /dev/null; then
        log_error "Docker Compose V2 is not installed. Please upgrade Docker."
        exit 1
    fi
    log_success "Docker Compose found: $(docker compose version)"

    # Check if Docker daemon is running
    if ! docker ps &> /dev/null; then
        log_error "Docker daemon is not running. Please start Docker."
        exit 1
    fi
    log_success "Docker daemon is running"
}

# ================================================
# Environment Setup
# ================================================
setup_environment() {
    log_info "Setting up environment variables..."

    if [ ! -f .env ]; then
        log_warning ".env file not found. Creating from .env.example..."
        cp .env.example .env

        # Generate random crypto key
        log_info "Generating JUPYTERHUB_CRYPT_KEY..."
        CRYPT_KEY=$(openssl rand -hex 32)

        # Update .env file with generated key (macOS compatible)
        if [[ "$OSTYPE" == "darwin"* ]]; then
            sed -i '' "s/JUPYTERHUB_CRYPT_KEY=.*/JUPYTERHUB_CRYPT_KEY=${CRYPT_KEY}/" .env
        else
            sed -i "s/JUPYTERHUB_CRYPT_KEY=.*/JUPYTERHUB_CRYPT_KEY=${CRYPT_KEY}/" .env
        fi

        log_warning "⚠️  IMPORTANT: Please edit .env and set a strong POSTGRES_PASSWORD!"
        log_warning "⚠️  Current password is 'changeme' which is NOT secure for production."
        read -p "Press Enter to continue after updating .env, or Ctrl+C to exit..."
    else
        log_success ".env file already exists"
    fi
}

# ================================================
# Build Images
# ================================================
build_images() {
    log_info "Building Docker images..."

    # Build notebook image
    log_info "Building notebook image (this may take several minutes)..."
    docker build -f Dockerfile.notebook -t jupyterhub-notebook:latest .
    log_success "Notebook image built successfully"

    # Build hub image
    log_info "Building hub image..."
    docker build -f Dockerfile.jupyterhub -t jupyterhub-hub:latest .
    log_success "Hub image built successfully"
}

# ================================================
# Start Services
# ================================================
start_services() {
    log_info "Starting JupyterHub services..."

    docker compose up -d

    log_success "Services started successfully"
    log_info "Waiting for services to become healthy..."

    # Wait for services to be healthy
    sleep 10

    # Check if hub is responding
    for i in {1..30}; do
        if docker compose exec -T hub curl -f http://localhost:8000/hub/health &> /dev/null; then
            log_success "JupyterHub is healthy and responding"
            return 0
        fi
        echo -n "."
        sleep 2
    done

    log_warning "JupyterHub health check timed out. Check logs with: docker compose logs hub"
}

# ================================================
# Display Info
# ================================================
display_info() {
    echo ""
    echo "================================================"
    echo -e "${GREEN}JupyterHub Classroom Setup Complete!${NC}"
    echo "================================================"
    echo ""
    echo "📍 Access JupyterHub at: http://localhost:8000"
    echo ""
    echo "👤 Admin Account:"
    echo "   - Username: admin"
    echo "   - You need to sign up via the web interface"
    echo ""
    echo "📚 Next Steps:"
    echo "   1. Open http://localhost:8000 in your browser"
    echo "   2. Click 'Sign Up' to create the admin account"
    echo "   3. As admin, approve user registrations via the admin panel"
    echo "   4. Read docs/INSTRUCTOR_GUIDE.md for creating nbgitpuller links"
    echo ""
    echo "🛠️  Useful Commands:"
    echo "   - View logs:        docker compose logs -f"
    echo "   - Stop services:    docker compose stop"
    echo "   - Restart services: docker compose restart"
    echo "   - Backup users:     ./scripts/backup-volumes.sh"
    echo ""
    echo "================================================"
}

# ================================================
# Main Execution
# ================================================
main() {
    echo "================================================"
    echo "JupyterHub Classroom Setup"
    echo "================================================"
    echo ""

    check_prerequisites
    setup_environment
    build_images
    start_services
    display_info
}

main "$@"
