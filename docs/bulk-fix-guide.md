# Bulk Repository Fixes - Complete Guide

## 📊 Your Account Status

- **Personal Repos**: 61 (non-archived, non-fork)
- **Organizations**: 6 (OZ-COSMOS, TheCloudHub, NOSUAAN, HashedOut-Cloud, aws-cloud-hub, epitom-labs)
- **Org Repos**: 0 with admin access

---

## ✅ Three Ways to Fix All Repos

### Method 1: One-Liner Loop (Quick & Clean)

```bash
gh repo list restlessankyyy --limit 1000 --json name,isArchived,isFork \
  --jq '.[] | select(.isArchived == false and .isFork == false) | .name' | \
while read repo; do
  echo "📦 Fixing: $repo"
  gh-repo-fix "restlessankyyy/$repo" && echo "   ✅ Done" || echo "   ❌ Failed"
  sleep 0.5
done
```

**Pros**: Simple, uses your tested `gh-repo-fix` function  
**Cons**: Takes ~30-40 minutes for 61 repos (with rate limit delays)

---

### Method 2: Bulk Fix Script

```bash
chmod +x scripts/bulk-fix.sh
./scripts/bulk-fix.sh
```

This script:
- Lists all non-archived, non-fork repos
- Asks for confirmation
- Applies settings using the working `apply-repo-settings.sh`
- Shows progress and summary

**Pros**: Automated with progress tracking  
**Cons**: Still takes 30-40 minutes

---

### Method 3: Parallel Fix (Fastest - Advanced)

```bash
gh repo list restlessankyyy --limit 1000 --json name,isArchived,isFork \
  --jq '.[] | select(.isArchived == false and .isFork == false) | .name' | \
xargs -P 5 -I {} bash -c 'echo "📦 {}"; gh-repo-fix "restlessankyyy/{}" 2>&1 | grep -E "(✅|❌)"'
```

**Pros**: 5 repos at a time (5x faster)  
**Cons**: May hit API rate limits

---

## 🎯 Recommended Approach

### Step 1: Test on 3 Repos First

```bash
# Test on less critical repos
for repo in "VSCode" "test-maven" "awscli"; do
  echo "Testing: $repo"
  gh-repo-fix "restlessankyyy/$repo"
  echo ""
done
```

### Step 2: If Successful, Run on All

```bash
# Run the one-liner from Method 1
gh repo list restlessankyyy --limit 1000 --json name,isArchived,isFork \
  --jq '.[] | select(.isArchived == false and .isFork == false) | .name' | \
while read repo; do
  echo "📦 Fixing: $repo"
  gh-repo-fix "restlessankyyy/$repo"
  sleep 0.5
done
```

### Step 3: Review Results

```bash
# Check a few repos to verify settings
gh repo view restlessankyyy/my-portfolio-app --json deleteBranchOnMerge,hasWiki,hasProjects
gh repo view restlessankyyy/aws-hub --json deleteBranchOnMerge,hasWiki,hasProjects
```

---

## 📋 What Gets Fixed

| Setting | Before | After |
|---------|--------|-------|
| Auto-delete branches | ❓ Mixed | ✅ Enabled |
| Auto-merge | ❓ Mixed | ✅ Enabled |
| Update branch | ❓ Mixed | ✅ Enabled |
| Squash merge only | ❓ Mixed | ✅ Enabled |
| Wiki | ✅ Enabled | ❌ Disabled |
| Projects | ✅ Enabled | ❌ Disabled |
| Linear history | ❌ Not required | ✅ Required |
| Conversation resolution | ❌ Not required | ✅ Required |
| Force pushes | ✅ Sometimes allowed | ❌ Always blocked |
| Enforce admins | ❌ Can bypass | ✅ Must follow rules |

---

## 🔍 Verification Commands

