# JupyterHub Classroom - Fresh Deployment Guide

## ✅ Pre-Deployment Checklist

All components are ready for a fresh deployment. This guide will walk you through deploying to a new environment.

## Prerequisites

- Docker Engine 20.10+ installed
- Docker Compose V2 installed
- Git installed (for cloning the repository)
- At least 4GB RAM available
- At least 10GB disk space

## Quick Start (Fresh Deployment)

### 1. Clone or Copy the Project

```bash
# If using git
git clone <repository-url>
cd JupyterHubClassroom

# Or if copying files, navigate to the directory
cd /path/to/JupyterHubClassroom
```

### 2. Run Setup Script

```bash
./scripts/setup.sh
```

**What this does:**
- ✅ Checks Docker prerequisites
- ✅ Creates `.env` from `.env.example`
- ✅ Generates secure `JUPYTERHUB_CRYPT_KEY`
- ✅ Builds Docker images (hub + notebook)
- ✅ Starts all services
- ✅ Waits for health checks

**Expected output:**
```
================================================
JupyterHub Classroom Setup Complete!
================================================

📍 Access JupyterHub at: http://localhost:8000

👤 Admin Account:
   - Username: admin
   - You need to sign up via the web interface
```

### 3. Create Admin Account

1. Open browser: `http://localhost:8000`
2. Click **"Sign Up"**
3. Fill in:
   - **Username:** `admin` (must be exactly "admin")
   - **Password:** Choose a strong password (min 8 characters)
   - **Email:** Your email address
4. Click **"Sign Up"**

### 4. Authorize Admin Account

**IMPORTANT:** New users require authorization before they can log in.

```bash
./scripts/authorize-user.sh admin
```

**Output:**
```
✓ User 'admin' has been authorized!
  They can now log in at http://localhost:8000

✓ User 'admin' is now an administrator!
```

### 5. Log In and Test

1. Go to `http://localhost:8000`
2. Log in with admin credentials
3. Click **"Start My Server"**
4. Wait for notebook environment to spawn (~30 seconds)

## 🧪 Test InformaticsLessons Integration

### Test All Lessons
Click this link in your browser:
```
http://localhost:8000/hub/user-redirect/git-pull?repo=https://github.com/ultraub/InformaticsLessons.git&branch=main&urlpath=lab/tree/InformaticsLessons/
```

### Test Individual Lesson (FHIR Assessment 1k)
```
http://localhost:8000/hub/user-redirect/git-pull?repo=https://github.com/ultraub/InformaticsLessons.git&branch=main&urlpath=lab/tree/InformaticsLessons/FHIR_assessment_1k.ipynb
```

### Generate All Lesson Links
```bash
./scripts/generate-lesson-links.sh

# View the generated HTML page
open config/generated-lesson-links.html
```

## 📋 Configuration Files (All Ready)

### Core Files
- ✅ `docker-compose.yml` - Service orchestration
- ✅ `Dockerfile.jupyterhub` - Hub container with NativeAuthenticator
- ✅ `Dockerfile.notebook` - Notebook container with Git + data science packages
- ✅ `jupyterhub_config.py` - Hub configuration with `allow_all = True`
- ✅ `.env.example` - Environment template with InformaticsLessons defaults

### Scripts (All Tested)
- ✅ `scripts/setup.sh` - Automated setup
- ✅ `scripts/authorize-user.sh` - User authorization
- ✅ `scripts/create-admin.sh` - Grant admin privileges
- ✅ `scripts/backup-volumes.sh` - Backup user data
- ✅ `scripts/generate-lesson-links.sh` - Generate nbgitpuller links
- ✅ `scripts/reset-password.py` - Reset user passwords (if needed)

### Documentation (Complete)
- ✅ `README.md` - Project overview
- ✅ `docs/SETUP.md` - Detailed setup guide
- ✅ `docs/INSTRUCTOR_GUIDE.md` - Instructor workflows
- ✅ `docs/STUDENT_GUIDE.md` - Student instructions
- ✅ `config/informatics-lessons-links.md` - Pre-configured lesson links
- ✅ `config/nbgitpuller-links.md` - Generic nbgitpuller templates

## 🔧 Configuration Customization

### Change Course Repository

Edit `.env`:
```bash
COURSE_REPO_URL=https://github.com/your-org/your-repo.git
COURSE_REPO_BRANCH=main
COURSE_REPO_NAME=YourRepoName
```

Then regenerate links:
```bash
./scripts/generate-lesson-links.sh
```

### Change Admin Username

