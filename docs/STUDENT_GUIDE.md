# JupyterHub Classroom - Student Guide

Welcome! This guide will help you get started with JupyterHub and Jupyter notebooks for your coursework.

## Table of Contents

- [Getting Started](#getting-started)
- [Using Jupyter Notebooks](#using-jupyter-notebooks)
- [Course Materials](#course-materials)
- [Saving Your Work](#saving-your-work)
- [Troubleshooting](#troubleshooting)

## Getting Started

### First Time Setup

#### Step 1: Create Account

1. Visit: `http://localhost:8000` (or the URL provided by your instructor)
2. Click **"Sign Up"**
3. Fill in:
   - Username (no spaces, lowercase recommended)
   - Password (minimum 8 characters)
   - Email (optional, but recommended)
4. Click **"Sign Up"**
5. Wait for approval from your instructor (usually within 24 hours)

#### Step 2: Log In

1. Visit the JupyterHub URL
2. Enter your username and password
3. Click **"Sign In"**
4. Wait while your personal server starts (first time takes ~30 seconds)

#### Step 3: Explore Interface

You'll see **JupyterLab**, which has:
- **Left sidebar**: File browser, running kernels, table of contents
- **Main area**: Your notebooks and files
- **Top menu**: File operations, edit tools, help

### Logging Out

1. Click **"File" → "Hub Control Panel"**
2. Click **"Stop My Server"** (optional, saves resources)
3. Click **"Logout"**

**Note**: Your server stops automatically after 1 hour of inactivity.

## Using Jupyter Notebooks

### What is a Jupyter Notebook?

A notebook is an interactive document containing:
- **Code cells**: Run Python code
- **Markdown cells**: Write explanations, notes, equations
- **Output cells**: See results, graphs, tables

### Creating a New Notebook

1. Click **"+" button** (top left) or **File → New → Notebook**
2. Select kernel: **Python 3** (usually auto-selected)
3. Rename: Right-click notebook tab → **Rename**

### Running Code

**Run single cell:**
- Click cell, press **Shift+Enter** (runs and moves to next cell)
- Or press **Ctrl+Enter** (runs and stays on same cell)
- Or click **▶ Run** button (top toolbar)

**Run all cells:**
- **Run → Run All Cells**

**Example:**
```python
# This is a code cell
name = "Student"
print(f"Hello, {name}!")

# Output appears below the cell:
# Hello, Student!
```

### Markdown Cells

**Create text cell:**
1. Click cell
2. Change dropdown from "Code" to "Markdown"
3. Type your text
4. Press **Shift+Enter** to render

**Markdown examples:**
```markdown
# Heading 1
## Heading 2
**bold text**
*italic text*
- Bullet point
1. Numbered list
[link text](https://example.com)
```

### Keyboard Shortcuts

**Command mode** (cell border blue, press Esc):
- `A`: Insert cell above
- `B`: Insert cell below
- `D D`: Delete cell (press D twice)
- `M`: Change to Markdown cell
- `Y`: Change to Code cell
- `Shift+Enter`: Run cell and move to next

**Edit mode** (cell border green, press Enter):
- `Tab`: Code completion
- `Shift+Tab`: Show function help
- `Ctrl+/`: Toggle comment

**Full shortcut list**: Help → Keyboard Shortcuts

### Saving Your Work

**Auto-save:**
- Notebooks auto-save every 2 minutes
- Look for "(autosaved)" in file menu

**Manual save:**
- **Ctrl+S** or **Cmd+S**
- Or File → Save Notebook

## Course Materials

### Accessing Course Materials (nbgitpuller)

Your instructor will share links that automatically load course materials.

**Click link → Materials appear in your workspace**

**Example workflow:**
1. Instructor posts link: "Week 1 Lecture Materials"
2. You click link
3. Materials appear in `/work/course-materials/` folder
4. Specific notebook opens automatically

### Updating Course Materials

**When instructor updates materials:**
1. Click the same nbgitpuller link again
2. Your work is preserved, new files are added
3. Updated files merge with your changes

**Your changes are safe!** nbgitpuller intelligently merges updates.

### Organizing Your Work

**Recommended structure:**
```
/work/
├── course-materials/    # Instructor materials (via nbgitpuller)
├── assignments/         # Your assignment copies
├── projects/            # Your personal projects
└── data/                # Datasets you upload
```

**Working with assignments:**
1. Open assignment from `course-materials/`
2. **File → Make a Copy**
3. Rename: `firstname-lastname-assignment1.ipynb`
4. Work on your copy (not the original)
5. Save regularly

## Saving Your Work

### All Your Files Persist

- Everything in `/work/` is saved permanently
- Survives logout, server restart, and system updates
- Your files are backed up regularly by instructors

### Downloading Files

**Download single file:**
1. Right-click file in file browser
2. Select **"Download"**
3. File saves to your computer's Downloads folder

**Download multiple files:**
1. Select files (Ctrl+Click or Cmd+Click)
2. Right-click → **"Download"**
3. Creates a .zip file

**Download notebook as PDF:**
1. Open notebook
2. **File → Save and Export Notebook As... → PDF**

### Uploading Files

**Upload from your computer:**
1. Click **↑ Upload** button (top of file browser)
2. Select file(s)
3. Files appear in current directory

**Upload datasets:**
1. Create `/work/data/` folder
2. Upload data files there
3. Reference in notebooks: `pd.read_csv('/home/jovyan/work/data/mydata.csv')`

### Submitting Assignments

**Method 1: Download and submit via LMS**
1. Complete assignment
2. Download notebook (.ipynb file)
3. Upload to Canvas/Blackboard/Moodle

**Method 2: Direct submission (if instructor provides link)**
- Follow instructor-specific submission instructions

## Working with Data

### Loading Data

**From uploaded file:**
```python
import pandas as pd

# File in /work/data/
df = pd.read_csv('/home/jovyan/work/data/dataset.csv')
```

**From URL:**
```python
url = "https://example.com/data.csv"
df = pd.read_csv(url)
```

**From course materials:**
```python
# If instructor provided data in repository
df = pd.read_csv('../course-materials/data/dataset.csv')
```

### Visualizing Data

```python
import matplotlib.pyplot as plt

df['column'].hist()
plt.title('Distribution')
plt.show()
```

### Saving Results

```python
# Save processed data
df_clean.to_csv('/home/jovyan/work/results.csv', index=False)

# Save plot
plt.savefig('/home/jovyan/work/plot.png')
```

## Troubleshooting

### Can't Log In

**Problem**: Login page shows error

**Solutions:**
- Check username and password (case-sensitive)
- Wait if account is pending instructor approval
- Contact instructor if problem persists
- Try incognito/private browsing mode

### Server Won't Start

**Problem**: Spinning wheel after login

**Solutions:**
- Wait 1-2 minutes (first start takes time)
- Refresh page
- Log out and log back in
- Contact instructor if stuck for >5 minutes

### Notebook Won't Run

**Problem**: Code cells show `[*]` forever

**Solutions:**
- Check for infinite loops in your code
- Restart kernel: **Kernel → Restart Kernel**
- If still stuck: Log out, stop server, log back in

### Lost Work

**Problem**: Can't find your files

**Solutions:**
- Check `/work/` folder in file browser
- Look in Trash (file browser bottom left)
- Files are backed up - contact instructor
- Remember: Always make copies of assignments!

### Kernel Died

**Problem**: "Kernel died" message appears

**Solutions:**
- Restart kernel: **Kernel → Restart Kernel**
- Check for memory-intensive operations
- Reduce data size or simplify code
- Contact instructor if recurring

### Out of Memory

**Problem**: Kernel crashes with large datasets

**Solutions:**
- Load data in chunks:
  ```python
  for chunk in pd.read_csv('large.csv', chunksize=10000):
      process(chunk)
  ```
- Use fewer features:
  ```python
  df = pd.read_csv('data.csv', usecols=['col1', 'col2'])
  ```
- Sample data for testing:
  ```python
  df_sample = df.sample(1000)
  ```

### Can't Upload Files

**Problem**: Upload button doesn't work

**Solutions:**
- Check file size (<100MB recommended)
- Try different browser
- Upload via URL instead:
  ```python
  !wget https://example.com/file.csv -O /home/jovyan/work/file.csv
  ```

### Packages Missing

**Problem**: `ModuleNotFoundError: No module named 'package'`

**Solutions:**
- Check package name spelling
- Common packages are pre-installed
- For additional packages (with instructor permission):
  ```python
  !pip install --user package-name
  ```
- Restart kernel after installation

## Best Practices

### ✅ DO:

- **Save frequently**: Don't rely solely on auto-save
- **Make copies**: Always copy assignment templates
- **Document code**: Add comments explaining your work
- **Test incrementally**: Run cells as you write
- **Back up important work**: Download to your computer
- **Start early**: Don't wait until deadline to access server

### ❌ DON'T:

- Edit original course materials directly
- Delete `/work/course-materials/` folder
- Share your JupyterHub password
- Wait until last minute (server could be busy)
- Ignore kernel restart prompts
- Forget to download finished assignments

## Getting Help

### Built-in Help

**Function help:**
```python
# Show function documentation
help(print)

# Or in Jupyter:
?print

# Detailed help:
??print
```

**Package documentation:**
- **Help → Jupyter Reference**
- **Help → Markdown Reference**

### External Resources

- **Jupyter Documentation**: https://jupyter.org/documentation
- **Python Tutorial**: https://docs.python.org/3/tutorial/
- **Pandas Documentation**: https://pandas.pydata.org/docs/
- **Matplotlib Gallery**: https://matplotlib.org/stable/gallery/

### Contact Your Instructor

If you encounter problems:
1. Try troubleshooting steps above
2. Check course discussion forum
3. Ask instructor during office hours
4. Email instructor with:
   - Screenshot of error
   - Description of what you were doing
   - Your username (not password!)

## Tips for Success

1. **Start assignments early** - Gives time to get help
2. **Keep notebooks organized** - Use clear names and folders
3. **Document your work** - Future you will thank current you
4. **Test frequently** - Catch errors early
5. **Back up regularly** - Download important files to your computer
6. **Restart kernel when stuck** - Clears memory and variables
7. **Read error messages** - They often explain the problem
8. **Ask questions** - Instructors and TAs are here to help!

---

**Welcome to JupyterHub! Happy coding! 🚀**
