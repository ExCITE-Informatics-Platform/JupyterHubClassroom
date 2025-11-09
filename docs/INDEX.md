# JupyterHubClassroom Documentation Index

Complete guide to JupyterHub educational platform documentation.

**Last Updated**: November 2025

---

## Quick Links

### Getting Started
- **[Project README](../README.md)** - Project overview and quick start
- **[Setup Guide](SETUP.md)** - Comprehensive deployment instructions
- **[Student Guide](STUDENT_GUIDE.md)** - Student usage guide

### For Instructors
- **[Instructor Guide](INSTRUCTOR_GUIDE.md)** - User management and nbgitpuller
- **[Setup Guide](SETUP.md)** - System configuration and troubleshooting

---

## Documentation by Audience

### For Students

**Getting Started**:
1. [Student Guide](STUDENT_GUIDE.md) - Complete student documentation
   - Account creation and login
   - Using Jupyter notebooks
   - Accessing course materials via nbgitpuller
   - Saving and submitting work
   - Troubleshooting common issues

**Quick Help**:
- Can't log in? See [Student Guide - Troubleshooting](STUDENT_GUIDE.md#troubleshooting)
- Lost work? See [Student Guide - Saving Your Work](STUDENT_GUIDE.md#saving-your-work)
- Server won't start? See [Student Guide - Server Won't Start](STUDENT_GUIDE.md#server-wont-start)

### For Instructors

**Administration**:
- [Instructor Guide](INSTRUCTOR_GUIDE.md) - Complete admin documentation
  - Admin panel usage
  - Approving and managing users
  - Distributing course materials with nbgitpuller
  - Monitoring and maintenance
  - Best practices

**Setup and Configuration**:
- [Setup Guide](SETUP.md) - Complete deployment guide
  - Prerequisites and installation
  - Configuration options
  - Advanced setup (SSL, custom packages, external database)
  - Troubleshooting

### For System Administrators

**Deployment**:
- [Setup Guide](SETUP.md) - Comprehensive deployment instructions
  - System requirements
  - Docker setup (macOS/Linux/Windows)
  - Configuration and environment variables
  - Resource management
  - SSL/HTTPS configuration

**Maintenance**:
- [Instructor Guide - Monitoring](INSTRUCTOR_GUIDE.md#monitoring-and-maintenance)
  - Server status checks
  - Log viewing
  - User activity monitoring
  - Backup procedures
  - Image updates

---

## Documentation by Topic

### Installation & Deployment

**[Setup Guide](SETUP.md)**:
- Prerequisites (Docker, system requirements)
- Platform-specific setup (macOS, Linux, Windows)
- Installation steps
- Configuration and environment variables
- Automated setup script

**Quick Deployment**:
```bash
cd /path/to/JupyterHubClassroom
cp .env.example .env
# Edit .env (set POSTGRES_PASSWORD, generate JUPYTERHUB_CRYPT_KEY)
./scripts/setup.sh
```

### User Management

**[Instructor Guide - User Management](INSTRUCTOR_GUIDE.md#user-management)**:
- Approving new users (web interface and command line)
- Creating admin users
- Removing users
- Managing user servers
- Password reset

**Command Reference**:
```bash
# Approve user
./scripts/authorize-user.sh student-username

# Create admin
./scripts/create-admin.sh instructor-name

# Reset password
./scripts/reset-password.py username
```

### Course Material Distribution

**[Instructor Guide - Course Material Distribution](INSTRUCTOR_GUIDE.md#course-material-distribution)**:
- nbgitpuller overview and workflow
- Pre-configured InformaticsLessons integration
- Creating nbgitpuller links
- Assignment distribution patterns
- Assignment collection methods

**Pre-configured Lessons**:
- Repository: https://github.com/ultraub/InformaticsLessons
- FHIR Assessments (1k, 2q, 3k)
- CDS Assessments (1h, 2d, 3e)
- Links: See `config/informatics-lessons-links.md`

### Configuration

**[Setup Guide - Configuration](SETUP.md#configuration)**:
- User management settings
- Password requirements
- Resource limits (CPU, memory)
- Idle server timeout
- Network configuration
- Database configuration

**Key Configuration Files**:
- `.env` - Environment variables (NOT committed)
- `.env.example` - Configuration template (committed)
- `jupyterhub_config.py` - JupyterHub Python configuration
- `docker-compose.yml` - Service orchestration

### Advanced Topics

**[Setup Guide - Advanced Setup](SETUP.md#advanced-setup)**:
- SSL/HTTPS configuration (Traefik, nginx)
- Custom notebook image (adding packages)
- External database configuration
- Shared storage setup

**Custom Packages**:
```dockerfile
# Edit Dockerfile.notebook
RUN pip install --no-cache-dir \
    your-package-1 \
    your-package-2

# Rebuild
docker build -f Dockerfile.notebook -t jupyterhub-notebook:latest .
docker compose restart hub
```

### Troubleshooting

**[Setup Guide - Troubleshooting](SETUP.md#troubleshooting)**:
- Services won't start
- Database connection errors
- Image build failures
- User spawner fails
- Performance issues
- Backup and restore

**[Student Guide - Troubleshooting](STUDENT_GUIDE.md#troubleshooting)**:
- Can't log in
- Server won't start
- Notebook won't run
- Lost work
- Kernel died
- Out of memory

**[Instructor Guide - Troubleshooting Student Issues](INSTRUCTOR_GUIDE.md#troubleshooting-student-issues)**:
- "I can't log in"
- "My server won't start"
- "I lost my work"
- "nbgitpuller link doesn't work"

---

## Project Structure

```
JupyterHubClassroom/
├── README.md                   # Project overview
├── docker-compose.yml          # Service orchestration
├── jupyterhub_config.py       # JupyterHub configuration
├── .env.example               # Configuration template
├── .env                       # Actual configuration (NOT committed)
├── Dockerfile.hub             # Hub container
├── Dockerfile.notebook        # User notebook container
├── CLAUDE.md                  # Claude Code context (NOT committed)
├── docs/                      # 👈 Public documentation (committed)
│   ├── INDEX.md              # This file
│   ├── SETUP.md              # Deployment guide
│   ├── INSTRUCTOR_GUIDE.md   # Admin guide
│   └── STUDENT_GUIDE.md      # Student guide
├── claudedocs/                # Claude session artifacts (NOT committed)
│   └── INDEX.md              # Claude docs index
├── scripts/                   # Admin utility scripts
│   ├── setup.sh              # Automated setup
│   ├── create-admin.sh       # Create admin user
│   ├── authorize-user.sh     # Approve user
│   ├── reset-password.py     # Reset user password
│   ├── backup-volumes.sh     # Backup user data
│   ├── validate-deployment.sh # Health checks
│   └── generate-lesson-links.sh # Generate nbgitpuller links
├── config/                    # Configuration files
│   └── informatics-lessons-links.md # Pre-generated lesson links
└── .gitignore                 # Git exclusions

NOT COMMITTED (in .gitignore):
├── .env                       # Actual configuration (secrets)
├── jupyterhub_cookie_secret   # Session security
├── volumes/                   # Persistent data
├── backups/                   # User data backups
├── CLAUDE.md                  # Claude Code context
└── claudedocs/                # Claude session artifacts
```

---

## How to Use This Documentation

### New Instructor Onboarding

1. Read [Project README](../README.md) for overview
2. Follow [Setup Guide](SETUP.md) to deploy JupyterHub
3. Read [Instructor Guide](INSTRUCTOR_GUIDE.md) for user management
4. Share [Student Guide](STUDENT_GUIDE.md) with students
5. Set up course materials with nbgitpuller

### Deploying JupyterHub

**Quick Deployment**:
```bash
# 1. Copy and configure environment
cp .env.example .env
# Edit .env: set POSTGRES_PASSWORD, generate JUPYTERHUB_CRYPT_KEY

# 2. Run automated setup
./scripts/setup.sh

# 3. Create admin account
./scripts/create-admin.sh your-admin-username

# 4. Access JupyterHub
open http://localhost:8000
```

**Detailed Deployment**: See [Setup Guide](SETUP.md)

### Managing Students

**Approve New Users**:
```bash
# Via script
./scripts/authorize-user.sh student-username

# Via admin panel
http://localhost:8000/hub/admin → Find user → Click "Authorize"
```

**Create Admin Users**:
```bash
./scripts/create-admin.sh instructor-name
```

**Distribute Course Materials**:
- Use pre-configured InformaticsLessons links
- Or generate custom links: `./scripts/generate-lesson-links.sh`
- See [Instructor Guide - Course Material Distribution](INSTRUCTOR_GUIDE.md#course-material-distribution)

### Student Experience

**Getting Started**:
1. Visit JupyterHub URL (http://localhost:8000)
2. Sign up (username, password, email)
3. Wait for instructor approval
4. Log in → Server starts automatically
5. Click nbgitpuller links for course materials

**Working with Notebooks**:
- See [Student Guide - Using Jupyter Notebooks](STUDENT_GUIDE.md#using-jupyter-notebooks)
- Keyboard shortcuts, markdown cells, saving work

**Submitting Assignments**:
- See [Student Guide - Submitting Assignments](STUDENT_GUIDE.md#submitting-assignments)
- Download and submit via LMS

---

## Contributing to Documentation

When making changes to the platform:

### Always Update

- **New Python package** → `Dockerfile.notebook`, `README.md`
- **Authentication changes** → `jupyterhub_config.py`, `docs/SETUP.md`, `.env.example`
- **Resource limit changes** → `jupyterhub_config.py`, `docs/SETUP.md`
- **New environment variable** → `.env.example`, `docs/SETUP.md`
- **Course repository changes** → `.env`, `config/`, `docs/INSTRUCTOR_GUIDE.md`
- **User workflow changes** → `docs/STUDENT_GUIDE.md`, `docs/INSTRUCTOR_GUIDE.md`

### Documentation Standards

- Use Markdown for all documentation
- Include code examples with syntax highlighting
- Test all example commands before documenting
- Keep `.env.example` in sync with `.env` structure
- Update "Last Updated" dates
- Write for target audience (students vs instructors vs admins)

### Documentation Types

| Type | Location | Committed to Git | Audience |
|------|----------|------------------|----------|
| **Public Docs** | `docs/`, `README.md` | ✅ Yes | All users |
| **CLAUDE.md** | Root, subdirs | ❌ No | Claude Code only |
| **Claude Session** | `claudedocs/` | ❌ No | Claude Code only |
| **Code Comments** | Inline | ✅ Yes | Developers |
| **Config Templates** | `.env.example` | ✅ Yes | All users |

---

## External Resources

### JupyterHub & Jupyter

- **JupyterHub Documentation**: https://jupyterhub.readthedocs.io/
- **Jupyter Notebook Documentation**: https://jupyter-notebook.readthedocs.io/
- **JupyterLab Documentation**: https://jupyterlab.readthedocs.io/
- **nbgitpuller Documentation**: https://nbgitpuller.readthedocs.io/

### Technologies Used

- **Docker**: https://docs.docker.com/
- **Docker Compose**: https://docs.docker.com/compose/
- **PostgreSQL**: https://www.postgresql.org/docs/
- **NativeAuthenticator**: https://native-authenticator.readthedocs.io/
- **DockerSpawner**: https://jupyterhub-dockerspawner.readthedocs.io/

### Course Materials

- **InformaticsLessons Repository**: https://github.com/ultraub/InformaticsLessons
- **FHIR (Fast Healthcare Interoperability Resources)**: https://www.hl7.org/fhir/
- **Clinical Decision Support (CDS)**: https://www.healthit.gov/topic/safety/clinical-decision-support

---

## Quick Reference

### Essential Commands

```bash
# Deployment
cp .env.example .env
./scripts/setup.sh
docker compose up -d

# User Management
./scripts/create-admin.sh admin-username
./scripts/authorize-user.sh student-username
./scripts/reset-password.py username

# Maintenance
docker compose ps
docker compose logs -f hub
docker stats
./scripts/backup-volumes.sh

# Image Updates
docker build -f Dockerfile.notebook -t jupyterhub-notebook:latest .
docker compose restart hub

# Cleanup
docker compose down
docker compose down -v  # Remove volumes (⚠️ destroys user data)
```

### Key Configuration Files

- `.env` - Environment variables (secrets, NOT committed)
- `.env.example` - Configuration template (committed)
- `jupyterhub_config.py` - JupyterHub configuration
- `docker-compose.yml` - Service orchestration
- `Dockerfile.notebook` - User notebook environment

### Service URLs (Default)

- JupyterHub: http://localhost:8000
- Admin Panel: http://localhost:8000/hub/admin
- User Server: http://localhost:8000/user/<username>/lab
- Hub API: http://localhost:8000/hub/api

---

## Support

For questions or issues:

1. **Students**: See [Student Guide - Troubleshooting](STUDENT_GUIDE.md#troubleshooting)
2. **Instructors**: See [Instructor Guide - Troubleshooting Student Issues](INSTRUCTOR_GUIDE.md#troubleshooting-student-issues)
3. **System Issues**: See [Setup Guide - Troubleshooting](SETUP.md#troubleshooting)
4. **External Help**:
   - JupyterHub Documentation: https://jupyterhub.readthedocs.io/
   - nbgitpuller Documentation: https://nbgitpuller.readthedocs.io/
   - Docker Documentation: https://docs.docker.com/

---

## Documentation Maintenance

### Review Schedule

- **After Each Semester**: Review student feedback and update guides
- **After Software Updates**: Verify all commands and screenshots
- **Before New Deployment**: Test all procedures from scratch
- **When Adding Packages**: Update Dockerfile.notebook and README.md

### Quality Checklist

- ✅ All code examples tested and working
- ✅ Configuration examples current with `.env.example`
- ✅ Links valid and not broken
- ✅ Versions and dates updated
- ✅ `.env.example` matches `.env` structure
- ✅ No secrets or passwords in documentation
- ✅ Student perspective tested
- ✅ nbgitpuller links functional

---

**Last Updated**: November 2025
**Platform Version**: Production-ready educational deployment
**JupyterHub**: Latest stable

*Keep documentation current - it's critical for student success!*
