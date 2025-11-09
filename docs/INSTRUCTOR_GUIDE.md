# JupyterHub Classroom - Instructor Guide

Guide for instructors on managing users, distributing course materials, and administering JupyterHub Classroom.

## Table of Contents

- [Admin Panel](#admin-panel)
- [User Management](#user-management)
- [Course Material Distribution](#course-material-distribution)
- [Monitoring and Maintenance](#monitoring-and-maintenance)
- [Best Practices](#best-practices)

## Admin Panel

### Accessing the Admin Panel

1. Log in to JupyterHub as an admin user
2. Navigate to: `http://localhost:8000/hub/admin`

### Admin Panel Features

**User Management Tab:**
- View all users
- Approve/deny pending registrations
- Grant/revoke admin privileges
- Delete users
- Start/stop user servers manually

**Token Tab:**
- Generate API tokens
- Manage service tokens

## User Management

### Approving New Users

#### Method 1: Web Interface

1. Go to Admin Panel → Users
2. Find users with "Pending" status
3. Click "Authorize" to approve
4. User will receive access immediately

#### Method 2: Command Line

```bash
docker compose exec hub python3 -c "
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

engine = create_engine('postgresql://jupyterhub:changeme@db:5432/jupyterhub')
Session = sessionmaker(bind=engine)
session = Session()

from jupyterhub.orm import User

# List pending users
pending = session.query(User).filter_by(admin=False).all()
for u in pending:
    print(f'{u.name}: {u.created}')
"
```

### Creating Admin Users

```bash
# Interactive
./scripts/create-admin.sh

# Direct
./scripts/create-admin.sh instructor-username
```

### Removing Users

**Via Admin Panel:**
1. Admin Panel → Users
2. Find user
3. Click "Delete User"
4. Confirm deletion

**Note**: This deletes the user account but preserves their volume (files). To remove volume:
```bash
docker volume rm jupyterhub-user-username
```

### Managing User Servers

**Stop idle server:**
```bash
# Via admin panel: Click "Stop Server" next to user

# Via API:
docker compose exec hub curl -X DELETE \
    http://localhost:8000/hub/api/users/username/server \
    -H "Authorization: token YOUR_ADMIN_TOKEN"
```

**Restart user server:**
1. Stop server (button in admin panel)
2. User logs out and back in (server starts automatically)

## Course Material Distribution

### nbgitpuller Overview

nbgitpuller distributes course materials via clickable links that:
- Clone git repository to student's workspace
- Update repository on subsequent clicks
- Merge changes intelligently (avoid git conflicts)
- Open specific notebooks automatically

### Creating nbgitpuller Links

#### Pre-configured: InformaticsLessons Repository

This JupyterHub is **pre-configured** for the InformaticsLessons repository!

**Repository**: https://github.com/ultraub/InformaticsLessons
**Local Mirror**: `/Users/robertbarrett/dev/ExCITE/InformaticsLessons`

**Current Lessons**:
- `FHIR_assessment_1k.ipynb` - FHIR basics
- `FHIR_Assessment_2q (1).ipynb` - FHIR queries
- `FHIR_Assessment_3k (1).ipynb` - Advanced FHIR
- `JH_CDS_2023__Assessment_1h (1).ipynb` - CDS intro
- `JH_CDS_Assessment_2d (1).ipynb` - CDS development
- `JH_CDS_2025_Assessment_3e (1).ipynb` - CDS evaluation

**All pre-configured links**: See `config/informatics-lessons-links.md`

#### Step 1: Prepare Course Repository (For Custom Repos)

If you want to use a different repository, create one with your materials:
```
course-materials/
├── README.md
├── week1/
│   ├── lecture.ipynb
│   └── assignment.ipynb
├── week2/
│   ├── lecture.ipynb
│   └── assignment.ipynb
└── data/
    └── dataset.csv
```

Push to GitHub, GitLab, or any git hosting service.

#### Step 2: Use Pre-configured Links or Generate New Ones

**Option A: Use InformaticsLessons (Pre-configured)**

All links are ready in `config/informatics-lessons-links.md`. Examples:

**All lessons**:
```
http://localhost:8000/hub/user-redirect/git-pull?repo=https://github.com/ultraub/InformaticsLessons.git&branch=main&urlpath=lab/tree/InformaticsLessons/
```

**FHIR Assessment 1k**:
```
http://localhost:8000/hub/user-redirect/git-pull?repo=https://github.com/ultraub/InformaticsLessons.git&branch=main&urlpath=lab/tree/InformaticsLessons/FHIR_assessment_1k.ipynb
```

**Option B: Generate Links Automatically**

```bash
# Generates all links based on .env configuration
./scripts/generate-lesson-links.sh
```

**Option C: Manual Generation (Custom Repository)**

Visit: https://nbgitpuller.readthedocs.io/en/latest/link.html

**Fill in:**
- **JupyterHub URL**: `http://localhost:8000` (or your domain from `.env`)
- **Git Repository URL**: `https://github.com/your-org/course-materials`
- **Branch**: `main` (or your branch name)
- **File to Open** (optional): `week1/lecture.ipynb`
- **Application to Open**: `lab` (JupyterLab) or `tree` (Classic Notebook)

**Generated Link:**
```
http://localhost:8000/hub/user-redirect/git-pull?repo=https://github.com/your-org/course-materials&branch=main&urlpath=lab/tree/course-materials/week1/lecture.ipynb
```

#### Step 3: Share with Students

**Via Learning Management System (LMS):**
- Canvas: Create external tool or module link
- Blackboard: Add external link
- Moodle: Add URL activity

**Via Email/Website:**
```html
<a href="http://localhost:8000/hub/user-redirect/git-pull?repo=https://github.com/your-org/course-materials&branch=main&urlpath=lab/tree/course-materials/">
    Open Week 1 Materials
</a>
```

### nbgitpuller Workflow

**Student clicks link:**
1. Authenticates to JupyterHub (if not logged in)
2. Repository cloned to `/home/jovyan/work/course-materials/`
3. Specific notebook opens (if specified in link)

**Student clicks link again:**
1. Repository updated (`git pull`)
2. Student changes preserved (smart merge)
3. Conflicts avoided by preferring student version

**Student makes changes:**
- Students can edit, execute, and save notebooks freely
- Their changes persist across logins
- Instructor updates merge cleanly

### Advanced nbgitpuller Usage

#### Multiple Repositories

Create separate links for different courses:
```
Course A: http://localhost:8000/hub/user-redirect/git-pull?repo=https://github.com/org/course-a...
Course B: http://localhost:8000/hub/user-redirect/git-pull?repo=https://github.com/org/course-b...
```

#### Branch-Specific Distribution

Distribute different versions to different sections:
```
Section 1 (Spring): ...&branch=spring-2024...
Section 2 (Fall):   ...&branch=fall-2024...
```

#### Auto-Open Notebooks

Direct students to specific content:
```
Week 1:  ...&urlpath=lab/tree/course-materials/week1/lecture.ipynb
Week 2:  ...&urlpath=lab/tree/course-materials/week2/lecture.ipynb
```

### Assignment Distribution Patterns

#### Pattern 1: Single Repository

```
course-repo/
├── lectures/
│   ├── week1.ipynb
│   └── week2.ipynb
└── assignments/
    ├── hw1.ipynb
    └── hw2.ipynb
```

**Links:**
- Lecture 1: `...urlpath=lab/tree/course-repo/lectures/week1.ipynb`
- Assignment 1: `...urlpath=lab/tree/course-repo/assignments/hw1.ipynb`

#### Pattern 2: Separate Repositories

```
lectures-repo/
assignments-repo/
datasets-repo/
```

**Benefits:**
- Fine-grained access control
- Different update schedules
- Cleaner organization

#### Pattern 3: Template Repository

Create assignment templates, students copy and modify:
```python
# In notebook: Provide instructions
# 1. Click nbgitpuller link to get template
# 2. File > Make a Copy
# 3. Rename to "firstname-lastname-hw1.ipynb"
# 4. Complete assignment
# 5. Download and submit
```

### Assignment Collection

#### Method 1: Manual Download

Instruct students:
1. Complete notebook
2. File → Download
3. Submit via LMS

#### Method 2: nbgrader (Advanced)

Install nbgrader for automated grading:
```dockerfile
# Add to Dockerfile.notebook
RUN pip install nbgrader
```

See: https://nbgrader.readthedocs.io/

#### Method 3: Script Collection

```bash
# Collect from volumes
docker run --rm \
    -v jupyterhub-user-student1:/student1:ro \
    -v "$PWD/submissions":/output \
    alpine \
    cp /student1/work/course-materials/assignments/hw1.ipynb /output/student1-hw1.ipynb
```

## Monitoring and Maintenance

### Check Server Status

```bash
# All services
docker compose ps

# Resource usage
docker stats

# Disk usage
docker system df
```

### View Logs

```bash
# Hub logs
docker compose logs -f hub

# User spawn logs
docker compose logs hub | grep "Spawning server for"

# Database logs
docker compose logs -f db
```

### User Activity Monitoring

**Active users:**
```bash
# Via admin panel: See "Running" servers

# Via command line:
docker ps | grep jupyter
```

**User login history:**
```bash
docker compose logs hub | grep "User logged in"
```

### Backup User Data

**Automated backup:**
```bash
# Run daily via cron
./scripts/backup-volumes.sh
```

**Cron job example (Linux/macOS):**
```bash
# Edit crontab
crontab -e

# Add daily 2 AM backup
0 2 * * * cd /path/to/JupyterHubClassroom && ./scripts/backup-volumes.sh
```

### Update Notebook Image

When adding packages or updating software:
```bash
# Rebuild image
docker build -f Dockerfile.notebook -t jupyterhub-notebook:latest .

# Restart hub
docker compose restart hub

# Users must stop/restart their servers to get new image
```

**Notify users via admin panel:**
1. Admin Panel → Broadcast Message (if available)
2. Or manually notify: "Please stop your server and restart to get updates"

## Best Practices

### Course Setup

**✅ DO:**
- Create private git repositories for assignments with solutions
- Use public repositories for general course materials
- Test nbgitpuller links before sharing with students
- Provide clear README.md in repositories
- Use semantic version tags for stability (`v1.0.0`, `v1.1.0`)

**❌ DON'T:**
- Include solutions in student-facing repositories
- Store sensitive data in git repositories
- Make breaking changes to `main` branch mid-semester
- Forget to test links from student perspective

### User Management

**✅ DO:**
- Approve users promptly (within 24 hours)
- Grant admin access sparingly (TAs, co-instructors only)
- Review admin panel weekly for issues
- Document admin procedures for TAs

**❌ DON'T:**
- Give admin access to students
- Leave pending registrations unreviewed
- Delete users without backup

### Resource Management

**✅ DO:**
- Set appropriate resource limits based on course needs
- Monitor system resources regularly
- Adjust idle timeout based on usage patterns
- Scale infrastructure proactively

**❌ DON'T:**
- Set limits too low (frustrates students)
- Set limits too high (risks server crash)
- Ignore resource warning signs

### Communication

**✅ DO:**
- Provide clear instructions for first login
- Share troubleshooting guide with students
- Announce maintenance windows in advance
- Test assignments before releasing

**❌ DON'T:**
- Assume students know how to use Jupyter
- Make unannounced changes during class time
- Skip testing assignment workflows

### Security

**✅ DO:**
- Change default passwords
- Use HTTPS in production
- Review user list regularly
- Keep backups off-server
- Update Docker images periodically

**❌ DON'T:**
- Share admin credentials
- Run without backups
- Expose to public internet without firewall
- Use default settings in production

## Troubleshooting Student Issues

### "I can't log in"

**Check:**
1. User approved in admin panel?
2. Correct username/password?
3. Account locked due to failed attempts? (wait 10 minutes)

**Fix:**
```bash
# Reset user password via admin panel
# Or via command line (advanced)
```

### "My server won't start"

**Check:**
1. Hub resource usage (`docker stats`)
2. Hub logs for errors
3. User's previous server still running?

**Fix:**
```bash
# Stop user's server via admin panel
# Or restart hub: docker compose restart hub
```

### "I lost my work"

**Check backup:**
```bash
# List recent backups
ls -lh backups/

# Extract user's work from backup
tar xzf backups/jupyterhub-backup-TIMESTAMP.tar.gz
cd jupyterhub-backup-TIMESTAMP/users
# Find user's files
```

### "nbgitpuller link doesn't work"

**Verify:**
1. Link format correct?
2. Repository public or accessible?
3. Branch name correct?
4. User logged in?

**Test:**
```bash
# Manual clone test
git clone https://github.com/your-org/course-materials
```

## Additional Resources

- **JupyterHub Documentation**: https://jupyterhub.readthedocs.io/
- **nbgitpuller Documentation**: https://nbgitpuller.readthedocs.io/
- **Jupyter Notebook Documentation**: https://jupyter-notebook.readthedocs.io/
- **Docker Documentation**: https://docs.docker.com/
- **PostgreSQL Documentation**: https://www.postgresql.org/docs/

## Support Contacts

For technical issues:
1. Check logs: `docker compose logs`
2. Review documentation in `docs/` directory
3. Contact system administrator
