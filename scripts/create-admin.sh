#!/usr/bin/env bash
# ================================================
# Create Admin User Script
# ================================================
# Helper script to grant admin privileges to a user

set -euo pipefail

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# ================================================
# Check Services
# ================================================
check_services() {
    if ! docker compose ps hub | grep -q "Up"; then
        log_error "JupyterHub services are not running."
        log_info "Start services with: docker compose up -d"
        exit 1
    fi
}

# ================================================
# Grant Admin Access
# ================================================
grant_admin() {
    local username=$1

    log_info "Granting admin privileges to user: ${username}"

    # Use JupyterHub API to add admin
    docker compose exec hub python3 -c "
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
import os

# Database connection
db_url = 'postgresql://jupyterhub:changeme@db:5432/jupyterhub'
engine = create_engine(db_url)
Session = sessionmaker(bind=engine)
session = Session()

# Query for user
from jupyterhub.orm import User
user = session.query(User).filter_by(name='${username}').first()

if user is None:
    print('ERROR: User ${username} not found')
    print('Note: User must sign up via web interface first')
    exit(1)

# Grant admin
user.admin = True
session.commit()
print('SUCCESS: ${username} is now an admin')
" 2>&1

    if [ $? -eq 0 ]; then
        log_success "Admin privileges granted to ${username}"
        log_info "User ${username} can now access the admin panel at http://localhost:8000/hub/admin"
    else
        log_error "Failed to grant admin privileges"
        log_warning "Make sure the user has signed up via the web interface first"
        exit 1
    fi
}

# ================================================
# List Current Admins
# ================================================
list_admins() {
    log_info "Current admin users:"

    docker compose exec hub python3 -c "
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

db_url = 'postgresql://jupyterhub:changeme@db:5432/jupyterhub'
engine = create_engine(db_url)
Session = sessionmaker(bind=engine)
session = Session()

from jupyterhub.orm import User
admins = session.query(User).filter_by(admin=True).all()

if not admins:
    print('  (none)')
else:
    for admin in admins:
        print(f'  - {admin.name}')
"
}

# ================================================
# Interactive Mode
# ================================================
interactive_mode() {
    echo "================================================"
    echo "Create Admin User"
    echo "================================================"
    echo ""

    list_admins
    echo ""

    read -p "Enter username to grant admin privileges: " username

    if [ -z "$username" ]; then
        log_error "Username cannot be empty"
        exit 1
    fi

    grant_admin "$username"
}

# ================================================
# Main Execution
# ================================================
main() {
    check_services

    if [ $# -eq 0 ]; then
        # Interactive mode
        interactive_mode
    else
        # Command line mode
        grant_admin "$1"
    fi
}

main "$@"
