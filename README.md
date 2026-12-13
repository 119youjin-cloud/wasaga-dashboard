# Wasaga Beach — Home Dashboard

A single-page, e-ink style landscape dashboard made for an old iPad (iPad 4, iOS 10.3.3 Safari):

- **Clocks** — Toronto local time (EST/EDT daylight saving calculated from UTC) and Seoul time (KST, UTC+9), refreshed every 15 seconds.
- **Weather** — Wasaga Beach current temperature, feels-like, humidity, wind, and a 5-day forecast from the free [Open-Meteo](https://open-meteo.com/) API, refreshed every 15 minutes.
- **Family memo** — a full-width memo strip at the bottom, read from `memos.json` (fetched with a cache-busting `?t=` timestamp every 15 minutes). The current memo is also written into `index.html` as a fallback, so it shows even before the network answers. To change it, edit `memos.json`:

```json
{
  "updated": "2026-12-13",
  "groups": [
    { "label": "TV Time", "items": ["Justin: 1 hr", "Harry: 2 hrs", "Jayden: 1 hr"] }
  ]
}
```

`label` is optional; each group prints on the strip as `LABEL item · item · item`.

No accounts, no personal data, no trackers. It is plain HTML/CSS/ES5 JavaScript in one file, so it also runs on very old browsers.

Live: https://119youjin-cloud.github.io/wasaga-dashboard/

Weather data by Open-Meteo.com (CC BY 4.0).
