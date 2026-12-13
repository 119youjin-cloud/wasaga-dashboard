#!/bin/sh
# Gate for the Wasaga Beach dashboard: old-Safari (iOS 10.3.3) ES5 only,
# 100% English UI, and the editable family memo pad wired to localStorage.
cd /workspace/github/wasaga-dashboard || exit 1
fail=0

echo "== ES6 token scan (must print nothing) =="
es6=$(grep -nE '\b(const|let) |=>|fetch\(|\?\.|\.\.\.' index.html)
if [ -n "$es6" ]; then
  echo "$es6" | head -30
  fail=1
else
  echo "clean"
fi

echo "== backtick count (must be 0) =="
bt=$(grep -c '`' index.html || true)
echo "$bt"
[ "$bt" = "0" ] || fail=1

echo "== Korean char scan (must be 0) =="
python3 - <<'PY' || fail=1
import io
bad = 0
for name in ("index.html",):
    text = io.open(name, encoding="utf-8").read()
    for i, line in enumerate(text.split("\n")):
        if any(u'\uac00' <= c <= u'\ud7a3' for c in line):
            print("%s:%d: %s" % (name, i + 1, line.strip()[:80]))
            bad += 1
print("Korean lines: %d" % bad)
raise SystemExit(1 if bad else 0)
PY

echo "== memo pad wiring =="
need() {
  if grep -q "$1" index.html; then
    echo "  ok: $1"
  else
    echo "  MISSING: $1"
    fail=1
  fi
}
need 'id="memoText"'
need '<textarea'
need 'id="memoSave"'
need 'id="memoClear"'
need 'id="memoStatus"'
need 'window.localStorage.setItem'
need 'window.localStorage.getItem'
need 'window.localStorage.removeItem'
need 'el.oninput = onMemoEdit'
need 'el.onchange = onMemoEdit'
need 'el.onkeyup = onMemoEdit'
need 'initMemo()'

echo "== forbidden in the memo (must be absent) =="
forbid() {
  if grep -qE "$1" index.html; then
    echo "  FOUND (bad): $1"
    fail=1
  else
    echo "  clear: $1"
  fi
}
forbid 'window\.confirm|[^a-zA-Z]confirm\('
forbid 'memos\.json'
forbid 'TV Time'
forbid 'Justin|Harry|Jaden|Benjamin'
forbid 'setInterval\(loadMemos'

echo "== JS syntax =="
sed -n '/^<script>$/,/^<\/script>$/p' index.html | sed '1d;$d' > /tmp/dash.js
if PATH=/workspace/.libs/node-v22.14.0-linux-x64/bin:$PATH node --check /tmp/dash.js; then
  echo "JS syntax OK"
else
  fail=1
fi

echo "== size =="
wc -c index.html

echo "== gate: $([ $fail -eq 0 ] && echo PASS || echo FAIL) =="
exit $fail
