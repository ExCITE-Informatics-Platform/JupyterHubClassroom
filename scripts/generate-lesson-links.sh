#!/bin/bash

# ================================================
# Generate nbgitpuller Links for Course Repository
# ================================================
# Automatically generates nbgitpuller links based on .env configuration
# Outputs HTML file with all lesson links for easy distribution

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo -e "${GREEN}================================================${NC}"
echo -e "${GREEN}nbgitpuller Link Generator${NC}"
echo -e "${GREEN}================================================${NC}"
echo

# Load environment variables
if [ -f "$PROJECT_ROOT/.env" ]; then
    echo -e "${GREEN}✓${NC} Loading configuration from .env"
    # Export variables from .env
    export $(grep -v '^#' "$PROJECT_ROOT/.env" | xargs)
else
    echo -e "${YELLOW}⚠${NC}  .env file not found, using defaults"
fi

# Configuration with defaults
JUPYTERHUB_BASE_URL=${JUPYTERHUB_BASE_URL:-"http://localhost:8000"}
COURSE_REPO_URL=${COURSE_REPO_URL:-"https://github.com/ultraub/InformaticsLessons.git"}
COURSE_REPO_BRANCH=${COURSE_REPO_BRANCH:-"main"}
COURSE_REPO_NAME=${COURSE_REPO_NAME:-"InformaticsLessons"}

echo
echo "Configuration:"
echo "  JupyterHub URL: $JUPYTERHUB_BASE_URL"
echo "  Repository: $COURSE_REPO_URL"
echo "  Branch: $COURSE_REPO_BRANCH"
echo "  Repository Name: $COURSE_REPO_NAME"
echo

# Detect local repository path
LOCAL_REPO_PATH="$PROJECT_ROOT/../$COURSE_REPO_NAME"

if [ -d "$LOCAL_REPO_PATH" ]; then
    echo -e "${GREEN}✓${NC} Found local repository at: $LOCAL_REPO_PATH"
    REPO_PATH="$LOCAL_REPO_PATH"
else
    # Try cloning temporarily
    echo -e "${YELLOW}⚠${NC}  Local repository not found, attempting to clone..."
    TEMP_DIR=$(mktemp -d)
    REPO_PATH="$TEMP_DIR/$COURSE_REPO_NAME"

    if git clone --depth 1 --branch "$COURSE_REPO_BRANCH" "$COURSE_REPO_URL" "$REPO_PATH" 2>/dev/null; then
        echo -e "${GREEN}✓${NC} Successfully cloned repository"
        CLEANUP_TEMP=true
    else
        echo -e "${RED}✗${NC} Failed to clone repository"
        echo "Please ensure the repository URL is correct and accessible"
        exit 1
    fi
fi

# Find all Jupyter notebooks
echo
echo "Scanning for Jupyter notebooks..."
NOTEBOOKS=$(find "$REPO_PATH" -maxdepth 1 -name "*.ipynb" -type f | sort)

if [ -z "$NOTEBOOKS" ]; then
    echo -e "${RED}✗${NC} No Jupyter notebooks found in repository"
    exit 1
fi

NOTEBOOK_COUNT=$(echo "$NOTEBOOKS" | wc -l | tr -d ' ')
echo -e "${GREEN}✓${NC} Found $NOTEBOOK_COUNT notebook(s)"

# URL encoding function
urlencode() {
    local string="${1}"
    local strlen=${#string}
    local encoded=""
    local pos c o

    for (( pos=0 ; pos<strlen ; pos++ )); do
        c=${string:$pos:1}
        case "$c" in
            [-_.~a-zA-Z0-9] ) o="${c}" ;;
            * ) printf -v o '%%%02x' "'$c"
        esac
        encoded+="${o}"
    done
    echo "${encoded}"
}

# Generate output file
OUTPUT_FILE="$PROJECT_ROOT/config/generated-lesson-links.html"
OUTPUT_MD="$PROJECT_ROOT/config/generated-lesson-links.md"

# Start HTML file
cat > "$OUTPUT_FILE" << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Course Material Links</title>
    <style>
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
            max-width: 900px;
            margin: 40px auto;
            padding: 20px;
            line-height: 1.6;
            color: #333;
        }
        h1 {
            color: #F37726;
            border-bottom: 3px solid #F37726;
            padding-bottom: 10px;
        }
        h2 {
            color: #444;
            margin-top: 30px;
        }
        .lesson-card {
            border: 1px solid #ddd;
            border-radius: 8px;
            padding: 20px;
            margin: 15px 0;
            background: #f9f9f9;
            transition: box-shadow 0.3s;
        }
        .lesson-card:hover {
            box-shadow: 0 4px 8px rgba(0,0,0,0.1);
        }
        .lesson-title {
            font-size: 1.2em;
            font-weight: bold;
            color: #333;
            margin-bottom: 10px;
        }
        .btn-jupyter {
            display: inline-block;
            background-color: #F37726;
            color: white;
            padding: 12px 24px;
            text-decoration: none;
            border-radius: 5px;
            font-weight: 500;
            transition: background-color 0.3s;
        }
        .btn-jupyter:hover {
            background-color: #E56716;
        }
        .copy-btn {
            display: inline-block;
            background-color: #6c757d;
            color: white;
            padding: 8px 16px;
            text-decoration: none;
            border-radius: 4px;
            font-size: 0.9em;
            margin-left: 10px;
            cursor: pointer;
            border: none;
        }
        .copy-btn:hover {
            background-color: #5a6268;
        }
        .url-display {
            background: #f4f4f4;
            padding: 10px;
            border-radius: 4px;
            font-family: monospace;
            font-size: 0.85em;
            word-break: break-all;
            margin-top: 10px;
            color: #666;
        }
        .info-box {
            background: #e7f3ff;
            border-left: 4px solid #2196F3;
            padding: 15px;
            margin: 20px 0;
        }
        .all-lessons {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 30px;
            border-radius: 8px;
            margin: 30px 0;
            text-align: center;
        }
        .all-lessons h2 {
            color: white;
            margin-top: 0;
        }
        .btn-all-lessons {
            background-color: white;
            color: #667eea;
            font-weight: bold;
        }
        .btn-all-lessons:hover {
            background-color: #f0f0f0;
            color: #764ba2;
        }
    </style>
