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

echo "== Korean scan: UI chrome is English; Hangul only in KOREAN_WORDS and the kids' Korean names =="
python3 - <<'PY' || fail=1
import io
bad = 0
name = "index.html"
text = io.open(name, encoding="utf-8").read()
in_data = False
words = 0
# the four children's Korean names, allowed beside the English names
NAMES_KO = (u"\uc6d0\uc900", u"\ud604\uc11c", u"\ubbfc\uc11c", u"\uc11c\uc900")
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
    rest = line
    for nm in NAMES_KO:
        rest = rest.replace(nm, "")
    if any(u'\uac00' <= c <= u'\ud7a3' for c in rest):
        print("Hangul outside KOREAN_WORDS %s:%d: %s" % (name, i + 1, line.strip()[:80]))
        bad += 1
for nm in NAMES_KO:
    if nm not in text:
        print("Korean name missing: %s" % nm)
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
need 'id="memoClearJustin"'
need 'id="memoClearHarry"'
need 'id="memoClearJaden"'
need 'id="memoClearBenjamin"'
need '>Justin<'
need '>Harry<'
need '>Jaden<'
need '>Benjamin<'
need 'class="cell-ko">원준</span>'
need 'class="cell-ko">현서</span>'
need 'class="cell-ko">민서</span>'
need 'class="cell-ko">서준</span>'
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
need 'id="wHours"'
need 'id="torontoDate"'
need 'id="seoulCity"'
need 'id="wForecast"'
need 'id="wUpdated"'
need 'forecast_days=6'
need 'class="hr-top"'
need 'class="hr-bot"'
need 'clear-btn'

echo "== textarea count (must be 4) =="
ta=$(grep -c '<textarea' index.html)
echo "  $ta"
[ "$ta" = "4" ] || fail=1

echo "== kids timers: four cells, popup, sounds, today's totals =="
need 'class="box box-kids"'
need '>Kids Timers<'
need 'id="kidJustin"'
need 'id="kidHarry"'
need 'id="kidJaden"'
need 'id="kidBenjamin"'
need 'id="kidTimeJustin"'
need 'id="kidTimeHarry"'
need 'id="kidTimeJaden"'
need 'id="kidTimeBenjamin"'
need 'id="kidTodayJustin"'
need 'id="kidTodayBenjamin"'
need 'class="kid-ko">원준</span>'
need 'class="kid-ko">현서</span>'
need 'class="kid-ko">민서</span>'
need 'class="kid-ko">서준</span>'
need 'id="timerSheet"'
need 'id="modalTitle"'
need 'id="modalKo"'
need 'id="modalTime"'
need 'id="modalTotal"'
need 'id="modalStart"'
need 'id="modalPause"'
need 'id="modalReset"'
need 'id="modalTest"'
need 'id="alarmSheet"'
need 'id="alarmStop"'
need 'id="inMin"'
need 'id="inSec"'
need 'id="manualSet"'
need 'type="tel"'
need 'inputmode="numeric"'
need 'TIME&rsquo;S UP!'
need 'Stop alarm'
need 'window.AudioContext || window.webkitAudioContext'
need 'function playKidMelody'
need 'function unlockAudio'
need 'function kidsTick'
need 'function openTimer'
need 'function stopAlarm'
need 'var TIMER_KEY_BASE = "wasaga-beach.timer."'
need 'var TIMER_KOREAN'
need 'todayMs'
need 'function torontoDay'
need 'function fmtTotal'
need 'function initTimers'
need 'initTimers()'
need 'setInterval(kidsTick'
need 'saveAllTimers'

echo "== alarm sound: four square tunes at a near-full peak, held under a limiter =="
python3 - <<'PY' || fail=1
import io, re
bad = 0
text = io.open("index.html", encoding="utf-8").read()
at = text.find("var KID_MELODIES")
end = text.find("];", at)
block = text[at:end] if at >= 0 else ""
rows = re.findall(r"\{ f: \[([^\]]+)\], step: ([0-9.]+), len: ([0-9.]+), wave: \"([a-z]+)\", peak: ([0-9.]+) \}", block)
print("  melodies found: %d" % len(rows))
if len(rows) != 4:
    print("  BAD: expected four melodies")
    bad += 1
firsts = []
for i, (f, step, ln, wave, peak) in enumerate(rows):
    freqs = [float(x) for x in f.split(",")]
    firsts.append(freqs[0])
    if wave != "square":
        print("  BAD: melody %d is %s, not square" % (i + 1, wave))
        bad += 1
    p = float(peak)
    if not (0.72 <= p <= 0.82):
        print("  BAD: melody %d peak %.2f outside 0.72-0.82" % (i + 1, p))
        bad += 1
    if min(freqs) < 380:
        print("  BAD: melody %d reaches %.1f Hz, below what the iPad speaker carries" % (i + 1, min(freqs)))
        bad += 1
    print("  melody %d: %d notes %.1f-%.1f Hz, step %s, peak %.2f" % (
        i + 1, len(freqs), min(freqs), max(freqs), step, p))
tunes = []
for f, step, ln, wave, peak in rows:
    tunes.append(tuple(round(float(x)) for x in f.split(",")))
if len(set(tunes)) != 4:
    print("  BAD: two children ring the same tune")
    bad += 1
