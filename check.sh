#!/bin/sh
cd /workspace/github/wasaga-dashboard || exit 1
echo "== ES6 token scan =="
grep -nE '\b(const|let) |=>|fetch\(|\?\.|\.\.\.' index.html | head -30
echo "== backtick count =="
grep -c '`' index.html
echo "== Korean char scan (must be 0) =="
python3 - <<'PY'
import io
bad = 0
for name in ("index.html", "memos.json"):
    try:
        text = io.open(name, encoding="utf-8").read()
    except IOError:
        continue
    for i, line in enumerate(text.split("\n")):
        if any(u'\uac00' <= c <= u'\ud7a3' for c in line):
            print("%s:%d: %s" % (name, i + 1, line.strip()[:80]))
            bad += 1
print("Korean lines: %d" % bad)
PY
echo "== memos.json validity =="
python3 -c "import json,io; d=json.load(io.open('memos.json',encoding='utf-8')); print('groups:', len(d.get('groups', [])))"
echo "== JS syntax =="
sed -n '/^<script>$/,/^<\/script>$/p' index.html | sed '1d;$d' > /tmp/dash.js
node --check /tmp/dash.js && echo "JS syntax OK"
echo "== size =="
wc -c index.html
