# Wasaga Beach — Home Dashboard

A single-page, e-ink style landscape dashboard made for an old iPad (iPad 4, iOS 10.3.3 Safari):

- **Top row, left column (34%).** Toronto local time (EST/EDT daylight saving calculated from UTC) as the big clock, the date spelled out in full (`Sunday, December 13, 2026`) so the children learn it, a dashed rule, and the Seoul time in Korean (`서울 · 오후 12:20 (12월 14일 월요일)`) centred in the band under the rule (a table-cell centres it, the same gap above and below). Refreshed every 15 seconds. Under it, **Today's Korean Word**: one of 56 basic words (`눈 · nun · Snow`) picked from the built-in `KOREAN_WORDS` list by the local date, so the children get a new word every midnight.
- **Top row, middle column (42%) — weather.** Wasaga Beach current temperature and conditions, feels-like, humidity, wind, today's high/low, **the next four 3-hour time slots as four small cards in two lines each** (the time beside a line icon for the sky, then the degrees beside the rain chance), **the 5-day forecast from tomorrow** (Mon–Fri, Open-Meteo asked for 6 days and today skipped, since today is the big reading above), refreshed every 15 minutes, and one footer line (`Updated Dec 13, 9:30 AM · LIVE · auto-refresh every 15 min` … `Data: Open-Meteo`). The card keeps its frame, but the type is sized up to fill each band: the reading and its condition in `vh`, the forecast table at 1.74vw, so a row reads from the sofa without crowding the rules or the next column at 1024×690, 1024×748 and wider screens.
- **Top row, right column (22%) — four kids timers.** `KIDS TIMERS` holds one cell per child, top to bottom: Justin (원준), Harry (현서), Jaden (민서), Benjamin (서준). A cell shows the time left (`MM:SS`), its state (`TAP TO SET`, `RUNNING`, `PAUSED`, `READY`, `TIME'S UP`) and the time used today (`TODAY 20M`).
- **Bottom of the page, full width (27% of the height) — four memo pads.** No header line: just one row of four equal pads at the top of the panel, English and Korean names; each pad writes as you type and has a two-tap `CLEAR`, sitting between the dashed rule and the pad edge with a small gap on both sides.
- **Night mode, 22:00 to 06:30 Toronto time.** The whole wall turns dark by itself so a dark living room is not lit up, and goes back to the bright e-ink paper at 06:30. Three small buttons sit in the header: `LOG` opens the timer log, `NIGHT` switches the dark by hand for a look during the day or a brighter minute at night, and `REFRESH` redraws the clock and the weather.

## Timer log

Every run that was **started** is written down, so the wall remembers what the children did with their time. It lives in this iPad's `localStorage` (`wasaga-beach.log`) and never leaves the device.

