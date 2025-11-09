#!/bin/bash

# ================================================
# Deployment Validation Script
# ================================================
# Validates that JupyterHub Classroom is properly configured
# for a fresh deployment

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}JupyterHub Classroom - Deployment Validation${NC}"
echo -e "${BLUE}================================================${NC}"
echo

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_ROOT"

ERRORS=0
WARNINGS=0

# Function to check file exists
check_file() {
    local file=$1
    local description=$2

    if [ -f "$file" ]; then
        echo -e "${GREEN}✓${NC} $description: $file"
    else
        echo -e "${RED}✗${NC} $description: $file ${RED}(MISSING)${NC}"
        ((ERRORS++))
    fi
}

# Function to check directory exists
check_dir() {
    local dir=$1
    local description=$2

    if [ -d "$dir" ]; then
        echo -e "${GREEN}✓${NC} $description: $dir"
    else
        echo -e "${RED}✗${NC} $description: $dir ${RED}(MISSING)${NC}"
        ((ERRORS++))
    fi
}

# Function to check file contains string
check_contains() {
    local file=$1
    local search=$2
    local description=$3

    if grep -q "$search" "$file" 2>/dev/null; then
        echo -e "${GREEN}✓${NC} $description"
    else
        echo -e "${YELLOW}⚠${NC}  $description ${YELLOW}(NOT FOUND)${NC}"
        ((WARNINGS++))
    fi
}

# Function to check script is executable
check_executable() {
    local file=$1
    local description=$2

    if [ -x "$file" ]; then
        echo -e "${GREEN}✓${NC} $description is executable"
    else
        echo -e "${YELLOW}⚠${NC}  $description is not executable ${YELLOW}(run: chmod +x $file)${NC}"
        ((WARNINGS++))
    fi
}

echo -e "${BLUE}## Checking Core Files${NC}"
check_file "docker-compose.yml" "Docker Compose configuration"
check_file "Dockerfile.jupyterhub" "Hub Dockerfile"
check_file "Dockerfile.notebook" "Notebook Dockerfile"
check_file "jupyterhub_config.py" "JupyterHub configuration"
check_file ".env.example" "Environment template"
check_file ".gitignore" "Git ignore file"
check_file "README.md" "Main README"
check_file "DEPLOYMENT.md" "Deployment guide"
echo

echo -e "${BLUE}## Checking Documentation${NC}"
check_dir "docs" "Documentation directory"
check_file "docs/SETUP.md" "Setup guide"
check_file "docs/INSTRUCTOR_GUIDE.md" "Instructor guide"
check_file "docs/STUDENT_GUIDE.md" "Student guide"
echo

echo -e "${BLUE}## Checking Configuration Files${NC}"
check_dir "config" "Configuration directory"
check_file "config/informatics-lessons-links.md" "InformaticsLessons links"
check_file "config/nbgitpuller-links.md" "Generic nbgitpuller templates"
echo

echo -e "${BLUE}## Checking Scripts${NC}"
check_dir "scripts" "Scripts directory"
check_file "scripts/setup.sh" "Setup script"
check_file "scripts/authorize-user.sh" "User authorization script"
check_file "scripts/create-admin.sh" "Admin creation script"
check_file "scripts/backup-volumes.sh" "Backup script"
check_file "scripts/generate-lesson-links.sh" "Link generator script"
check_file "scripts/reset-password.py" "Password reset script"
echo

echo -e "${BLUE}## Checking Script Permissions${NC}"
check_executable "scripts/setup.sh" "Setup script"
check_executable "scripts/authorize-user.sh" "Authorization script"
check_executable "scripts/create-admin.sh" "Admin script"
check_executable "scripts/backup-volumes.sh" "Backup script"
check_executable "scripts/generate-lesson-links.sh" "Link generator"
check_executable "scripts/reset-password.py" "Password reset"
echo

echo -e "${BLUE}## Checking Critical Configuration${NC}"
check_contains "jupyterhub_config.py" "NativeAuthenticator" "NativeAuthenticator configured"
check_contains "jupyterhub_config.py" "allow_all = True" "allow_all enabled (CRITICAL FIX)"
check_contains "jupyterhub_config.py" "DockerSpawner" "DockerSpawner configured"
check_contains ".env.example" "COURSE_REPO_URL" "Course repository configuration"
check_contains ".env.example" "InformaticsLessons" "InformaticsLessons defaults"
check_contains "Dockerfile.notebook" "git" "Git installed in notebook image"
echo

echo -e "${BLUE}## Checking Docker Prerequisites${NC}"
if command -v docker &> /dev/null; then
    DOCKER_VERSION=$(docker --version)
    echo -e "${GREEN}✓${NC} Docker installed: $DOCKER_VERSION"
else
    echo -e "${RED}✗${NC} Docker not installed ${RED}(REQUIRED)${NC}"
    ((ERRORS++))
fi

if command -v docker compose &> /dev/null; then
    COMPOSE_VERSION=$(docker compose version)
    echo -e "${GREEN}✓${NC} Docker Compose V2 installed: $COMPOSE_VERSION"
elif command -v docker-compose &> /dev/null; then
    echo -e "${YELLOW}⚠${NC}  Docker Compose V1 detected. V2 recommended."
    ((WARNINGS++))
else
    echo -e "${RED}✗${NC} Docker Compose not installed ${RED}(REQUIRED)${NC}"
    ((ERRORS++))
fi
echo

echo -e "${BLUE}## Checking .env Status${NC}"
if [ -f ".env" ]; then
    echo -e "${YELLOW}⚠${NC}  .env file exists (will be used in deployment)"

    if grep -q "JUPYTERHUB_CRYPT_KEY=.\+" ".env" 2>/dev/null; then
        echo -e "${GREEN}✓${NC} JUPYTERHUB_CRYPT_KEY is set"
    else
        echo -e "${YELLOW}⚠${NC}  JUPYTERHUB_CRYPT_KEY is empty ${YELLOW}(setup.sh will generate)${NC}"
    fi

    if grep -q "POSTGRES_PASSWORD=changeme" ".env" 2>/dev/null; then
        echo -e "${YELLOW}⚠${NC}  POSTGRES_PASSWORD is default ${YELLOW}(CHANGE FOR PRODUCTION)${NC}"
        ((WARNINGS++))
    fi
else
    echo -e "${GREEN}✓${NC} .env does not exist (will be created from .env.example)"
fi
echo

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}Validation Summary${NC}"
echo -e "${BLUE}================================================${NC}"

if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✓ All checks passed!${NC}"
    echo -e "${GREEN}✓ Ready for fresh deployment${NC}"
    echo
    echo -e "${BLUE}Next steps:${NC}"
    echo "  1. Run: ./scripts/setup.sh"
    echo "  2. Create admin account at http://localhost:8000"
    echo "  3. Authorize admin: ./scripts/authorize-user.sh admin"
    exit 0
elif [ $ERRORS -eq 0 ]; then
    echo -e "${YELLOW}⚠ Warnings: $WARNINGS${NC}"
    echo -e "${GREEN}✓ Errors: 0${NC}"
    echo
    echo -e "${YELLOW}Deployment can proceed but review warnings above.${NC}"
    exit 0
else
    echo -e "${RED}✗ Errors: $ERRORS${NC}"
    echo -e "${YELLOW}⚠ Warnings: $WARNINGS${NC}"
    echo
    echo -e "${RED}Fix errors before deployment!${NC}"
    exit 1
fi