Edit `.env` before first setup:
```bash
JUPYTERHUB_ADMIN=your-preferred-admin-username
```

### Production Security

**REQUIRED for production:**

1. **Change PostgreSQL password:**
   ```bash
   # Edit .env
   POSTGRES_PASSWORD=<generate-secure-password>
   ```

2. **Use HTTPS:**
   - Set up reverse proxy (nginx/traefik)
   - Configure SSL certificates
   - Update `JUPYTERHUB_BASE_URL` in `.env`

3. **Enable backups:**
   ```bash
   # Add to crontab
   0 2 * * * /path/to/scripts/backup-volumes.sh
   ```

## 🚀 Production Deployment Notes

### Resource Requirements (Per User)
- **CPU:** 2.0 cores (configurable in `jupyterhub_config.py`)
- **RAM:** 2GB (configurable in `jupyterhub_config.py`)
- **Disk:** ~1GB for base image + user data

### Scaling Considerations
- Current setup: Single-host deployment
- For 50+ users: Consider Kubernetes deployment
- For load balancing: Add reverse proxy (nginx/traefik)

### Security Hardening
- [ ] Change default passwords
- [ ] Enable HTTPS
- [ ] Configure firewall rules
- [ ] Set up regular backups
- [ ] Monitor logs for suspicious activity
- [ ] Keep Docker images updated

## 🛠️ Troubleshooting Fresh Deployment

### Issue: "User not allowed" after signup

**Solution:** Authorize the user
```bash
./scripts/authorize-user.sh <username>
docker compose restart hub
```

### Issue: Git warnings in notebook

**Solution:** Image already includes Git, but if you see warnings:
```bash
docker build -f Dockerfile.notebook -t jupyterhub-notebook:latest .
docker stop jupyter-<username>  # Hub will restart with new image
```

### Issue: Setup script fails

**Check:**
1. Docker is running: `docker ps`
2. Docker Compose is V2: `docker compose version`
3. No port conflicts: `lsof -i :8000`

### Issue: Can't connect to database

**Solution:** Wait for database to be healthy
```bash
docker compose ps  # Check db status shows "healthy"
docker compose logs db  # Check for errors
```

## 📊 Monitoring

### View Logs
```bash
# All services
docker compose logs -f

# Hub only
docker compose logs -f hub

# Database only
docker compose logs -f db

# Specific user container
docker logs jupyter-<username>
```

### Check Service Health
```bash
docker compose ps
```

### View User Containers
```bash
docker ps --filter "name=jupyter-"
```

## 🔄 Updates and Maintenance

### Update Docker Images
```bash
# Pull latest base images
docker compose pull

# Rebuild custom images
docker build -f Dockerfile.jupyterhub -t jupyterhub-hub:latest .
docker build -f Dockerfile.notebook -t jupyterhub-notebook:latest .

# Restart services
docker compose down
docker compose up -d
```

### Backup User Data
```bash
./scripts/backup-volumes.sh
```

### Clean Up Old Containers
```bash
# Remove stopped user containers
docker container prune

# Remove unused images
docker image prune
```

## ✨ Features Included

### Authentication
- ✅ NativeAuthenticator with username/password
- ✅ Self-service registration
- ✅ Admin approval workflow
- ✅ Password requirements (8+ chars, common password check)
- ✅ Failed login protection (3 attempts = 10 min lockout)

### Notebook Environment
- ✅ JupyterLab interface
- ✅ Git integration (jupyterlab-git)
- ✅ nbgitpuller for course materials
- ✅ Data science packages: numpy, pandas, matplotlib, seaborn, scikit-learn, scipy, statsmodels, plotly
- ✅ Health data packages: sqlalchemy, psycopg2, pyarrow
- ✅ Per-user persistent volumes

### Course Integration
- ✅ Pre-configured for InformaticsLessons
- ✅ Automatic link generation
- ✅ Configurable repository source
- ✅ Individual and bulk lesson links

### Administration
- ✅ Admin panel for user management
- ✅ User authorization workflow
- ✅ Backup scripts
- ✅ Comprehensive documentation

## 🎯 Success Criteria

A successful fresh deployment means:
- [x] JupyterHub accessible at http://localhost:8000
- [x] Admin can sign up and log in
- [x] Admin can authorize other users
- [x] Notebook servers spawn successfully
- [x] nbgitpuller links clone InformaticsLessons
- [x] Git works in notebook environment
- [x] User data persists across restarts

## 📞 Support

For issues or questions:
1. Check logs: `docker compose logs`
2. Review troubleshooting section above
3. Check GitHub issues
4. Consult documentation in `docs/` directory
