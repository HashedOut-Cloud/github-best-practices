#!/bin/bash

# Open organization repository default settings in browser
# This will open the settings page for each org where you can set default branch to 'main'

ORGS=$(gh api user/orgs --jq '.[].login')

echo "🏢 Opening organization settings pages..."
echo ""
echo "For each organization, set:"
echo "  1. Repository default branch: main"
echo "  2. Auto-delete head branches: ✓"
echo "  3. Squash merging: ✓ (only option)"
echo "  4. Linear history: ✓"
echo ""
echo "Opening in browser..."
echo ""

for org in $ORGS; do
  echo "📦 $org"
  sleep 1
  open "https://github.com/organizations/$org/settings/repository-defaults" 2>/dev/null || \
    echo "   🔗 https://github.com/organizations/$org/settings/repository-defaults"
done

echo ""
echo "✅ All organization settings pages opened!"
echo ""
echo "Manual steps for each org:"
echo "  1. Scroll to 'Repository default branch'"
echo "  2. Click 'Change default branch name'"
echo "  3. Enter: main"
echo "  4. Click 'Update'"
echo ""