### Check Individual Repo
```bash
gh api repos/restlessankyyy/my-portfolio-app | jq '{
  wiki: .has_wiki,
  projects: .has_projects,
  auto_merge: .allow_auto_merge,
  delete_branch: .delete_branch_on_merge,
  squash_only: .allow_squash_merge
}'
```

### Check Branch Protection
```bash
gh api repos/restlessankyyy/my-portfolio-app/branches/main/protection | jq '{
  linear: .required_linear_history.enabled,
  conversation: .required_conversation_resolution.enabled,
  enforce_admins: .enforce_admins.enabled
}'
```

### Bulk Verification Script
```bash
# Check random sample of 5 repos
gh repo list restlessankyyy --limit 1000 --json name \
  --jq '.[].name' | shuf -n 5 | while read repo; do
  echo "Checking: $repo"
  gh api repos/restlessankyyy/$repo | jq -r '
    "  Auto-delete: \(.delete_branch_on_merge)",
    "  Wiki: \(.has_wiki)",
    "  Projects: \(.has_projects)"
  '
  echo ""
done
```

---

## ⏱️ Time Estimates

| Method | Time | Safety |
|--------|------|--------|
| Method 1 (Sequential) | ~35 min | ✅ Safe |
| Method 2 (Script) | ~35 min | ✅ Safe |
| Method 3 (Parallel) | ~7 min | ⚠️ May hit rate limits |
| Manual (important only) | ~5 min | ✅ Safest |

---

## 🚨 Troubleshooting

### "Repository not found" error
```bash
gh auth status
ghswitch  # Switch to restlessankyyy account
```

### "Branch not found" error
- Repo is empty (no main branch)
- Settings will be applied, but branch protection skipped
- This is normal and OK

### Rate limit errors
```bash
# Check rate limit status
gh api rate_limit | jq '.rate'

# Wait and retry
sleep 300  # Wait 5 minutes
# Then re-run
```

### Settings not sticking
- Ensure you have admin permissions
- Some org repos may need org owner permissions
- Check if repo has special restrictions

---

## 📝 Repos List (Your 61 Repositories)

```
1. my-portfolio-app ⭐ (Production)
2. instagram-recommendation-simulator
3. restlessankyyy
4. canary-slm
5. rubin-vscode
6. openclaw-tesla
7. nordobank-gw
8. aws-hub
9. scheduler
10. pokeLego
... (and 51 more)
```

---

## 🎯 Quick Start (Copy-Paste Ready)

```bash
# 1. Test on 3 repos
for repo in "VSCode" "test-maven" "awscli"; do
  gh-repo-fix "restlessankyyy/$repo" 2>&1 | tail -2
done

# 2. If successful, run on all (takes ~35 min)
gh repo list restlessankyyy --limit 1000 --json name,isArchived,isFork \
  --jq '.[] | select(.isArchived == false and .isFork == false) | .name' | \
while read repo; do
  echo "📦 $repo"
  gh-repo-fix "restlessankyyy/$repo" 2>&1 | grep -E "(✅|⚠️|❌)"
  sleep 0.5
done

# 3. Verify random sample
gh repo list restlessankyyy --json name --jq '.[].name' | shuf -n 5 | \
while read repo; do
  echo "Checking: $repo"
  gh api repos/restlessankyyy/$repo | jq '{auto_delete: .delete_branch_on_merge, wiki: .has_wiki}'
done
```

---

## ✅ Success Criteria

After running, you should see:
- ✅ Auto-delete branches: enabled on all repos
- ✅ Wiki/Projects: disabled on all repos
- ✅ Linear history: required on all repos with main branch
- ✅ Squash merge only: enabled on all repos
- ✅ Conversation resolution: required on all repos

---

## 📞 Need Help?

If issues persist:
1. Check `gh auth status`
2. Verify you're using restlessankyyy account
3. Test one repo manually: `gh-repo-fix restlessankyyy/test-maven`
4. Check GitHub API status: https://www.githubstatus.com/

