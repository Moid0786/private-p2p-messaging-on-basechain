#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# One-click publish: creates a GitHub repo, pushes this project, and turns on
# GitHub Pages so the client goes live automatically via the Actions workflow.
#
# Requirements (one-time setup):
#   1. Install GitHub CLI:  https://cli.github.com
#   2. Authenticate once:   gh auth login
#
# After that, just double-click this file (or run: ./publish.sh) any time
# you want to publish/update the repo.
# ---------------------------------------------------------------------------

set -e

cd "$(dirname "$0")"

REPO_NAME="basechain-p2p-chat"
VISIBILITY="public"   # change to "private" if you don't want it public

echo "==> Checking GitHub CLI..."
if ! command -v gh &> /dev/null; then
  echo "GitHub CLI ('gh') is not installed."
  echo "Install it from https://cli.github.com and run 'gh auth login' first."
  exit 1
fi

if ! gh auth status &> /dev/null; then
  echo "You're not logged in to GitHub CLI yet."
  echo "Running 'gh auth login' now — follow the prompts (choose GitHub.com, HTTPS, login with browser)."
  gh auth login
fi

echo "==> Initializing git repo (if needed)..."
if [ ! -d .git ]; then
  git init
  git branch -M main
fi

git add .
if ! git diff --cached --quiet; then
  git commit -m "Publish: Basechain P2P encrypted chat"
else
  echo "Nothing new to commit."
fi

echo "==> Creating GitHub repo (if it doesn't already exist) and pushing..."
if gh repo view "$REPO_NAME" &> /dev/null; then
  echo "Repo already exists on GitHub — pushing latest changes."
  git remote add origin "$(gh repo view "$REPO_NAME" --json url -q .url).git" 2>/dev/null || true
  git push -u origin main
else
  gh repo create "$REPO_NAME" --"$VISIBILITY" --source=. --remote=origin --push
fi

echo "==> Enabling GitHub Pages (build via GitHub Actions)..."
gh api -X POST "repos/$(gh repo view --json nameWithOwner -q .nameWithOwner)/pages" \
  -f "build_type=workflow" &> /dev/null || echo "(Pages may already be enabled — that's fine.)"

REPO_URL=$(gh repo view --json url -q .url)
OWNER_REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner)

echo ""
echo "Done!"
echo "Repo:        $REPO_URL"
echo "Actions run: $REPO_URL/actions (watch the 'Deploy client to GitHub Pages' job)"
echo "Live site (once the Action finishes, ~1 min):"
echo "  https://$(echo "$OWNER_REPO" | cut -d/ -f1).github.io/$REPO_NAME/"
echo ""
echo "Remember: the client above needs the signaling server running somewhere."
echo "Deploy server/ to Render with the button in README.md, then update"
echo "SIGNALING_SERVER_URL at the top of client/app.js and re-run this script."
