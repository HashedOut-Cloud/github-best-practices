#!/bin/bash

# GitHub Repository Creator with Best Practice Defaults
# Usage: ./gh-repo-create-with-defaults.sh <repo-name> [--public|--private]

set -e

REPO_NAME="$1"
VISIBILITY="${2:---private}"  # Default to private

if [ -z "$REPO_NAME" ]; then
  echo "❌ Error: Repository name required"
  echo ""
  echo "Usage: $0 <repo-name> [--public|--private]"
  echo ""
  echo "Example:"
  echo "  $0 my-new-project --public"
  exit 1
fi

OWNER=$(gh api user --jq '.login')
FULL_REPO="$OWNER/$REPO_NAME"

echo "🚀 Creating repository with best practice defaults"
echo "=================================================="
echo "Repository: $FULL_REPO"
echo "Visibility: ${VISIBILITY/--/}"
echo ""

# Step 1: Create the repository
echo "📦 Step 1: Creating repository..."
gh repo create "$FULL_REPO" \
  "$VISIBILITY" \
  --description "Created with default best practices" \
  --add-readme
echo "  ✅ Repository created with 'main' as default branch"
echo ""

# Ensure default branch is set to 'main'
gh api -X PATCH repos/$FULL_REPO -f default_branch=main > /dev/null 2>&1 || true

# Wait a moment for GitHub to fully initialize the repo
sleep 2

# Step 2: Configure repository settings
echo "⚙️  Step 2: Configuring repository settings..."
gh api -X PATCH repos/$FULL_REPO \
  -f has_wiki=false \
  -f has_projects=false \
  -f allow_auto_merge=true \
  -f allow_update_branch=true \
  -f delete_branch_on_merge=true \
  -f squash_merge_commit_message="PR_BODY" \
  -f allow_squash_merge=true \
  -f allow_merge_commit=false \
  -f allow_rebase_merge=false > /dev/null 2>&1
echo "  ✅ Repository settings configured"
echo "     • Auto-delete branches: enabled"
echo "     • Auto-merge: enabled"
echo "     • Branch updates: enabled"
echo "     • Squash merge only: enabled"
echo "     • Wiki/Projects: disabled"
echo ""

# Step 3: Set up branch protection
echo "🛡️  Step 3: Setting up branch protection..."
gh api -X PUT repos/$FULL_REPO/branches/main/protection \
  --input - > /dev/null 2>&1 <<EOF
{
  "required_status_checks": null,
  "enforce_admins": true,
  "required_pull_request_reviews": null,
  "restrictions": null,
  "required_linear_history": true,
  "allow_force_pushes": false,
  "allow_deletions": false,
  "required_conversation_resolution": true,
  "lock_branch": false,
  "allow_fork_syncing": false
}
EOF
echo "  ✅ Branch protection enabled"
echo "     • Linear history: required"
echo "     • Conversation resolution: required"
echo "     • Force pushes: blocked"
echo "     • Branch deletion: blocked"
echo ""

# Step 4: Enable security features (best effort)
echo "🔐 Step 4: Enabling security features..."
if [ "$VISIBILITY" == "--private" ]; then
  gh repo edit $FULL_REPO --enable-secret-scanning 2>&1 | grep -q "enabled" && \
    echo "  ✅ Secret scanning enabled" || \
    echo "  ℹ️  Secret scanning not available (requires GitHub Advanced Security)"
  
  gh repo edit $FULL_REPO --enable-secret-scanning-push-protection 2>&1 | grep -q "enabled" && \
    echo "  ✅ Push protection enabled" || \
    echo "  ℹ️  Push protection not available"
else
  echo "  ℹ️  Secret scanning requires GitHub Advanced Security for public repos"
fi
echo ""

# Step 5: Clone the repository locally
echo "📥 Step 5: Cloning repository..."
CLONE_DIR="${PWD}/${REPO_NAME}"
if [ -d "$CLONE_DIR" ]; then
  echo "  ⚠️  Directory $CLONE_DIR already exists, skipping clone"
else
  gh repo clone $FULL_REPO "$CLONE_DIR"
  echo "  ✅ Repository cloned to $CLONE_DIR"
fi
echo ""

echo "=================================================="
echo "✅ Repository setup complete!"
echo ""
echo "Next steps:"
echo "  cd $REPO_NAME"
echo "  # Add your code"
echo "  git add ."
echo "  git commit -m 'feat: initial commit'"
echo "  git push"
echo ""
echo "Repository URL: https://github.com/$FULL_REPO"
echo ""
