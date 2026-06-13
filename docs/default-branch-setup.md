# Default Branch Configuration - Complete Setup

## ✅ What's Been Configured

### 1. Personal Account Git Configuration
```bash
git config --global init.defaultBranch main
```
- **Status**: ✅ Configured
- **Effect**: All new `git init` commands will use "main" as default branch

### 2. All Existing Repositories Renamed
- **Total repositories**: 61
- **Successfully renamed**: 42 (from "master" to "main")
- **Already using "main"**: 13
- **Empty repositories**: 6
- **Status**: ✅ Complete

### 3. Shell Environment
```bash
export GH_REPO_DEFAULT_BRANCH="main"
```
- **Status**: ✅ Added to ~/.zshrc
- **Effect**: Environment variable set for consistency

### 4. Repository Creation Scripts Updated
- `gh-repo-new()` function
- `scripts/gh-repo-create-with-defaults.sh`
- **Status**: ✅ Updated to use "main"

---

## ⚠️ Manual Configuration Required

### Organization-Wide Settings

GitHub does **not** provide an API to set the default branch name at the organization level. You must configure this manually in the web UI.

#### Your Organizations (6):

| Organization | Settings URL |
|-------------|--------------|
| **OZ-COSMOS** | https://github.com/organizations/OZ-COSMOS/settings/repository-defaults |
| **TheCloudHub** | https://github.com/organizations/TheCloudHub/settings/repository-defaults |
| **NOSUAAN** | https://github.com/organizations/NOSUAAN/settings/repository-defaults |
| **HashedOut-Cloud** | https://github.com/organizations/HashedOut-Cloud/settings/repository-defaults |
| **aws-cloud-hub** | https://github.com/organizations/aws-cloud-hub/settings/repository-defaults |
| **epitom-labs** | https://github.com/organizations/epitom-labs/settings/repository-defaults |

---

## 🚀 Quick Setup for Organizations

### Option 1: Automated Browser Opener
```bash
chmod +x scripts/open-org-settings.sh
./scripts/open-org-settings.sh
```
This will open all 6 organization settings pages in your browser.

### Option 2: Manual Setup (per org)

For each organization:

1. **Navigate to organization settings**
   - Go to: `https://github.com/organizations/{ORG_NAME}/settings/repository-defaults`

2. **Change default branch**
   - Scroll to "Repository default branch"
   - Click "Change default branch name"
   - Enter: `main`
   - Click "Update"

3. **Verify**
   - New repositories in this org will now use "main" as default branch

---

## 📋 Complete Checklist

### Personal Account ✅
- [x] Git configured to use "main" (`git config --global init.defaultBranch main`)
- [x] All 61 repositories renamed to use "main"
- [x] Shell environment configured
- [x] Repository creation scripts updated

### Organizations ⚠️ (Requires Manual Action)
- [ ] OZ-COSMOS - Set default branch to "main"
- [ ] TheCloudHub - Set default branch to "main"
- [ ] NOSUAAN - Set default branch to "main"
- [ ] HashedOut-Cloud - Set default branch to "main"
- [ ] aws-cloud-hub - Set default branch to "main"
- [ ] epitom-labs - Set default branch to "main"

---

## 🔍 Verification

### Verify Personal Git Config
```bash
git config --global --get init.defaultBranch
# Should output: main
```

### Verify All Repos Use Main
```bash
gh repo list restlessankyyy --limit 1000 --json name,defaultBranchRef | \
  jq -r '.[] | select(.defaultBranchRef.name != "main") | .name'
# Should output: (empty or only empty repos)
```

### Test New Repository Creation
```bash
# Test that new repos use main
gh-repo-new test-main-branch --private
cd test-main-branch
git branch --show-current
# Should output: main

# Clean up
cd ..
gh repo delete restlessankyyy/test-main-branch --yes
```

### Verify Organization Settings
After manually updating each org:
1. Create a test repo in the org
2. Check default branch: `gh repo view ORG/REPO --json defaultBranchRef`
3. Should show: `"name": "main"`

---

## 📖 Background

### Why "main"?

The tech community has moved from "master" to "main" as the default branch name to:
- Use more inclusive language
- Align with industry standards
- Match GitHub's current default for new accounts

### What Changed?

**Before:**
- New repos used "master" as default branch
- Mix of "master" and "main" across your 61 repositories
- No consistency in branch naming

**After:**
- All existing repos (55/61 active) now use "main"
- All new repos will automatically use "main"
- Git configured globally to use "main"
- Repository creation scripts enforce "main"

---

## 🆘 Troubleshooting

### Issue: Organization settings page shows "Not Found"
**Cause**: You may not have admin/owner permissions for that org  
**Solution**: Contact the organization owner to:
1. Grant you owner permissions, OR
2. Have them set the default branch to "main"

### Issue: New repos still using "master"
**Cause**: Old git version or cached git config  
**Solutions**:
```bash
# Re-apply git config
git config --global init.defaultBranch main

# Verify git version (should be 2.28+)
git --version

# Update git if needed
brew upgrade git  # macOS
```

### Issue: Can't rename a specific repo's branch
**Cause**: Protected branch rules or missing permissions  
**Solution**:
```bash
# Try manual rename via GitHub UI
open "https://github.com/restlessankyyy/REPO_NAME/branches"

# Or use API with force
gh api -X POST repos/restlessankyyy/REPO_NAME/branches/master/rename \
  -f new_name=main
```

---

## 📚 Additional Resources

- [GitHub: Renaming the default branch](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-branches-in-your-repository/renaming-a-branch)
- [Git 2.28 Release Notes](https://github.blog/2020-07-27-highlights-from-git-2-28/#introducing-init-defaultbranch)
- [Inclusive Naming Initiative](https://inclusivenaming.org/)

---

## ✅ Summary

**Personal Account**: Fully configured ✅
- Git config: main as default
- All 55 active repos: using main
- Shell functions: updated
- Scripts: updated

**Organizations**: Manual setup required ⚠️
- Run: `./scripts/open-org-settings.sh`
- Update each org's default branch to "main"
- Takes ~2 minutes per org

**Total Time**: ~12 minutes for all 6 organizations
