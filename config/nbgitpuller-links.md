# nbgitpuller Link Templates

Template for generating nbgitpuller links to distribute course materials to students.

## Link Generator

Use the official link generator: https://nbgitpuller.readthedocs.io/en/latest/link.html

## Link Structure

```
http://<jupyterhub-url>/hub/user-redirect/git-pull?repo=<git-repo-url>&branch=<branch>&urlpath=<path-to-open>
```

### Parameters

- `repo`: URL to your git repository (GitHub, GitLab, Bitbucket, etc.)
- `branch`: Git branch to clone (usually `main` or `master`)
- `urlpath`: Path within JupyterLab to open after cloning
  - For JupyterLab: `lab/tree/<repo-name>/<path-to-file>`
  - For Classic Notebook: `tree/<repo-name>/<path-to-file>`
  - For directory: `lab/tree/<repo-name>/`

## Example Links

### Example 1: Open Entire Repository

**Repository**: https://github.com/your-org/data-science-101
**Branch**: main
**Action**: Open repository root in JupyterLab

**Link**:
```
http://localhost:8000/hub/user-redirect/git-pull?repo=https://github.com/your-org/data-science-101&branch=main&urlpath=lab/tree/data-science-101/
```

### Example 2: Open Specific Notebook

**Repository**: https://github.com/your-org/python-course
**Branch**: main
**File**: `week1/intro-to-python.ipynb`

**Link**:
```
http://localhost:8000/hub/user-redirect/git-pull?repo=https://github.com/your-org/python-course&branch=main&urlpath=lab/tree/python-course/week1/intro-to-python.ipynb
```

### Example 3: Weekly Lecture Series

**Course Repository**: https://github.com/your-org/stats-course

**Week 1 Lecture**:
```
http://localhost:8000/hub/user-redirect/git-pull?repo=https://github.com/your-org/stats-course&branch=main&urlpath=lab/tree/stats-course/lectures/week1.ipynb
```

**Week 2 Lecture**:
```
http://localhost:8000/hub/user-redirect/git-pull?repo=https://github.com/your-org/stats-course&branch=main&urlpath=lab/tree/stats-course/lectures/week2.ipynb
```

**Week 1 Assignment**:
```
http://localhost:8000/hub/user-redirect/git-pull?repo=https://github.com/your-org/stats-course&branch=main&urlpath=lab/tree/stats-course/assignments/hw1.ipynb
```

### Example 4: Multiple Courses

**Course A**:
```
http://localhost:8000/hub/user-redirect/git-pull?repo=https://github.com/your-org/intro-python&branch=main&urlpath=lab/tree/intro-python/
```

**Course B**:
```
http://localhost:8000/hub/user-redirect/git-pull?repo=https://github.com/your-org/advanced-ml&branch=main&urlpath=lab/tree/advanced-ml/
```

### Example 5: Different Branches for Different Sections

**Section 1 (Morning)**:
```
http://localhost:8000/hub/user-redirect/git-pull?repo=https://github.com/your-org/course&branch=section-morning&urlpath=lab/tree/course/
```

**Section 2 (Afternoon)**:
```
http://localhost:8000/hub/user-redirect/git-pull?repo=https://github.com/your-org/course&branch=section-afternoon&urlpath=lab/tree/course/
```

## Best Practices

### Repository Organization

**Good structure:**
```
course-repo/
├── README.md                    # Course overview
├── syllabus.md                  # Course syllabus
├── lectures/
│   ├── week1-intro.ipynb
│   ├── week2-data-types.ipynb
│   └── week3-functions.ipynb
├── assignments/
│   ├── hw1-basics.ipynb
│   ├── hw2-loops.ipynb
│   └── hw3-functions.ipynb
├── labs/
│   ├── lab1.ipynb
│   └── lab2.ipynb
├── data/
│   ├── dataset1.csv
│   └── dataset2.json
├── images/
│   └── diagrams/
└── solutions/                   # Private branch or repo
    ├── hw1-solution.ipynb
    └── hw2-solution.ipynb
```

