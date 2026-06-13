# Quick Reference: Repository Defaults

## ✅ Setup Complete!

You now have automatic repository settings for all future repos!

---

## 🚀 Quick Commands

### Create New Repository (Recommended)
```bash
# Private repo (default)
gh-repo-new my-awesome-project

# Public repo
gh-repo-new open-source-tool --public
```

### Fix Existing Repository
```bash
# From within the repo directory
gh-repo-fix

# Or specify the repo
gh-repo-fix restlessankyyy/old-repo
```

### Alternative: Use Scripts Directly
```bash
# Create new repo
./scripts/gh-repo-create-with-defaults.sh my-project --public

# Fix existing repo
./scripts/apply-repo-settings.sh owner/repo-name
```

---

## ⚙️ What Gets Applied

Every new repo automatically gets:

| Feature | Setting |
|---------|---------|
| 🗑️ Auto-delete branches | ✅ Enabled |
| 🔀 Auto-merge PRs | ✅ Enabled |
| 🔄 Update branch from base | ✅ Enabled |
| 📝 Squash merge only | ✅ Enabled |
| 📚 Wiki | ❌ Disabled |
| 📊 Projects | ❌ Disabled |
| 🔒 Linear history | ✅ Required |
| 💬 Conversation resolution | ✅ Required |
| 🚫 Force pushes | ❌ Blocked |
| 🛡️ Enforce rules on admins | ✅ Enabled |

---

## 📋 Examples

### Example 1: Quick Personal Project
```bash
gh-repo-new learning-golang --private
cd learning-golang
echo "# Learning Go" > README.md
git add . && git commit -m "feat: initial commit" && git push
```

### Example 2: Open Source Project
```bash
gh-repo-new awesome-cli-tool --public
cd awesome-cli-tool
# Your code here
```

### Example 3: Fix Old Repo
```bash
# Navigate to old repo
cd ~/Code/old-project

# Apply best practices
gh-repo-fix
```

---

## 🔍 Verification

Check if settings are applied:

```bash
# Quick check
gh repo view owner/repo --json deleteBranchOnMerge,hasWiki,hasProjects

# Detailed check (shows all settings)
gh api repos/owner/repo | jq '{
  auto_merge: .allow_auto_merge,
  delete_branch: .delete_branch_on_merge,
  wiki: .has_wiki,
  projects: .has_projects
}'
```

---

## 📚 Documentation

Full documentation available in:
- `docs/repo-defaults-setup.md` - Complete setup guide
- `docs/repository-settings.md` - Detailed settings explanation

---

## 🆘 Troubleshooting

**Function not found?**
```bash
source ~/.zshrc
```

**Authentication issues?**
```bash
gh auth status
ghswitch  # If you have multiple accounts
```

**Script permissions?**
```bash
chmod +x scripts/*.sh
```

---

## 💡 Pro Tips

1. **Always use `gh-repo-new`** instead of `gh repo create` for new repos
2. **Run `gh-repo-fix`** on any existing repos to apply best practices
3. **Functions are persistent** - they work in any terminal session
4. **Default is private** - specify `--public` if you want public repos

---

## Time Saved

**Before:** ~11 minutes per repo (manual clicks)  
**After:** ~5 seconds per repo (automated)  
**Consistency:** 100% (same settings every time)

🎉 **You're all set!**