- A row is written the moment `START` is pressed — a time that was only picked is not a run. Each row keeps the Toronto date, the child, the start time (`17:10`), the length that was set (`30m`, `20m 30s`), the state and the end time.
- `PAUSE` then `START` continues the same row instead of writing a second one. `RESET` closes it as `stopped 17:41`. Running to `00:00` closes it as `done 17:40`. Picking a new preset or typing a new time while a run is going (or held on pause) closes that run as `stopped`.
- **The popup's `TODAY'S LOG`** sits under the `START / PAUSE / RESET / TEST SOUND` row, below a thin dashed rule: that child's runs for today, newest first (`17:10 · 30m set · done 17:40`, `18:05 · 20m set · running`), or `No runs today`. The list scrolls inside itself (14% of the wall's height) so the popup never grows off the screen.
- **`LOG` in the header** opens the whole week: the last seven Toronto days, newest first, grouped under `TODAY 12/14`, `SUN 12/13` … Each row names the child. `All / Justin / Harry / Jaden / Benjamin` filters to one child, and `CLEAR ALL` asks first (`CLEAR?`, falling back after four seconds) and erases the log on the second tap — the same two-tap question the memo pads use, with no browser dialog.
- Rows older than seven days fall away by themselves, and the log never holds more than 240 runs. The list scrolls inside the popup (44% of the height), so the popup keeps its place on a 1024×690 wall as well as a 1024×748 one.
- Day and night both follow the same palette as the rest of the wall.

## Night mode

The page dims itself every night from **22:00 (10:00 PM) to 06:30 (6:30 AM)** Toronto time and returns to the bright paper at 06:30, with no taps needed. The Toronto minute is worked out from UTC the same way the big clock is, so the iPad's own time zone and daylight saving never shift the boundary.

- The clock loop checks the hour every 15 seconds and marks the page `is-night` from `22 * 60` minutes past midnight until `6 * 60 + 30`, and clears it after that.
- The night palette is made for a dark room: the paper is `#080807`, the cards `#111110`, every frame and dashed rule `#2b2b28`, the type a calm warm grey `#9c9a90` with `#6f6d65` for the small labels, and the big numbers one step brighter (`#a9a69b`) so they still read from the sofa. Nothing is white. The four timer cells, the four memo pads and their text areas, the timer popup with its presets and typed `MM:SS` boxes, the header buttons and the `TIME'S UP!` notice all follow it.
- The time-up blink stays: the cell still inverts and blinks, but through its own dimmed `kidBlinkNight` frames (`#2c2c27` against `#0d0d0c`) instead of flashing a near-white block, and the notice uses the same warm grey.
- `NIGHT` beside `REFRESH` is a hand switch for now: it turns the dark on or off and stays where it was put, until the next boundary. When the page crosses 22:00 or 06:30 it goes back to the schedule, so a look during the day never leaves the wall bright at midnight.

The mode is only a class on the page (`is-night`) with plain CSS under it, so it costs no extra request and works with the network down.

## Kids timers

Tap a cell and the big timer for that child opens: `JUSTIN'S TIMER 원준`, the countdown in large digits, `TODAY'S TOTAL: 20m`, presets in tens of minutes `10m 20m 30m 40m 50m 60m`, then a typed `MM : SS` row with `SET` (Enter works, `type="tel"` so the number pad comes up) and its own small `Clear`, and `START` / `PAUSE` / `RESET` / `TEST SOUND` plus `CLOSE ×`.

- A fresh time (preset, typed, after `RESET`) reads `READY · PRESS START` with the button on `START`; only a timer that was started and then paused says `PAUSED` and turns the button into `RESUME`. While it counts, `START` is dimmed and `PAUSE` is the dark button.
- `START` starts (or resumes) the run and closes the popup by itself: the wall comes back and the child's cell counts down there, so nobody has to tap `CLOSE ×` on the way out. The start is written into the log at the same moment. A tap on a dimmed `START` while the run is already counting only leaves the popup as it was.
- A time that was picked but never started is dropped when the popup closes (`CLOSE ×` or a tap on the dark background): the cell goes back to `00:00 · TAP TO SET`. A timer that was started keeps its time and state across the close, running or paused — including the close that `START` does itself.
- The typed boxes open **empty**, with only a faint `MM` / `SS` hint inside, so nothing has to be rubbed out before typing. A tap on a box wipes a leftover `00` on the spot (and selects anything else), and the boxes are emptied again on `CLOSE`, a tap on the dark background, `START`, `RESET` or time-up; the `Clear` beside `SET` does the same and puts the cursor back in `MM` without touching the time already set. Closing never stops a countdown.
- A time can be typed two ways: `SET` (or Enter) commits it, and `START` also uses what is in the boxes, so `6` in `MM` with `SS` left blank starts a 6-minute run in one go. A blank box counts as `0` (`5` + blank = 5:00, blank + `30` = 0:30), and `SET` with both boxes empty leaves the time exactly as it was.

