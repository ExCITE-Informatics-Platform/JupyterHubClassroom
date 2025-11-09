#!/bin/bash

# ================================================
# Authorize User in NativeAuthenticator
# ================================================
# Manually authorize users who have signed up

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}================================================${NC}"
echo -e "${GREEN}User Authorization Tool${NC}"
echo -e "${GREEN}================================================${NC}"
echo

# Check if username provided
if [ -z "$1" ]; then
    echo "Usage: $0 <username>"
    echo
    echo "Example: $0 admin"
    echo
    exit 1
fi

USERNAME="$1"

# Get database connection info from .env
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

if [ -f "$PROJECT_ROOT/.env" ]; then
    export $(grep -v '^#' "$PROJECT_ROOT/.env" | xargs)
fi

POSTGRES_USER=${POSTGRES_USER:-jupyterhub}
POSTGRES_PASSWORD=${POSTGRES_PASSWORD:-changeme}
POSTGRES_DB=${POSTGRES_DB:-jupyterhub}

echo -e "${GREEN}Authorizing user: $USERNAME${NC}"
echo

# SQL command to authorize user (NativeAuthenticator uses users_info table)
SQL_COMMAND="UPDATE users_info SET is_authorized = true WHERE username = '$USERNAME';"

# Execute SQL in the database container (without -it for non-TTY environments)
docker exec jupyterhub-db psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "$SQL_COMMAND"

if [ $? -eq 0 ]; then
    echo
    echo -e "${GREEN}✓ User '$USERNAME' has been authorized!${NC}"
    echo -e "${GREEN}  They can now log in at http://localhost:8000${NC}"
    echo

    # Also make them admin if username is 'admin'
    if [ "$USERNAME" = "admin" ]; then
        echo -e "${YELLOW}Making '$USERNAME' an administrator...${NC}"
        SQL_ADMIN="UPDATE users SET admin = true WHERE name = '$USERNAME';"
        docker exec jupyterhub-db psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "$SQL_ADMIN"
        echo -e "${GREEN}✓ User '$USERNAME' is now an administrator!${NC}"
        echo
    fi
else
    echo
    echo -e "${RED}✗ Failed to authorize user${NC}"
    echo "Please check if the user exists and the database is accessible"
    exit 1
fi