</head>
<body>
EOF

# Add title and info
cat >> "$OUTPUT_FILE" << EOF
    <h1>📚 Course Material Links</h1>

    <div class="info-box">
        <strong>Generated from:</strong><br>
        Repository: <code>$COURSE_REPO_URL</code><br>
        Branch: <code>$COURSE_REPO_BRANCH</code><br>
        JupyterHub: <code>$JUPYTERHUB_BASE_URL</code>
    </div>

    <div class="all-lessons">
        <h2>🚀 Open All Course Materials</h2>
        <p>Click below to access the entire course repository in JupyterHub</p>
        <a class="btn-jupyter btn-all-lessons" href="$JUPYTERHUB_BASE_URL/hub/user-redirect/git-pull?repo=$COURSE_REPO_URL&branch=$COURSE_REPO_BRANCH&urlpath=lab/tree/$COURSE_REPO_NAME/">
            Open Full Repository
        </a>
    </div>

    <h2>📓 Individual Lessons</h2>
EOF

# Start Markdown file
cat > "$OUTPUT_MD" << EOF
# Course Material Links - Generated

**Generated from:**
- Repository: \`$COURSE_REPO_URL\`
- Branch: \`$COURSE_REPO_BRANCH\`
- JupyterHub: \`$JUPYTERHUB_BASE_URL\`

## All Course Materials

[🚀 Open Full Repository]($JUPYTERHUB_BASE_URL/hub/user-redirect/git-pull?repo=$COURSE_REPO_URL&branch=$COURSE_REPO_BRANCH&urlpath=lab/tree/$COURSE_REPO_NAME/)

## Individual Lessons

EOF

# Process each notebook
echo
echo "Generating links..."
while IFS= read -r notebook_path; do
    # Get filename
    filename=$(basename "$notebook_path")
    # Remove .ipynb extension for display name
    display_name="${filename%.ipynb}"
    # Clean up display name (replace underscores with spaces)
    display_name=$(echo "$display_name" | sed 's/_/ /g')

    # URL encode the filename
    encoded_filename=$(urlencode "$filename")

    # Generate nbgitpuller URL
    nbgitpuller_url="$JUPYTERHUB_BASE_URL/hub/user-redirect/git-pull?repo=$COURSE_REPO_URL&branch=$COURSE_REPO_BRANCH&urlpath=lab/tree/$COURSE_REPO_NAME/$encoded_filename"

    echo "  - $display_name"

    # Add to HTML
    cat >> "$OUTPUT_FILE" << EOF

    <div class="lesson-card">
        <div class="lesson-title">$display_name</div>
        <a class="btn-jupyter" href="$nbgitpuller_url" target="_blank">
            🚀 Launch in JupyterHub
        </a>
        <button class="copy-btn" onclick="navigator.clipboard.writeText('$nbgitpuller_url')">
            📋 Copy Link
        </button>
        <div class="url-display">$nbgitpuller_url</div>
    </div>
EOF

    # Add to Markdown
    cat >> "$OUTPUT_MD" << EOF
### $display_name

**Link:** [$display_name]($nbgitpuller_url)

\`\`\`
$nbgitpuller_url
\`\`\`

---

EOF

done <<< "$NOTEBOOKS"

# Close HTML file
cat >> "$OUTPUT_FILE" << 'EOF'

    <script>
        // Add copy confirmation
        document.querySelectorAll('.copy-btn').forEach(btn => {
            btn.addEventListener('click', function() {
                const originalText = this.textContent;
                this.textContent = '✓ Copied!';
                setTimeout(() => {
                    this.textContent = originalText;
                }, 2000);
            });
        });
    </script>
</body>
</html>
EOF

# Cleanup temporary directory if created
if [ "$CLEANUP_TEMP" = true ]; then
    rm -rf "$TEMP_DIR"
fi

echo
echo -e "${GREEN}================================================${NC}"
echo -e "${GREEN}✓ Successfully generated lesson links!${NC}"
echo -e "${GREEN}================================================${NC}"
echo
echo "Output files:"
echo "  HTML: $OUTPUT_FILE"
echo "  Markdown: $OUTPUT_MD"
echo
echo "Next steps:"
echo "  1. Open $OUTPUT_FILE in a browser to view all links"
echo "  2. Share links with students via LMS or email"
echo "  3. For production, update JUPYTERHUB_BASE_URL in .env"
echo
