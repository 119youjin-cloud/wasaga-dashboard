# Wasaga Beach — Home Dashboard

A single-page, e-ink style landscape dashboard made for an old iPad (iPad 4, iOS 10.3.3 Safari):

- **Top row, left column (40%).** Toronto local time (EST/EDT daylight saving calculated from UTC) as the big clock, with the date and time-zone line, and Seoul time (KST, UTC+9) on the card's bottom edge under a dashed rule. Refreshed every 15 seconds. The clock card takes 63% of the column so the time can be large on the wall; under it sits a low **Today's Korean Word** card, one of 56 basic words (`눈 · nun · Snow`) picked from the built-in `KOREAN_WORDS` list by the local date, so the children get a new word every midnight. Only the word itself is Korean; the labels stay English.
- **Top row, right column (60%) — weather.** Wasaga Beach current temperature and conditions, feels-like, humidity, wind, today's high/low, a one-line "Precip today" summary of when rain or snow is due for the rest of the day (hourly precipitation probability and weather codes grouped into time ranges), and the 5-day forecast from the free [Open-Meteo](https://open-meteo.com/) API, refreshed every 15 minutes. Nothing was dropped to make room; the free height lets the forecast rows breathe.
- **Bottom of the page, full width — four family memo pads.** `FAMILY MEMO` runs from the left edge to the right edge along the bottom, one row of four equal pads: Justin, Harry, Jaden, Benjamin. Each pad is its own `<textarea>` saved to this browser under its own `localStorage` key (`wasaga-beach.memo.justin` and so on, plus a `.savedAt` stamp), so one child's note can never land in another's square.

Each pad:

- Tap it and type: every keystroke is saved to `localStorage`, so the note survives a reload, the 15-minute weather refresh, and the iPad going to sleep. The pad header shows when it was last saved (`SAVED DEC 13, 8:55 AM`).
- `SAVE` writes it again. `CLEAR` asks first (`CLEAR?`) and erases that pad and its stored copy on the second tap; the question reverts after 4 seconds, and there is no browser confirm dialog. Only the tapped pad is cleared.
- If `localStorage` is blocked the pads still work and say `CANNOT SAVE`.

The notes never leave the device: they are not fetched from the repo, not sent anywhere, and a weather refresh only redraws the weather. The Korean word comes from the page itself, so it needs no network either.

Below 721 px wide, or on any portrait screen, the page stacks into one column (clock, word of the day, weather, then the four pads) and scrolls; each pad keeps a minimum height so it never squashes. Between 721 px and 900 px wide in landscape the type is held at fixed sizes instead of scaling with the viewport.

In landscape nothing is laid out with flexbox and no block takes `height: 100%` of a flex parent: the bar, the two cards of the top row and the memo panel are absolutely placed and measured in percentages of the page height, so they always add up to one screen. iOS 10 Safari measures `vh` with the address bar folded away, so a small script also pins the page to `window.innerHeight` on load, resize and rotation; that keeps the memo row visible with the Safari bar showing (about 690 px) and with it hidden (768 px). Inside each pad the name/status line, the writing area and the Save/Clear bar are pinned with `position: absolute`, so old WebKit cannot overlap them.

No accounts, no trackers, and the notes are stored only on the device. It is plain HTML/CSS/ES5 JavaScript in one file, so it also runs on very old browsers (iOS 10.3.3 Safari).

Live: https://119youjin-cloud.github.io/wasaga-dashboard/

Weather data by Open-Meteo.com (CC BY 4.0).