if len(set(round(float(f.split(",")[0])) for f, step, ln, wave, peak in rows)) != 4:
    print("  BAD: two tunes start on the same note")
    bad += 1
for gone in ("wave: \"sine\"", "wave: \"triangle\""):
    if gone in block:
        print("  BAD: %s still in KID_MELODIES" % gone)
        bad += 1
if "createDynamicsCompressor" not in text:
    print("  BAD: the limiter is gone")
    bad += 1
if "gain.connect(getBus(ctx));" not in text:
    print("  BAD: notes do not go through the limiter bus")
    bad += 1
print("  sound gate: %s" % ("ok" if not bad else "bad"))
raise SystemExit(1 if bad else 0)
PY

need 'function getBus'
need 'comp.ratio.value = 12'
need 'function makeSoftClip'
need 'createWaveShaper'
need 'playKidMelody'
need 'id="modalTest"'
need 'Test sound'


need 'data-ms="600000">10m'
need 'data-ms="2400000">40m'
need 'data-ms="3000000">50m'
need 'data-ms="3600000">60m'
need 'id="manualClear"'
need 'function clearManualTyped'
# option 1 drops the -5m / -1m / +1m / +5m and -10s / +10s / +30s row
if grep -qE 'adjustRow|adjust-row|adjust-sep|data-ms="-' index.html; then
  echo "  FOUND (bad): the step row is back"
  fail=1
else
  echo "  step row removed"
fi

echo "== typed MM / SS boxes: empty at the start, cleared by a tap, used by START ==="
python3 - <<'PY2' || fail=1
import io, re
bad = 0
text = io.open("index.html", encoding="utf-8").read()
for want, label in (('id="inMin"', "MM box"), ('id="inSec"', "SS box"),
                    ('placeholder="MM"', "MM hint"), ('placeholder="SS"', "SS hint")):
    if want not in text:
        print("  MISSING: %s (%s)" % (want, label))
        bad += 1
for gone in ('value="05"', 'value="00"', "fillManual"):
    if gone in text:
        print("  FOUND (bad): %s" % gone)
        bad += 1
for line in ('value="" placeholder="MM"', 'value="" placeholder="SS"'):
    if line not in text:
        print("  MISSING: %s" % line)
        bad += 1
for fn in ("function manualTap", "onfocus = manualTap", "onclick = manualTap",
           "if (mm === 0 && ss === 0) return;",
           "if (!k.running && !k.paused) readManual();"):
    if fn not in text:
        print("  MISSING: %s" % fn)
        bad += 1
print("  typed-box gate: %s" % ("ok" if not bad else "bad"))
raise SystemExit(1 if bad else 0)
PY2

echo "== START closes the popup once the run is going =="
python3 - <<'PY' || fail=1
import io
bad = 0
text = io.open("index.html", encoding="utf-8").read()
at = text.find("startBtn.onclick = function")
body = text[at:at + 1200] if at >= 0 else ""
for line in ("var wasRunning = k.running;", "k.start();",
             "if (!wasRunning && k.running) {", "closeTimer();"):
    if line not in body:
        print("  MISSING in the START handler: %s" % line)
        bad += 1
print("  START leaves the popup and keeps the countdown: %s" % ("ok" if not bad else "bad"))
raise SystemExit(1 if bad else 0)
PY

echo "== timer log: today's log in the popup, the whole week behind LOG =="
need 'id="logBtn"'
need 'id="logSheet"'
need 'id="logClose"'
need 'id="logDays"'
need 'id="logFilter"'
need 'id="logClear"'
need 'id="modalLog"'
need 'Today&rsquo;s log'
need 'data-kid="-1"'
need 'var LOG_KEY = "wasaga-beach.log"'
need 'var LOG_DAYS = 7'
need 'function logBegin'
need 'function logEnd'
need 'function logTrim'
need 'function renderModalLog'
need 'function renderFullLog'
need 'function openLog'
need 'function logClearTap'
need '.log-list'
need '.log-days'
# a run ends at 00:00: both the length that was set and the time left clear
python3 - <<'PY' || fail=1
import io
bad = 0
text = io.open("index.html", encoding="utf-8").read()
at = text.find("KidTimer.prototype.finish")
body = text[at:at + 900] if at >= 0 else ""
for line in ("this.setMs = 0;", "this.leftMs = 0;", "this.up = true;", "this.accrue(now);"):
    if line not in body:
        print("  MISSING in finish(): %s" % line)
        bad += 1
if "this.leftMs = this.setMs;" in body:
    print("  FOUND (bad): finish still holds the length it was set to")
    bad += 1
print("  finish() goes back to 00:00: %s" % ("ok" if not bad else "bad"))
raise SystemExit(1 if bad else 0)
PY

echo "== night mode: 22:00 to 06:30, plus the NIGHT button =="
need 'id="nightBtn"'
need 'aria-pressed'
need 'function syncNight'
need 'function toggleNight'
need 'function dayPartName'
need 'function torontoNow'
need 'NIGHT_FROM_MIN'
need 'NIGHT_TO_MIN'
need 'html.is-night .kid-cell'
need 'html.is-night .memo-cell'
need 'html.is-night .modal-card'
need 'kidBlinkNight'
need 'syncNight()'

memo_save=$(grep -c 'memoSave' index.html || true)
echo "  memo SAVE buttons left: $memo_save (must be 0)"
[ "$memo_save" = "0" ] || fail=1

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