- All four run independently and at the same time.
- Each child keeps his own state in `localStorage` (`wasaga-beach.timer.justin` and so on: running, end stamp, time left, set length, the used-time total and its date). A run to zero, a pause or a reset never loses the minutes already used; the 15-minute weather refresh and a manual reload restore the exact time left.
- The used-time total is stored with the Toronto date; after midnight it starts again from zero. There is no reset button on the wall — the date does it.
- At `00:00` the child's cell inverts and blinks, his own melody rings (Web Audio API, no sound files) until stopped, and a full-screen `TIME'S UP!` names him (every child whose time ran out, if more than one). `STOP ALARM` ends it.
  - A run that reaches `00:00` also clears itself: it goes into the log, and the cell (and the popup) rest at `00:00 · TAP TO SET` instead of holding the length it was set to. `RESET` after that, and a reload, leave the same `00:00`.
  - Justin: high three-note run (C5-E5-G5) · Harry: two bright bells (G5-C6) · Jaden: four slow notes (G4-B4-D5-B4) · Benjamin: rising three notes (E5-G5-B5).
  - Every note is a hard **square** wave at a peak of **0.72–0.82** of full scale (it was a soft sine/triangle at 0.20–0.32), the same sharp tone as the loud sample the family picked. Same iPad volume, roughly three to four times the reach the old chime had, and the hard wave keeps its bite on a small speaker.
  - Jaden's tune, the lowest of the four, was lifted a fifth from C4-E4-G4-E4: that speaker cannot push out a 261 Hz fundamental, so the old low notes came out as a rumble. It is still the lowest and slowest of the four tunes, and it shares no note with another child.
  - A single shared `DynamicsCompressor` sits in front of the speaker as a limiter (threshold −2 dB, ratio 12), with a gentle `WaveShaper` behind it that runs straight through to 0.85 and eases down to 0.96 above that: one tune passes at full level, while two children ringing at once cannot hand the speaker a clipped signal (their sum was measured at 1.09 without it). If the browser has neither node, the notes go straight to the speaker.
  - The speaker is unlocked on the first tap (a silent sample), which is what old iOS Safari needs. `TEST SOUND` in a child's popup plays his tune through the same path, so it can be checked at any time.

Each pad:

- Tap it and type: every keystroke is saved to `localStorage`, so the note survives a reload, the 15-minute weather refresh, and the iPad going to sleep. The pad header shows when it was last saved (`SAVED DEC 13, 8:55 AM`).
- `CLEAR` asks first (`CLEAR?`) and erases that pad and its stored copy on the second tap; the question reverts after 4 seconds, and there is no browser confirm dialog. Only the tapped pad is cleared. The button is a small fixed box (`box-sizing: border-box`, 10px type, 3px 8px padding, 3px down from the dashed rule) inside a bar that no longer clips, because iOS 10 Safari draws a button taller than its padding suggests and used to cut the bottom frame off; it now sits with an even few pixels above and below it.
- If `localStorage` is blocked the pads still work and say `CANNOT SAVE`.

The notes never leave the device: they are not fetched from the repo, not sent anywhere, and a weather refresh only redraws the weather. The Korean word comes from the page itself, so it needs no network either.

Below 721 px wide, or on any portrait screen, the page stacks into one column (clock, word of the day, weather, the four timers, then the four pads) and scrolls; each pad keeps a minimum height so it never squashes. Between 721 px and 900 px wide in landscape the type is held at fixed sizes instead of scaling with the viewport.

In landscape nothing is laid out with flexbox and no block takes `height: 100%` of a flex parent: the bar, the three top-row columns and the memo panel are absolutely placed and measured in percentages of the page height, so they always add up to one screen. iOS 10 Safari measures `vh` with the address bar folded away, so a small script also pins the page to `window.innerHeight` on load, resize and rotation; that keeps the memo row visible with the Safari bar showing (about 690 px) and with it hidden (768 px). Inside each pad the name/status line, the writing area and the Clear bar are pinned with `position: absolute`, so old WebKit cannot overlap them.

No accounts, no trackers, and the notes and timers are stored only on the device. It is plain HTML/CSS/ES5 JavaScript in one file, so it also runs on very old browsers (iOS 10.3.3 Safari).

Live: https://119youjin-cloud.github.io/wasaga-dashboard/

Weather data by Open-Meteo.com (CC BY 4.0).