### Link Naming Convention

Create descriptive links for your LMS or website:

```html
<!-- Canvas/Blackboard/Moodle Module -->
<h3>Week 1: Introduction to Python</h3>
<a href="http://localhost:8000/hub/user-redirect/git-pull?repo=https://github.com/your-org/course&branch=main&urlpath=lab/tree/course/lectures/week1-intro.ipynb">
  📖 Week 1 Lecture
</a>
<a href="http://localhost:8000/hub/user-redirect/git-pull?repo=https://github.com/your-org/course&branch=main&urlpath=lab/tree/course/assignments/hw1-basics.ipynb">
  📝 Assignment 1
</a>
```

### Testing Links

Before sharing with students:

1. **Click link yourself** - Verify it works as expected
2. **Check in incognito mode** - Simulates student first-time experience
3. **Test after repository update** - Ensure updates merge properly
4. **Share with TA first** - Get second opinion on usability

## URL Encoding

Special characters in URLs must be encoded:

| Character | Encoded |
|-----------|---------|
| Space     | `%20`   |
| `?`       | `%3F`   |
| `&`       | `%26`   |
| `#`       | `%23`   |

**Example with spaces**:
```
Original: week 1/lecture notes.ipynb
Encoded:  week%201/lecture%20notes.ipynb
```

Most git hosting services automatically handle encoding, but be aware if constructing links manually.

## Troubleshooting

### Link Doesn't Work

**Check:**
- Repository is public or accessible
- Branch name is correct (`main` vs `master`)
- File path is correct (case-sensitive)
- URL is properly encoded

**Test repository access:**
```bash
git clone https://github.com/your-org/course-repo.git
```

### Students See Empty Folder

**Likely cause**: Wrong branch or path

**Fix**: Verify in git repository that branch and files exist

### Merge Conflicts

**Rare but possible**: Student made changes to same lines instructor updated

**Student fix**:
1. Make backup copy of their notebook
2. Delete repository folder in JupyterHub
3. Click nbgitpuller link again (fresh clone)
4. Manually merge their work back in

## Advanced Usage

### Auto-Open and Auto-Execute

**Auto-open specific notebook** (already covered above):
```
...&urlpath=lab/tree/course-repo/notebook.ipynb
```

**Note**: Auto-execution requires RISE extension (not included by default)

### Private Repositories

For private repositories, students need:
1. Git credentials configured in JupyterHub
2. Or: Deploy keys/tokens configured
3. Or: Make repository public during course

**Not recommended** for classroom use - adds complexity.

### Submodules

If your repository uses git submodules:
```bash
# In your repository
git submodule add https://github.com/other-org/datasets.git data/datasets
```

nbgitpuller will clone submodules automatically.

## Link Management

### Centralized Link Document

Create a single document with all course links:

**`course-links.md`:**
```markdown
# Course Materials - Fall 2024

## Week 1: Introduction
- [Lecture](http://localhost:8000/hub/user-redirect/git-pull?repo=...)
- [Assignment 1](http://localhost:8000/hub/user-redirect/git-pull?repo=...)

## Week 2: Data Types
- [Lecture](http://localhost:8000/hub/user-redirect/git-pull?repo=...)
- [Assignment 2](http://localhost:8000/hub/user-redirect/git-pull?repo=...)
```

### Spreadsheet Tracker

| Week | Topic | Lecture Link | Assignment Link | Due Date |
|------|-------|--------------|-----------------|----------|
| 1    | Intro | [Link](...)  | [Link](...)     | 9/15     |
| 2    | Data  | [Link](...)  | [Link](...)     | 9/22     |

## Help

- **nbgitpuller Documentation**: https://nbgitpuller.readthedocs.io/
- **Link Generator**: https://nbgitpuller.readthedocs.io/en/latest/link.html
- **GitHub Guides**: https://guides.github.com/
