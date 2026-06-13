#!/bin/bash

# Repository Settings Optimizer
# Applies best practices for any GitHub repository
# Usage: ./apply-repo-settings.sh [owner/repo]

REPO="${1:-restlessankyyy/my-portfolio-app}"

echo "🔧 Applying recommended repository settings for $REPO"
echo "=================================================="
echo ""

# 1. Disable unused features (Wiki, Projects)
echo "📝 Step 1: Disabling unused features..."
gh api -X PATCH repos/$REPO \
  -f has_wiki=false \
  -f has_projects=false > /dev/null 2>&1
if [ $? -eq 0 ]; then
  echo "  ✅ Wiki and Projects disabled"
else
  echo "  ⚠️  Failed to disable wiki/projects"
fi
echo ""

# 2. Enable auto-merge for convenience
echo "🔀 Step 2: Enabling auto-merge..."
gh api -X PATCH repos/$REPO \
  -f allow_auto_merge=true > /dev/null 2>&1
if [ $? -eq 0 ]; then
  echo "  ✅ Auto-merge enabled"
else
  echo "  ⚠️  Failed to enable auto-merge"
fi
echo ""

# 3. Allow updating PR branches
echo "🔄 Step 3: Allowing branch updates..."
gh api -X PATCH repos/$REPO \
  -f allow_update_branch=true > /dev/null 2>&1
if [ $? -eq 0 ]; then
  echo "  ✅ Branch updates enabled"
else
  echo "  ⚠️  Failed to enable branch updates"
fi
echo ""

# 4. Configure squash merge to use PR body
echo "📋 Step 4: Configuring squash merge message..."
gh api -X PATCH repos/$REPO \
  -f squash_merge_commit_message="PR_BODY" > /dev/null 2>&1
if [ $? -eq 0 ]; then
  echo "  ✅ Squash merge will use PR body"
else
  echo "  ⚠️  Failed to configure squash merge message"
fi
echo ""

# 5. Update branch protection rules
echo "🛡️  Step 5: Updating branch protection..."
gh api -X PUT repos/$REPO/branches/main/protection \
  --input - > /dev/null 2>&1 <<EOF
{
  "required_status_checks": {
    "strict": true,
    "contexts": [
      "🔍 Code Quality",
      "🧪 Tests",
      "🏗️ Terraform Validation",
      "🛡️ Security Scan",
      "📦 Build"
    ]
  },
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
if [ $? -eq 0 ]; then
  echo "  ✅ Branch protection rules updated"
  echo "     - Linear history required"
  echo "     - Conversation resolution required"
  echo "     - Admins must follow rules"
else
  echo "  ⚠️  Failed to update branch protection"
fi
echo ""

# 6. Enable security features (best effort - may fail on public repos without GitHub Advanced Security)
echo "🔐 Step 6: Enabling security features..."
gh repo edit $REPO --enable-secret-scanning 2>&1 | grep -q "enabled" && echo "  ✅ Secret scanning enabled" || echo "  ⚠️  Secret scanning requires GitHub Advanced Security (paid feature for public repos)"
gh repo edit $REPO --enable-secret-scanning-push-protection 2>&1 | grep -q "enabled" && echo "  ✅ Push protection enabled" || echo "  ℹ️  Push protection requires secret scanning"
echo ""

echo "=================================================="
echo "✅ Configuration complete!"
echo ""
echo "Summary of changes:"
echo "  • Disabled unused Wiki and Projects"
echo "  • Enabled auto-merge for approved PRs"
echo "  • Allowed updating PR branches from base"
echo "  • Configured squash merge to use PR body"
echo "  • Enforced linear history on main"
echo "  • Required conversation resolution before merge"
echo "  • Admins must follow branch protection rules"
echo "  • Security scanning (if available for your plan)"
echo ""
