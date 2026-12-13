#!/bin/sh
# Push the dashboard to GitHub and make sure GitHub Pages is serving it.
set -e
OWNER=119youjin-cloud
REPO=wasaga-dashboard
BRANCH=main
cd "$(dirname "$0")"

echo "== repo check =="
gh api "repos/$OWNER/$REPO" --jq '.full_name + " | private=" + (.private|tostring) + " | default_branch=" + (.default_branch // "none")'

echo "== git =="
if [ ! -d .git ]; then
  git init -q
  git checkout -q -b "$BRANCH" 2>/dev/null || git branch -q -M "$BRANCH"
fi
git config user.name "119youjin-cloud" >/dev/null
git config user.email "119youjin-cloud@users.noreply.github.com" >/dev/null
git add -A
git commit -q -m "Wasaga Beach home dashboard: clocks + Open-Meteo weather" || echo "(nothing new to commit)"
git branch -q -M "$BRANCH"
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$OWNER/$REPO.git"
git push -u origin "$BRANCH" 2>&1 | tail -5

echo "== pages =="
if gh api "repos/$OWNER/$REPO/pages" >/dev/null 2>&1; then
  echo "pages already enabled"
else
  gh api -X POST "repos/$OWNER/$REPO/pages" -f "source[branch]=$BRANCH" -f "source[path]=/" 2>&1 | head -5
fi
gh api "repos/$OWNER/$REPO/pages" --jq '{status, html_url, cname, https_enforced}' 2>&1 | head -5

echo "== live check =="
i=0
while [ $i -lt 20 ]; do
  code=$(curl -s -o /tmp/pages_body.html -w '%{http_code}' "https://$OWNER.github.io/$REPO/")
  echo "attempt $i: HTTP $code"
  if [ "$code" = "200" ]; then
    head -c 120 /tmp/pages_body.html; echo
    exit 0
  fi
  i=$((i + 1))
  sleep 10
done
echo "still not serving after 200s"
exit 1
