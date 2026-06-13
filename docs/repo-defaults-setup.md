# Setting Default Repository Settings for Future Repos

## Overview
Since you have a personal GitHub account (not an organization), there are several strategies to apply consistent settings to all future repositories.

---

## Option 1: Shell Function (Recommended ⭐)

Add this function to your `~/.zshrc` to create new repos with defaults automatically:

```bash
# GitHub repository creator with best practice defaults
gh-repo-new() {
  local repo_name="$1"
  local visibility="${2:---private}"
  
  if [ -z "$repo_name" ]; then
    echo "Usage: gh-repo-new <repo-name> [--public|--private]"
    return 1
  fi
  
  local owner=$(gh api user --jq '.login')
  local full_repo="$owner/$repo_name"
  
  echo "🚀 Creating $full_repo with best practices..."
  
  # Create repo
  gh repo create "$full_repo" "$visibility" --add-readme
  sleep 2
  
  # Apply settings
  gh api -X PATCH repos/$full_repo \
    -f has_wiki=false \
    -f has_projects=false \
    -f allow_auto_merge=true \
    -f allow_update_branch=true \
    -f delete_branch_on_merge=true \
    -f squash_merge_commit_message="PR_BODY" \
    -f allow_squash_merge=true \
    -f allow_merge_commit=false \
    -f allow_rebase_merge=false > /dev/null
  
  # Set branch protection
  gh api -X PUT repos/$full_repo/branches/main/protection \
    -f required_linear_history=true \
    -f required_conversation_resolution=true \
    -f enforce_admins=true \
    -f allow_force_pushes=false \
    -f allow_deletions=false \
    -f restrictions=null > /dev/null
  
  # Clone
  gh repo clone $full_repo
  
  echo "✅ Repository ready: https://github.com/$full_repo"
}
```

### Usage:
```bash
# After adding to ~/.zshrc, reload:
source ~/.zshrc

# Create new repos:
gh-repo-new my-awesome-project --public
gh-repo-new secret-project --private
```

---

## Option 2: Executable Script

Use the created script for any new repo:

```bash
# Make executable (one time)
chmod +x scripts/gh-repo-create-with-defaults.sh

# Create new repos
./scripts/gh-repo-create-with-defaults.sh my-new-project --public
```

Or install globally:
```bash
# Install to your PATH
sudo cp scripts/gh-repo-create-with-defaults.sh /usr/local/bin/gh-repo-new
sudo chmod +x /usr/local/bin/gh-repo-new

# Now use from anywhere
gh-repo-new my-project --private
```

---

## Option 3: Apply to Existing Repos

For repositories you've already created:

```bash
# Apply to specific repo
./scripts/apply-repo-settings.sh owner/repo-name

# Apply to your current repo
./scripts/apply-repo-settings.sh restlessankyyy/my-portfolio-app
```

---

## Option 4: Repository Template

Create a template repository with default settings, then use it for new projects:

### Create Template (One Time):
```bash
# Create a template repo with your defaults
gh repo create restlessankyyy/repo-template \
  --public \
  --template \
  --add-readme

# Apply your default settings to it
./scripts/apply-repo-settings.sh restlessankyyy/repo-template

# Add common files (README, .gitignore, LICENSE, etc.)
```

### Use Template:
```bash
# Create new repo from template
gh repo create restlessankyyy/my-new-project \
  --template restlessankyyy/repo-template \
  --private
```

**Via GitHub UI:**
1. Go to `https://github.com/restlessankyyy/repo-template`
2. Click "Use this template"
3. Create new repository

---

## Option 5: GitHub CLI gh Config

Set some defaults via gh CLI config:

```bash
# Set default editor for gh
gh config set editor "code --wait"

# Set default git protocol
gh config set git_protocol https

# Set default browser
gh config set browser "Google Chrome"

# View all settings
gh config list
```

**Note:** `gh` CLI doesn't support setting repository feature defaults, but you can create aliases:

```bash
# Add to ~/.config/gh/config.yml
aliases:
  repo-new: '!bash -c "~/Code/ai-platformer/my-portfolio-app/scripts/gh-repo-create-with-defaults.sh \"$@\""'
```

