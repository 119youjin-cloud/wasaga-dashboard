#!/bin/sh
# Gate for the Wasaga Beach dashboard: old-Safari (iOS 10.3.3) ES5 only,
# 100% English UI, and the four separate family memo pads (Justin, Harry, Jaden,
# Benjamin) each wired to its own localStorage key.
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

echo "== four memo pads =="
need() {
  if grep -q "$1" index.html; then
    echo "  ok: $1"
  else
    echo "  MISSING: $1"
    fail=1
  fi
}
need 'class="memo-cell memo-tl"'
need 'class="memo-cell memo-tr"'
need 'class="memo-cell memo-bl"'
need 'class="memo-cell memo-br"'
need 'id="memoJustin"'
need 'id="memoHarry"'
need 'id="memoJaden"'
need 'id="memoBenjamin"'
need 'id="memoStatusJustin"'
need 'id="memoStatusHarry"'
need 'id="memoStatusJaden"'
need 'id="memoStatusBenjamin"'
need 'id="memoSaveJustin"'
need 'id="memoSaveHarry"'
need 'id="memoSaveJaden"'
need 'id="memoSaveBenjamin"'
need 'id="memoClearJustin"'
need 'id="memoClearHarry"'
need 'id="memoClearJaden"'
need 'id="memoClearBenjamin"'
need '>Justin<'
need '>Harry<'
need '>Jaden<'
need '>Benjamin<'
need 'var MEMO_PEOPLE = \["Justin", "Harry", "Jaden", "Benjamin"\]'
need 'var MEMO_KEY_BASE = "wasaga-beach.memo."'
need '.savedAt'
need 'window.localStorage.setItem'
need 'window.localStorage.getItem'
need 'window.localStorage.removeItem'
need '.oninput = function'
need '.onkeyup = function'
need '.onchange = function'
need 'initMemos()'
need 'position: absolute'
need 'memo-tl'

echo "== weather box kept whole =="
need 'id="wTemp"'
need 'id="wCond"'
need 'id="wFeels"'
need 'id="wHum"'
need 'id="wWind"'
need 'id="wToday"'
need 'id="wPrecip"'
need 'id="wForecast"'
need 'id="wUpdated"'
need 'forecast_days=5'

echo "== textarea count (must be 4) =="
ta=$(grep -c '<textarea' index.html)
echo "  $ta"
[ "$ta" = "4" ] || fail=1

echo "== forbidden (must be absent) =="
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
forbid 'id="memoText"'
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
