#!/bin/sh
cd /workspace/github/wasaga-dashboard || exit 1
echo "== ES6 token scan =="
grep -nE '\b(const|let) |=>|fetch\(|\?\.|\.\.\.' index.html | head -30
echo "== backtick count =="
grep -c '`' index.html
echo "== JS syntax =="
sed -n '/^<script>$/,/^<\/script>$/p' index.html | sed '1d;$d' > /tmp/dash.js
node --check /tmp/dash.js && echo "JS syntax OK"
echo "== size =="
wc -c index.html