Then use:
```bash
gh repo-new my-project --public
```

---

## Recommended Setup (All Platforms)

### 1. Add to `~/.zshrc`:

```bash
# GitHub repository best practices function
gh-repo-new() {
  if [ -z "$1" ]; then
    echo "Usage: gh-repo-new <repo-name> [--public|--private]"
    return 1
  fi
  bash ~/Code/ai-platformer/my-portfolio-app/scripts/gh-repo-create-with-defaults.sh "$@"
}

# Apply settings to existing repo
gh-repo-fix() {
  if [ -z "$1" ]; then
    echo "Usage: gh-repo-fix <owner/repo>"
    return 1
  fi
  bash ~/Code/ai-platformer/my-portfolio-app/scripts/apply-repo-settings.sh "$1"
}
```

### 2. Reload shell:
```bash
source ~/.zshrc
```

### 3. Use anywhere:
```bash
# Create new repo with defaults
gh-repo-new awesome-project --public

# Fix existing repo
gh-repo-fix restlessankyyy/old-repo
```

---

## What Gets Applied Automatically

| Setting | Value | Why |
|---------|-------|-----|
| **Wiki** | Disabled | Keep docs in `/docs` folder |
| **Projects** | Disabled | Use Issues instead |
| **Auto-merge** | Enabled | Merge approved PRs automatically |
| **Update branch** | Enabled | Keep PRs current easily |
| **Delete branch on merge** | Enabled | Clean up merged branches |
| **Squash merge only** | Enabled | Clean linear history |
| **Merge commit message** | PR body | Full context in commits |
| **Linear history** | Required | Easier git history |
| **Conversation resolution** | Required | Thorough reviews |
| **Force pushes** | Blocked | Protect main branch |
| **Enforce admins** | Enabled | No rule bypassing |

---

## Organization-Level Defaults (Future)

If you create a GitHub Organization in the future, you can set defaults at the org level:

```bash
# These would work for organizations:
gh api -X PATCH orgs/{org} \
  -f default_repository_permission=read \
  -f members_can_create_repositories=true \
  -f members_can_create_public_repositories=false
```

---

## Verification

After creating a repo with defaults, verify settings:

```bash
# Quick check
gh repo view owner/repo --json deleteBranchOnMerge,allowAutoMerge

# Full check
./scripts/apply-repo-settings.sh owner/repo  # Dry-run mode (won't break anything)
```

---

## Examples

### Example 1: Quick Personal Project
```bash
gh-repo-new learning-rust --private
cd learning-rust
# Start coding!
```

### Example 2: Public Open Source
```bash
gh-repo-new awesome-tool --public
cd awesome-tool
# Add your code, push, and it's ready!
```

### Example 3: Fix Existing Repo
```bash
# Apply best practices to an old repo
gh-repo-fix restlessankyyy/old-messy-repo
```

---

## Comparison: Manual vs Automated

### Manual (Old Way)
1. Create repo on GitHub ⏱️ 2 min
2. Configure settings in UI ⏱️ 5 min
3. Set up branch protection ⏱️ 3 min
4. Clone locally ⏱️ 1 min
5. **Total: ~11 minutes** 😓

### Automated (New Way)
```bash
gh-repo-new my-project --public
```
**Total: ~5 seconds** ⚡

---

## Troubleshooting

### "Repository not found" error
- Check you're authenticated: `gh auth status`
- Switch account: `ghswitch` (if you have multiple accounts)

### Branch protection fails
- Ensure you have admin permissions
- Public repos may need GitHub Advanced Security for some features

### Settings not applying
- Wait 2-3 seconds after repo creation before applying settings
- Check API rate limits: `gh api rate_limit`

---

## References

- [GitHub REST API - Repositories](https://docs.github.com/en/rest/repos/repos)
- [Branch Protection Rules](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches)
- [Repository Templates](https://docs.github.com/en/repositories/creating-and-managing-repositories/creating-a-template-repository)
