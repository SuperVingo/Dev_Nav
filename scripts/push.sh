
#!/usr/bin/env bash

set -euo pipefail

# Move to repository root
ROOT_DIR="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
cd "$ROOT_DIR"

# Validate commit message
if [ "$#" -eq 0 ]; then
    echo "Usage: $0 \"commit message\""
    exit 1
fi

COMMIT_MESSAGE="$*"

# Detect current branch
BRANCH="$(git branch --show-current)"

if [ -z "$BRANCH" ]; then
    echo "[ERROR] Detached HEAD state."
    exit 1
fi

echo "========================================"
echo " DevNav OS - Git Push"
echo "========================================"
echo "Branch : $BRANCH"
echo "Message: $COMMIT_MESSAGE"
echo "========================================"

# Stage changes
echo "[1/4] Staging changes..."
git add -A

# Commit changes
echo "[2/4] Committing changes..."

if git diff --cached --quiet; then
    echo "[INFO] No changes to commit."
else
    git diff --cached --stat
    git diff --cached --name-status

    read -r -p "Proceed with commit? [y/N] " CONFIRM

    if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
        echo "[INFO] Commit cancelled."
        exit 0
    fi

    git commit -m "$COMMIT_MESSAGE"
fi

# Push commits
echo "[3/4] Pushing to origin/$BRANCH..."
git push -u origin "$BRANCH"

# Verify status
echo "[4/4] Checking repository status..."
git status --short

echo "========================================"
echo " Git push completed successfully."
echo "========================================"
