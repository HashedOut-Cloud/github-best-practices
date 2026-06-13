#!/bin/bash

# Rename Default Branch to Main
# This script will rename the default branch to "main" for all repositories

set -e

OWNER="restlessankyyy"

echo "🔍 Scanning repositories for default branch status..."
echo "=================================================="
echo ""

# Get all repos with their default branch
REPOS_INFO=$(gh repo list $OWNER --limit 1000 --json name,defaultBranchRef,isArchived,isFork | \
  jq -r '.[] | select(.isArchived == false and .isFork == false) | "\(.name)|\(.defaultBranchRef.name)"')

TOTAL_COUNT=$(echo "$REPOS_INFO" | wc -l | tr -d ' ')
NON_MAIN_COUNT=$(echo "$REPOS_INFO" | grep -v "|main$" | wc -l | tr -d ' ')

echo "Total repositories: $TOTAL_COUNT"
echo "Already using 'main': $((TOTAL_COUNT - NON_MAIN_COUNT))"
echo "Need to rename: $NON_MAIN_COUNT"
echo ""

if [ "$NON_MAIN_COUNT" -eq 0 ]; then
  echo "✅ All repositories already use 'main' as default branch!"
  exit 0
fi

echo "Repositories that need renaming:"
echo "$REPOS_INFO" | grep -v "|main$" | while IFS='|' read -r repo branch; do
  echo "  • $repo (currently: $branch)"
done
echo ""

read -p "⚠️  Rename default branch to 'main' for $NON_MAIN_COUNT repositories? (y/N): " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
  echo "❌ Cancelled"
  exit 1
fi

echo ""
echo "🚀 Starting branch renaming..."
echo "=================================================="
echo ""

SUCCESS_COUNT=0
SKIP_COUNT=0
FAIL_COUNT=0

echo "$REPOS_INFO" | grep -v "|main$" | while IFS='|' read -r repo branch; do
  FULL_REPO="$OWNER/$repo"
  
  echo "📦 Processing: $FULL_REPO"
  echo "   Current default: $branch"
  
  # Check if repo is empty (no branches)
  if [ -z "$branch" ] || [ "$branch" == "null" ]; then
    echo "   ⚠️  Empty repository (no branches), skipping"
    SKIP_COUNT=$((SKIP_COUNT + 1))
    echo ""
    continue
  fi
  
  # Method 1: Try GitHub's rename branch API (preferred)
  echo "   🔄 Renaming $branch -> main..."
  
  RENAME_RESULT=$(gh api -X POST repos/$FULL_REPO/branches/$branch/rename \
    -f new_name=main 2>&1 || echo "FAILED")
  
  if echo "$RENAME_RESULT" | grep -q '"name".*"main"'; then
    echo "   ✅ Branch renamed successfully"
    SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
  else
    # If rename failed, try just changing the default branch setting
    # (in case main branch already exists)
    echo "   ⚠️  Rename API failed, trying to set existing 'main' as default..."
    
    if gh api -X PATCH repos/$FULL_REPO -f default_branch=main > /dev/null 2>&1; then
      echo "   ✅ Default branch updated to 'main'"
      SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
    else
      echo "   ❌ Failed to update default branch"
      echo "      Reason: $RENAME_RESULT"
      FAIL_COUNT=$((FAIL_COUNT + 1))
    fi
  fi
  
  echo ""
  sleep 0.5
done

echo "=================================================="
echo "✅ Branch renaming complete!"
echo ""
echo "Summary:"
echo "   ✅ Success: $SUCCESS_COUNT"
echo "   ⚠️  Skipped: $SKIP_COUNT (empty repos)"
echo "   ❌ Failed: $FAIL_COUNT"
echo ""
