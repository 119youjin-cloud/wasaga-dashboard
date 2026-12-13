# Wasaga Beach — Home Dashboard

A single-page, e-ink style landscape dashboard made for an old iPad (iPad 4, iOS 10.3.3 Safari):

- **Clocks** — one tall box on the left: Toronto local time (EST/EDT daylight saving calculated from UTC) as the big clock, with the date and time-zone line, and Seoul time (KST, UTC+9) on a second line under a dashed rule. Refreshed every 15 seconds.
- **Weather** — Wasaga Beach current temperature, feels-like, humidity, wind, a one-line "Precip today" summary of when rain or snow is due for the rest of the day (hourly precipitation probability and weather codes grouped into time ranges), and a 5-day forecast from the free [Open-Meteo](https://open-meteo.com/) API, refreshed every 15 minutes. The weather box and the left column always end on the same line.
- **Family memo** — the big panel under the clock, filling the rest of the left column, read from `memos.json` (fetched with a cache-busting `?t=` timestamp every 15 minutes). The current memo is also written into `index.html` as a fallback, so it shows even before the network answers. To change it, edit `memos.json`:

```json
{
  "updated": "2026-12-13",
  "groups": [
    { "label": "TV Time", "items": ["Justin: 1 hr", "Harry: 2 hrs", "Jaden: 1 hr", "Benjamin: 0 hrs"] }
  ]
}
```

Each group is drawn as a small heading plus one line per item; an item written as `Name: value` puts `Name` on the left and `value` in monospace on the right, so the panel reads like a big ledger from across the room. `label` is optional, and any number of groups and items stack down the panel.

No accounts, no personal data, no trackers. It is plain HTML/CSS/ES5 JavaScript in one file, so it also runs on very old browsers.

Live: https://119youjin-cloud.github.io/wasaga-dashboard/

Weather data by Open-Meteo.com (CC BY 4.0).
