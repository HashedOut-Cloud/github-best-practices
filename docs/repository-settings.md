# Repository Settings Recommendations

## Overview
Best practice settings for the `my-portfolio-app` production repository.

---

## Current Status

### ✅ Good Settings Already Applied
- **Branch Protection**: Enabled with required status checks
- **Auto-delete Branches**: Branches deleted after PR merge
- **Issues**: Enabled for bug tracking
- **Force Pushes**: Blocked on main branch
- **Branch Deletions**: Blocked on main branch

### ❌ Settings That Need Improvement

| Setting | Current | Recommended | Impact |
|---------|---------|-------------|--------|
| **Linear History** | ❌ Disabled | ✅ Required | Cleaner git history, no merge commits |
| **Enforce Admins** | ❌ Disabled | ✅ Enabled | Admins follow same rules as contributors |
| **Conversation Resolution** | ❌ Not required | ✅ Required | All PR comments must be resolved |
| **Auto-merge** | ❌ Disabled | ✅ Enabled | Approved PRs merge automatically |
| **Update Branch** | ❌ Disabled | ✅ Enabled | Update PR branches from base easily |
| **Squash Merge Message** | COMMIT_MESSAGES | PR_BODY | Better context in merge commits |
| **Secret Scanning** | ❌ Disabled | ✅ Enabled | Prevent credential leaks |
| **Push Protection** | ❌ Disabled | ✅ Enabled | Block pushes with secrets |
| **Wiki** | ✅ Enabled | ❌ Disabled | Not used, keep docs in `/docs` |
| **Projects** | ✅ Enabled | ❌ Disabled | Not used, use Issues/Milestones |

---

## Recommended Settings

### 1. Repository Features

```bash
# Disable unused features
has_wiki: false              # Keep all docs in /docs folder
has_projects: false          # Use Issues and Milestones instead
has_issues: true             # Keep for bug tracking
```

**Why**: Reduces clutter, centralizes documentation in versioned `/docs` folder.

---

### 2. Merge Settings

```bash
# Merge configuration
allow_squash_merge: true           # ✅ Clean commits
allow_merge_commit: false          # ❌ Creates noisy history
allow_rebase_merge: false          # ❌ Can rewrite history
allow_auto_merge: true             # ✅ Auto-merge when approved
allow_update_branch: true          # ✅ Easy PR updates
delete_branch_on_merge: true       # ✅ Already enabled
squash_merge_commit_message: PR_BODY  # ✅ Detailed context
```

**Why**: 
- Squash keeps history clean with semantic commits
- Auto-merge reduces manual steps for approved PRs
- PR body in commit provides full context
- Update branch keeps PRs current with main

---

### 3. Branch Protection (main)

```json
{
  "required_status_checks": {
    "strict": true,
    "contexts": [
      "🔍 Code Quality",     // ESLint + Prettier
      "🧪 Tests",             // Jest unit tests
      "🏗️ Terraform Validation",  // Infrastructure checks
      "🛡️ Security Scan",     // CodeQL + npm audit
      "📦 Build"              // Lambda package build
    ]
  },
  "enforce_admins": true,                      // ✅ No bypass
  "required_linear_history": true,             // ✅ Clean history
  "required_conversation_resolution": true,    // ✅ Resolve all comments
  "allow_force_pushes": false,                 // ✅ Protect history
  "allow_deletions": false                     // ✅ Protect main
}
```

**Why**:
- All checks must pass = production quality
- Linear history = easier bisect and rollback
- Conversation resolution = thorough reviews
- Enforce admins = lead by example

---

### 4. Security Settings

```bash
# GitHub Advanced Security features
secret_scanning: enabled                    # Detect leaked credentials
secret_scanning_push_protection: enabled    # Block pushes with secrets
dependabot_security_updates: enabled        # Auto PR for vulns (if available)
```

**⚠️ Note**: Secret scanning for public repos requires GitHub Advanced Security (paid). For private repos, it's free.

**Why**: Prevent credentials, API keys, and secrets from being committed.

---

### 5. PR Templates & Automation

Current:
- ✅ PR template exists
- ✅ Dependabot enabled
- ✅ CodeQL scanning enabled

Additional recommendations:
- Add `CODEOWNERS` file for automatic reviewer assignment
- Configure branch naming conventions in `.github/workflows`

---

## Quick Apply

### Option 1: Run Script
```bash
chmod +x scripts/apply-repo-settings.sh
./scripts/apply-repo-settings.sh
```

### Option 2: Manual via GitHub UI
1. **Settings** → **General**
   - Uncheck "Wikis"
   - Uncheck "Projects"
   - Check "Allow auto-merge"
   - Check "Always suggest updating pull request branches"
   - Select "Default to pull request title and description" for squash merging

2. **Settings** → **Branches** → **main** → **Edit**
   - Check "Require linear history"
   - Check "Require conversation resolution before merging"
   - Check "Do not allow bypassing the above settings"

3. **Settings** → **Code security and analysis**
   - Enable "Secret scanning" (if available)
   - Enable "Push protection" (if available)

---

## Benefits

| Feature | Before | After |
|---------|--------|-------|
| **Git History** | Messy with merge commits | Clean, linear, easy to navigate |
| **PR Workflow** | Manual merge clicks | Auto-merge when approved |
| **Code Quality** | Can bypass checks | All checks required, no exceptions |
| **Security** | No secret detection | Credentials caught before push |
| **Repository Clutter** | Wiki/Projects unused | Clean, focused on code |
| **PR Reviews** | Comments can be ignored | Must resolve all discussions |

---

## Verification

After applying settings, verify:

```bash
# Check repository settings
gh api repos/restlessankyyy/my-portfolio-app | jq '{
  auto_merge: .allow_auto_merge,
  update_branch: .allow_update_branch,
  wiki: .has_wiki,
  projects: .has_projects
}'

# Check branch protection
gh api repos/restlessankyyy/my-portfolio-app/branches/main/protection | jq '{
  linear_history: .required_linear_history.enabled,
  enforce_admins: .enforce_admins.enabled,
  conversation: .required_conversation_resolution.enabled
}'
```

---

## Rollback Plan

If any setting causes issues:

```bash
# Disable auto-merge
gh api -X PATCH repos/restlessankyyy/my-portfolio-app -f allow_auto_merge=false

# Allow merge commits again
gh api -X PATCH repos/restlessankyyy/my-portfolio-app -f allow_merge_commit=true

# Disable enforce_admins temporarily
gh api -X DELETE repos/restlessankyyy/my-portfolio-app/branches/main/protection/enforce_admins
```

---

## References

- [GitHub Branch Protection Rules](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches)
- [GitHub Advanced Security](https://docs.github.com/en/get-started/learning-about-github/about-github-advanced-security)
- [Auto-merge Pull Requests](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/incorporating-changes-from-a-pull-request/automatically-merging-a-pull-request)
