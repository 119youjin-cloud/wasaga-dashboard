# Wasaga Beach — Home Dashboard

A single-page, e-ink style landscape dashboard made for an old iPad (iPad 4, iOS 10.3.3 Safari):

- **Clocks** — one tall box on the left: Toronto local time (EST/EDT daylight saving calculated from UTC) as the big clock, with the date and time-zone line, and Seoul time (KST, UTC+9) on a second line under a dashed rule. Refreshed every 15 seconds.
- **Weather** — Wasaga Beach current temperature, feels-like, humidity, wind, a one-line "Precip today" summary of when rain or snow is due for the rest of the day (hourly precipitation probability and weather codes grouped into time ranges), and a 5-day forecast from the free [Open-Meteo](https://open-meteo.com/) API, refreshed every 15 minutes. The weather box and the left column always end on the same line.
- **Family memo** — the big panel under the clock is a note pad written directly on the page. Tap the paper, type, and every keystroke is saved to this browser's `localStorage`, so the note survives a reload, the 15-minute weather refresh, and the iPad going to sleep; the header shows when it was last saved (`SAVED DEC 13, 1:28 AM`). `SAVE` writes it again and closes the on-screen keyboard. `CLEAR` asks first (`CLEAR?`) and erases the note and its stored copy on the second tap; the question reverts after 4 seconds, and there is no browser confirm dialog. If `localStorage` is blocked the pad still works and says `CANNOT SAVE`.

The note never leaves the device: it is not fetched from the repo, not sent anywhere, and a weather refresh only redraws the weather.

No accounts, no trackers, and the memo is stored only on the device. It is plain HTML/CSS/ES5 JavaScript in one file, so it also runs on very old browsers (iOS 10.3.3 Safari).

Live: https://119youjin-cloud.github.io/wasaga-dashboard/

Weather data by Open-Meteo.com (CC BY 4.0).
