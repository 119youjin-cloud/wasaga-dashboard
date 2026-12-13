#!/bin/sh
# Gate for the Wasaga Beach dashboard: old-Safari (iOS 10.3.3) ES5 only,
# English UI chrome (Hangul appears only inside the daily KOREAN_WORDS data),
# the word of the day under LOCAL TIME, and the four separate family memo pads
# (Justin, Harry, Jaden, Benjamin) in one row along the bottom of the page,
# each wired to its own localStorage key.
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

echo "== Korean scan: UI chrome is English, only the KOREAN_WORDS block holds Hangul =="
python3 - <<'PY' || fail=1
import io
bad = 0
name = "index.html"
text = io.open(name, encoding="utf-8").read()
in_data = False
words = 0
for i, line in enumerate(text.split("\n")):
    if "KOREAN-DATA-START" in line:
        in_data = True
        continue
    if "KOREAN-DATA-END" in line:
        in_data = False
        continue
    if in_data:
        if '{ w: "' in line:
            words += 1
        continue
    if any(u'\uac00' <= c <= u'\ud7a3' for c in line):
        print("Hangul outside KOREAN_WORDS %s:%d: %s" % (name, i + 1, line.strip()[:80]))
        bad += 1
print("Hangul lines outside the word list: %d" % bad)
print("KOREAN_WORDS entries: %d" % words)
if "var KOREAN_WORDS" not in text:
    print("KOREAN_WORDS array missing")
    bad += 1
if "KOREAN-DATA-START" not in text or "KOREAN-DATA-END" not in text:
    print("KOREAN data block markers missing")
    bad += 1
if words < 30 or words > 60:
    print("word list must hold 30 to 60 words")
    bad += 1
raise SystemExit(1 if bad else 0)
PY

echo "== word of the day =="
need() {
  if grep -q "$1" index.html; then
    echo "  ok: $1"
  else
    echo "  MISSING: $1"
    fail=1
  fi
}
need 'class="box box-word"'
need 'Korean Word'
need 'id="kwWord"'
need 'id="kwRoman"'
need 'id="kwEng"'
need 'var KOREAN_WORDS'
need 'var KOREAN_CYCLE_START'
need 'function updateKoreanWord'
need 'updateKoreanWord()'
need 'KOREAN-DATA-START'
need 'KOREAN-DATA-END'

echo "== four memo pads =="
need 'class="memo-cell memo-c1"'
need 'class="memo-cell memo-c2"'
need 'class="memo-cell memo-c3"'
need 'class="memo-cell memo-c4"'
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
need 'memo-c1'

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
forbid 'class="memo-cell memo-tl"'
forbid 'class="memo-cell memo-br"'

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
