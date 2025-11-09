#!/usr/bin/env bash
# ================================================
# JupyterHub Volume Backup Script
# ================================================
# Backs up all user volumes and JupyterHub data

set -euo pipefail

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

# Configuration
BACKUP_DIR="${BACKUP_DIR:-./backups}"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_NAME="jupyterhub-backup-${TIMESTAMP}"
BACKUP_PATH="${BACKUP_DIR}/${BACKUP_NAME}"

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# ================================================
# Create Backup Directory
# ================================================
create_backup_dir() {
    log_info "Creating backup directory: ${BACKUP_PATH}"
    mkdir -p "${BACKUP_PATH}"
}

# ================================================
# Backup PostgreSQL Database
# ================================================
backup_database() {
    log_info "Backing up PostgreSQL database..."

    docker compose exec -T db pg_dump -U jupyterhub jupyterhub > "${BACKUP_PATH}/database.sql"

    if [ -f "${BACKUP_PATH}/database.sql" ]; then
        log_success "Database backed up successfully"
    else
        log_error "Database backup failed"
        return 1
    fi
}

# ================================================
# Backup JupyterHub Data
# ================================================
backup_hub_data() {
    log_info "Backing up JupyterHub hub data..."

    docker run --rm \
        -v jupyterhub-hub-data:/source:ro \
        -v "${PWD}/${BACKUP_PATH}":/backup \
        alpine \
        tar czf /backup/hub-data.tar.gz -C /source .

    log_success "Hub data backed up successfully"
}

# ================================================
# Backup User Volumes
# ================================================
backup_user_volumes() {
    log_info "Finding user volumes..."

    # Get list of user volumes
    USER_VOLUMES=$(docker volume ls --format '{{.Name}}' | grep '^jupyterhub-user-' || true)

    if [ -z "$USER_VOLUMES" ]; then
        log_info "No user volumes found to backup"
        return 0
    fi

    log_info "Found $(echo "$USER_VOLUMES" | wc -l) user volume(s)"

    # Create users directory in backup
    mkdir -p "${BACKUP_PATH}/users"

    # Backup each user volume
    for volume in $USER_VOLUMES; do
        username=$(echo "$volume" | sed 's/jupyterhub-user-//')
        log_info "Backing up volume for user: ${username}"

        docker run --rm \
            -v "${volume}":/source:ro \
            -v "${PWD}/${BACKUP_PATH}/users":/backup \
            alpine \
            tar czf "/backup/${username}.tar.gz" -C /source .
    done

    log_success "All user volumes backed up successfully"
}

# ================================================
# Create Backup Manifest
# ================================================
create_manifest() {
    log_info "Creating backup manifest..."

    cat > "${BACKUP_PATH}/manifest.txt" <<EOF
JupyterHub Classroom Backup
===========================
Backup Date: $(date)
Backup Location: ${BACKUP_PATH}

Contents:
- database.sql: PostgreSQL database dump
- hub-data.tar.gz: JupyterHub hub data (cookies, logs)
- users/: Individual user notebook volumes

User Volumes:
$(docker volume ls --format '{{.Name}}' | grep '^jupyterhub-user-' | sed 's/^/  - /' || echo "  (none)")

Docker Images:
  - Hub: $(docker images jupyterhub-hub:latest --format '{{.ID}}' || echo "not found")
  - Notebook: $(docker images jupyterhub-notebook:latest --format '{{.ID}}' || echo "not found")
EOF

    log_success "Manifest created"
}

# ================================================
# Compress Backup
# ================================================
compress_backup() {
    log_info "Compressing backup..."

    cd "${BACKUP_DIR}"
    tar czf "${BACKUP_NAME}.tar.gz" "${BACKUP_NAME}"
    rm -rf "${BACKUP_NAME}"

    log_success "Backup compressed to: ${BACKUP_DIR}/${BACKUP_NAME}.tar.gz"
}

# ================================================
# Cleanup Old Backups
# ================================================
cleanup_old_backups() {
    local KEEP_BACKUPS="${KEEP_BACKUPS:-7}"

    log_info "Keeping last ${KEEP_BACKUPS} backups..."

    cd "${BACKUP_DIR}"
    ls -t jupyterhub-backup-*.tar.gz 2>/dev/null | tail -n +$((KEEP_BACKUPS + 1)) | xargs rm -f || true

    local REMAINING=$(ls jupyterhub-backup-*.tar.gz 2>/dev/null | wc -l)
    log_info "Current backup count: ${REMAINING}"
}

# ================================================
# Display Summary
# ================================================
display_summary() {
    echo ""
    echo "================================================"
    echo -e "${GREEN}Backup Complete!${NC}"
    echo "================================================"
    echo "Backup file: ${BACKUP_DIR}/${BACKUP_NAME}.tar.gz"
    echo ""
    echo "To restore this backup:"
    echo "  1. Extract: tar xzf ${BACKUP_NAME}.tar.gz"
    echo "  2. Run restore script (see docs/SETUP.md)"
    echo ""
    echo "================================================"
}

# ================================================
# Main Execution
# ================================================
main() {
    echo "================================================"
    echo "JupyterHub Backup"
    echo "================================================"
    echo ""

    # Check if services are running
    if ! docker compose ps hub | grep -q "Up"; then
        log_error "JupyterHub services are not running. Start them first with: docker compose up -d"
        exit 1
    fi

    create_backup_dir
    backup_database
    backup_hub_data
    backup_user_volumes
    create_manifest
    compress_backup
    cleanup_old_backups
    display_summary
}

main "$@"
