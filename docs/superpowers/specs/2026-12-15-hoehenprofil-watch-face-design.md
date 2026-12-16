# Selftopo watch face (Höhenprofil): design

Dec 15, 2026 · @Johannes Vollmer

## Intent

A custom Connect IQ watch face for Johannes's Garmin fēnix 7 that brings the Selftopo idea to the wrist: the day's Body Battery curve drawn as a mountain profile, with the current vitals beside it.

- **For whom:** Johannes, on his own watch. Other users are not in scope for version 1.
- **Why:** the three store watch faces he uses can only be changed through their settings. He wants a face whose content, grouping and look he decides, and that fits Selftopo.
- **What success looks like (Claude's reading):** one glance answers "how charged am I, and how did today go", next to time, date, weather, sun, altitude, steps and calories.

The working name of the design is Höhenprofil (elevation profile).

## Goals, non-goals and anti-goals

**Goals**

- Show eleven values in five groups, top to bottom: watch, time, outside, body, activity.
- Draw Body Battery since midnight as a layered mountain, coloured by its current state.
- Show the watch battery as a segmented arc along the top edge, with icon and percent.
- Stay readable at a glance on the fēnix 7 display.
- Work offline: every value comes from the watch itself.

**Non-goals for version 1**

- Training Readiness and HRV. The SDK does not expose them, and Johannes dropped them.
- Fetching data from Selftopo or the internet.
- Devices other than the fēnix 7 with the 260 px display.
- Settings on the watch or in the phone app. Thresholds and colours are fixed (Claude's call).
- A seconds display.
- Tapping a value to open its widget (Claude's call).
- A Connect IQ Store release. Version 1 is copied to the watch by cable (Claude's call).
- A "Selftopo" wordmark on the face. Johannes removed it.

**Anti-goals**

- A plain grid of text tiles. Johannes rejected the first draft as boring.
- A crash or the "IQ!" error icon when a value is missing. Every field degrades to a dash.
- Noticeably higher battery drain than his current watch face.

## Constraints and device facts

The fēnix 7 has a 260 × 260 px round display with 64 colours and runs API level 5.2, so every API this design needs is available on paper. Rows marked "not verified" must be checked during planning.

| Topic | Fact | Status |
| --- | --- | --- |
| Display | 260 × 260 px, round, memory-in-pixel, 64 colours | Verified: [Compatible devices](https://developer.garmin.com/connect-iq/compatible-devices/), row "fēnix 7 / quatix 7" |
| API level | 5.2 | Verified: same page |
| Complications | Native types exist since API 4.2.0 for battery, altitude, sunrise, sunset, heart rate, stress, Body Battery, steps and calories. No type exists for Training Readiness or HRV. | Verified: [Toybox.Complications](https://developer.garmin.com/connect-iq/api-docs/Toybox/Complications.html) |
| Body Battery and stress history | `SensorHistory.getBodyBatteryHistory` and `getStressHistory` exist since API 3.3.0, return values from 0 to 100 and need the SensorHistory permission. `:period` takes a sample count, a duration, or null for everything. How far back history reaches depends on the device. | Verified: [Toybox.SensorHistory](https://developer.garmin.com/connect-iq/api-docs/Toybox/SensorHistory.html) |
| History pitfalls | Samples can be null. Passing a duration as `:period` has crashed on some devices. | Forum reports, not verified |
| Weather and sun | `Weather.getCurrentConditions()` exists since API 3.2.0. `getSunrise` and `getSunset` take a location and a date and return a moment or null, since API 3.3.0. | Verified: [Toybox.Weather](https://developer.garmin.com/connect-iq/api-docs/Toybox/Weather.html) |
| Altitude | `Activity.getActivityInfo().altitude` works in watch faces and refreshes about once a minute. | Forum reports, not verified |
| Polygons | `Dc.fillPolygon` takes at most 64 points. Reports advise staying below 60. | Forum reports, not verified |
| Fonts | Custom fonts are bitmap fonts (BMFont `.fnt` plus `.png`). A `filter` attribute limits the glyphs. Large fonts cost memory. | Forum reports, not verified |
| Unit tests | Run No Evil (`Toybox.Test`) runs only inside the simulator. Tests are compiled in with `--unit-test`. | From a search summary of Garmin's unit testing page, which could not be opened |
| Redraw rate | A watch face redraws once per minute in normal use. | From memory, not verified |
| Memory limit | The limit for watch faces on the fēnix 7 is unknown. | Open |

Process constraints from Johannes: everything on GitHub is in English, and every change gets a user story with tested acceptance criteria, its own semantic version, and changelog and README updates.

## Approaches

Four decisions shaped the design. Johannes made the first two. The last two are Claude's calls for him to confirm.

| Decision | Options considered | Picked | Why |
| --- | --- | --- | --- |
| Visual concept | **Höhenprofil:** Body Battery history as a mountain. **Cockpit:** huge stacked digits with gauge arcs on the edge. **Chrono:** analog hands with three subdials. | Höhenprofil (Johannes) | It is the only concept that shows the course of the day, and it fits the Selftopo name. Cockpit reads fastest but shows current values only. Chrono's hands cover values at times. |
| Training Readiness and HRV | **Read on the watch:** not possible, the SDK gives no access. **Fetch from Selftopo in the background:** only as fresh as the last sync, and the watch would need a reachable data file. **Leave out.** | Leave out (Johannes) | The face stays offline and simple. |
| Reading the data | **Classic Toybox modules**, polled on each redraw. **Complications API** for every value. **A mix.** | A mix (Claude's call): classic modules for all values, Complications for the watch battery only | The mountain needs `SensorHistory` anyway, and the classic calls are synchronous and widely documented. Johannes asked for `COMPLICATION_TYPE_BATTERY` by name. |
| Drawing | **Direct drawing** on the device context from a computed layout. **XML layouts** with drawables. **A pre-rendered buffer bitmap.** | Direct drawing (Claude's call) | Mountain, arc and layered digits need custom drawing in any case, so one code path is simpler and its geometry can be unit tested. A buffer costs memory and is only worth adding if redraws prove slow. |

## Face layout

The face stacks five groups from top to bottom, and the mock-up Johannes approved is the visual reference. Positions are targets in pixels on the 260 × 260 display, scaled from the mock-up. The builder may shift elements by a few pixels to fit real font metrics.

![Approved mock-up of the Höhenprofil watch face with example values](../../mockup/selftopo-watchface-mock.png)

All values in the mock-up are example data.

| Group | Element | Shows | Position | Look |
| --- | --- | --- | --- | --- |
| Watch | Battery arc | One continuous, anti-aliased arc, filled from its start by the battery percent, the rest empty | Arc of radius 121 around the centre, 7 thick, from 318° over the top to 42° | Filled part light grey, empty part dark grey |
| Watch | Battery label | Battery icon (body 14 × 8 with terminal nub, filled by the percent) and percent | Centred, baseline y 40, at least 4 px above the clock digits | Icon light grey with its fill red at 10 % or less, percent white in 11 px digits |
| Time | Date | Weekday in a pill, day of month, month | Centred on x 45, baselines y 64, 86 and 98 | Pill dark petrol with mint text, day white, month grey |
| Time | Clock | Hours and minutes | Centred on x 130, baseline y 90 | Hours white, minutes and colon in one solid mint tone; no cut lines (changed from four layered shades and three black cuts on 16 Dec 2026) |
| Time | Sun | Icon, time of the next sunrise or sunset, label | Centred on x 215, icon ending at y 66, baselines y 86 and 98 | Icon terracotta, time white, label grey |
| Outside | Weather | Condition icon, current temperature, today's low | Icon at x 74, baseline y 118 | Low temperature smaller and grey |
| Outside | Altitude | Mountain icon, altitude with unit | Icon at x 140, baseline y 118; moves right to stay 6 px after wide temperatures | Unit smaller and grey |
| Body | Mountain | Body Battery from 00:00 until now | x 27 to 234 spans 24 hours, y 199 to 127 spans 0 to 100 | Four bands of 25 points each, darkest at the bottom, with a light ridge line on top |
| Body | Now marker | Current time and value on the mountain | Dot on the ridge at the current time, dashed line down to the base | White dot with a light ring |
| Body | Time axis | Daylight bar and hour labels 6, 12 and 18 | Bar from y 200, 4 px high, directly under the mountain; labels in 11 px digits on baseline y 216 | Night dark grey, daylight bright terracotta |
| Body | Current values | Body Battery, pulse with a heart, stress | Icons at x 202, digits from x 221, baselines y 143, 165 and 186 | Body Battery larger and tinted, heart filled and red |
| Activity | Steps and calories | Icon and number each | The pair centred on x 130 (14 px between the groups, 5 px from icon to number), baseline y 233 | Icons terracotta, digits white |

**Sizes.** Digit heights are 44 px for the clock, 15 px for the day and the sun time, 14 px for the Body Battery value and 11 px for all other numbers. Icons are 14 px. Text labels are about 9 px, which may prove too small on the watch.

**Typefaces in the mock-up.** Digits use Bebas Neue, labels a plain sans-serif, icons the Tabler outline set. On the watch they become bitmap fonts.

**Colours in the mock-up**, to be mapped to the nearest of the 64 display colours:

| Role | Values |
| --- | --- |
| Text and greys | `#FFFFFF`, `#D1D1D1`, `#B3B3B3`, `#878787`, `#2C2C2C` |
| Minutes | `#5DCAA5` (one tone; the mock-up's four shades `#9FE1CB`, `#7DD5B8`, `#5DCAA5`, `#3FB48D` are no longer used) |
| Weekday pill | `#22383C` with `#9FE1CB` text |
| Sun, daylight, steps, calories | `#C97B4A` |
| Heart | `#E24B4A` |
| Mountain bands, top to bottom (good state) | `#639922`, `#3B6D11`, `#27500A`, `#173404` |
| Ridge line and Body Battery value | `#C0DD97` |
| State icons (good) | `#97C459` |

**Colours on the device.** The fēnix 7 shows 64 colours, each channel 0x00, 0x55, 0xAA or 0xFF. Its reflective display shows mixed tones dull and light pastels almost white (photo check on 16 Dec 2026), so the colours that carry meaning are saturated. `Palette.device` maps the mock-up colours above to these values; colours not listed are rounded per channel.

| Role | On the device |
| --- | --- |
| Mountain bands, green level, top to bottom | `#AAFF00`, `#00FF00`, `#00AA00`, `#005500` |
| Mountain bands, orange level, top to bottom | `#FFAA00`, `#FF5500`, `#AA5500`, `#550000` |
| Mountain bands, red level, top to bottom | `#FF5555`, `#FF0000`, `#AA0000`, `#550000` |
| Clock: hours, minutes and colon | `#FFFFFF`, `#00FFAA` |
| Ridge line, bolt and Body Battery value per level (green, orange, red) | `#00FF00`, `#FFAA00`, `#FF0000` |
| Time axis: night, daylight | `#555555`, `#FF5500` (brighter than the terracotta `#AA5500` of sun, steps and calories) |
| Stress icon per level (rest, low, medium, high) | `#00AAFF`, `#FFFF00`, `#FFAA00`, `#FF0000` |
| Bolt, Body Battery value and stress icon without a value | `#AAAAAA` |

## Data sources

Every value is read on the watch on each redraw, through one provider module. Entries marked "verify" come from memory and must be checked against the API docs.

| Value | Primary source | Fallback |
| --- | --- | --- |
| Time and date | System clock and Gregorian calendar info (verify) | None needed |
| Watch battery | Complication `COMPLICATION_TYPE_BATTERY` | `System.getSystemStats().battery` (verify) |
| Weather | `Weather.getCurrentConditions()`: condition, temperature and today's low (field names: verify) | Dash |
| Sunrise and sunset | `Weather.getSunrise` and `getSunset` for today and tomorrow, using the location of the current weather observation (verify) | Complications `SUNRISE` and `SUNSET`, then dash |
| Altitude | `Activity.getActivityInfo().altitude` | Complication `ALTITUDE`, then dash |
| Body Battery, current and history | `SensorHistory.getBodyBatteryHistory` | Dash and an empty chart |
| Pulse | `Activity.getActivityInfo().currentHeartRate` (verify) | Newest `SensorHistory.getHeartRateHistory` sample, then dash |
| Stress | Newest `SensorHistory.getStressHistory` sample | Dash |
| Steps and calories | `ActivityMonitor.getInfo()` (verify) | Dash |

**Permissions.** The face needs the SensorHistory permission. Whether Complications needs a permission of its own must be checked. The face requests neither Communications nor Positioning.

## Behaviour and rules

The face redraws completely once per minute and shows no seconds.

**State colours.** Body Battery and stress are coloured by state. The thresholds follow Garmin's levels from the [Body Battery](https://www8.garmin.com/manuals/webhelp/GUID-D3BE589F-1A6C-4B6F-9ABC-07DB9AA6C739/EN-US/GUID-E944BD19-189D-4477-B72D-58A0B28BEE1E.html) and [stress](https://www8.garmin.com/manuals/webhelp/legacy/EN-GB/GUID-9282196F-D969-404D-B678-F48A13D8D0CB.html) manual pages. Johannes confirmed both on 15 Dec 2026.

| Value | Level | Range | Colour |
| --- | --- | --- | --- |
| Body Battery | High | 76 to 100 | Green |
| Body Battery | Medium | 51 to 75 | Green |
| Body Battery | Low | 26 to 50 | Orange |
| Body Battery | Very low | 5 to 25 (values below 5 count here too) | Red |
| Stress | Rest | 0 to 25 | Blue |
| Stress | Low | 26 to 50 | Yellow |
| Stress | Medium | 51 to 75 | Orange |
| Stress | High | 76 to 100 | Red |

Garmin itself draws Body Battery in blue at every level. The face colours it by level on purpose, so an empty battery shows at a glance. The stress colours match those on Johannes's watch.

- The current Body Battery level colours the whole mountain, the ridge, the bolt icon and the Body Battery number. Green, orange and red each have four band shades.
- The current stress level colours the stress icon only.

**Mountain.**

1. Read the Body Battery history newest first, without a duration option, and stop at local midnight.
2. Drop null samples.
3. Average the samples into 30-minute buckets, which gives at most 48 points per day.
4. Skip empty buckets and connect their neighbours with a straight line.
5. Draw the four bands so that no polygon has more than 60 points. With 48 points and two base corners, one outline fits.
6. Put the now marker at the current time and the newest value.

At 00:00 the mountain starts empty. If the history does not reach back to midnight, the mountain starts where the history starts.

**Sun.** The sun element shows the next event among today's sunrise, today's sunset and tomorrow's sunrise, with the label "Aufgang" or "Untergang" and the matching icon. The daylight bar spans today's sunrise to today's sunset on the time axis. Without sun data the bar is left out.

**Watch battery.** The filled part of the arc is the percent of its length, from its left end over the top (changed from 36 segments on 16 Dec 2026). The arc turns red at 10 percent or less (confirmed by Johannes on 15 Dec 2026).

**Formats.**

- The clock follows the device's 12 or 24 hour setting and always shows two hour digits. Version 1 has no AM/PM marker (Claude's call).
- Temperature and altitude follow the device's unit settings.
- Steps and calories use a thousands separator and no unit.
- Weekday, month and the sun label follow the device language, in German and English, with English as the default (Claude's call).
- Weather uses seven icons: clear, partly cloudy, cloudy, rain, snow, thunderstorm and fog. Version 1 has no night variants (Claude's call).

**Missing data.** A value that cannot be read shows a dash next to its icon. No missing value may stop the rest of the face from drawing.

## Architecture

The face is a Monkey C project for the Connect IQ SDK, split so that everything except sensor access and drawing is pure logic that unit tests can cover.

| Part | Responsibility | Checked by |
| --- | --- | --- |
| `FaceData` | One snapshot of all values per redraw. Any value can be null. | Serves as test input |
| `DataProvider` | Reads the Toybox modules and the battery complication, guards every call with a capability check and null handling, and returns a `FaceData`. It is the only part that touches sensors. | Simulator and watch |
| `Rules` | Pure functions: state from value, next sun event, history bucketing, number and date formatting. | Unit tests |
| `Layout` | Geometry for 260 × 260: element positions and the mapping from time and Body Battery to pixels. Pure. | Unit tests |
| `Renderer` | Draws the five groups from a `FaceData` and the `Layout`, one method per group. | Simulator screenshots |
| `FaceView` | The watch face class. On each update it asks the provider for data and hands it to the renderer. | Simulator and watch |
| Resources | Bitmap fonts for digits and icons, strings in German and English. | Simulator and watch |

**Decided.** Monkey C on the Connect IQ SDK, one target device (`fenix7`), direct drawing, and the data sources listed above.

**Left to the builder.** Font tooling and exact glyph sizes, the mapping of mock-up colours to the device palette, how the bands are clipped, whether the bucketed history is cached between redraws, and file and class naming beyond the parts above.

## Testing and acceptance

Version 1 is accepted when Johannes has worn it for a day and confirms that it reads well and matches the watch's own values.

**Unit tests** (Run No Evil) cover every rule and the geometry:

- State for Body Battery and stress at each threshold and on both sides of it.
- Next sun event before sunrise, during the day, after sunset, and with missing sun data.
- The filled part of the battery arc at 0, 25, 50 and 100 percent and without a value, and the red switch at 10 and 11 percent.
- History bucketing with full data, null samples, gaps, no data, and data that starts after midnight.
- Point count of one outline never above 50.
- Mapping of time and Body Battery to pixels at the corners: 00:00, 24:00, 0 and 100.
- Formatting of clock, date, thousands separator, and the dash for null.

**Simulator checks** on the `fenix7` profile compare a screenshot with the mock-up in these data states: all values present, no weather, no Body Battery history, low watch battery, medium state and bad state.

**On the watch**, Johannes checks:

- Each value matches the watch's own widget within one minute.
- All text is readable at arm's length, indoors and in daylight.
- After 24 hours the face has not crashed, and battery drain is not noticeably higher than before.

Each of these checks becomes a Given/When/Then criterion on its GitHub story, with at least one automated test wherever a test is possible.

## Delivery and process

The work follows Johannes's Definition of Ready and Definition of Done.

- **Repository.** A new public repository `selftopo-watchface` under `sh4rkfx`, created from `sh4rkfx/project-template` (confirmed by Johannes on 15 Dec 2026).
- **Stories.** Every change has a user story in the form "As a … I want that … so that …" with Given/When/Then criteria, grouped into features and epics on the GitHub board.
- **Versions.** Every merge to main is a tagged semantic version with a changelog entry. Version 1.0.0 is the first build Johannes accepts on the watch.
- **Language.** Code, stories, commits and docs are in English.
- **This document** moves into the repository as `docs/superpowers/specs/2026-12-15-hoehenprofil-watch-face-design.md` once the repository exists.

Proposed epics:

1. Project setup: SDK, build, test run, and an empty face on the simulator.
2. Data: provider and snapshot for all values.
3. Rules and layout, with unit tests.
4. Rendering of the five groups.
5. Fonts, icons and colours for the device.
6. Acceptance on the watch and release 1.0.0.

**Build environment.** Building, the simulator and the tests need the Connect IQ SDK and a developer key. Whether they can run in Claude's cloud workspace or in GitHub Actions has not been checked. A third-party action, `matco/action-connectiq-tester`, exists. Its Docker image is described with SDK 7.1.1 and has not been evaluated.

**Installing.** Version 1 is installed by copying the built file to the watch over USB (from memory, not verified). On the watch the face is listed as "Selftopo Höhenprofil" (Claude's call).

**Licences.** The mock-up uses Bebas Neue and Tabler Icons. Their licences must be confirmed before their glyphs ship in the repository.

## Open points, risks and calls

Nothing blocks planning. Johannes has confirmed all defaults, and the risks below are the first things to check.

**Defaults to confirm**

- [ ] Confirmed on 15 Dec 2026: state levels and colours for Body Battery and stress, as under Behaviour and rules.
- [ ] Confirmed on 15 Dec 2026: the watch battery arc turns red at 10 percent or less.
- [ ] Confirmed on 15 Dec 2026: a new public repository `selftopo-watchface`, created from the project template.

**Calls Claude made**

- No settings, no tap actions and no store release in version 1.
- Classic Toybox modules for all values, the Complications API for the watch battery only.
- Direct drawing from a computed layout.
- Body Battery history averaged into 30-minute buckets.
- Two hour digits always, and no AM/PM marker.
- German and English strings, English as the default.
- Seven weather icons without night variants.
- The split into provider, rules, layout and renderer.

**Risks**

| Risk | Effect | First check |
| --- | --- | --- |
| Body Battery history may not reach back to midnight | The mountain starts later in the day | Read the history on the watch in epic 2 |
| Only 64 colours | The four band shades and the four minute shades may collapse to two or three | Palette test on simulator and watch in epic 5 |
| Labels of about 9 px | Weekday, month, sun label and hour labels may be unreadable | Try the smallest system font on the watch and enlarge the labels if needed |
| Large digit font | The 44 px clock digits may cost too much memory | Limit the font to digits and colon, then measure in the simulator |
| Unknown memory limit | The face may fail to load | Look up the limit and measure peak memory in epic 1 |
| Complications may behave differently on simulator and watch | Wrong or missing battery value | Keep the system stats fallback |
| Weather and sun data depend on the phone connection | Stale or missing values | The dash rule covers it |
| Tests and CI for Monkey C | The project template's checks and test dashboard may need adapting | Epic 1 |
| Build environment | Claude may not be able to build or run the simulator itself | Decide in planning whether builds run on Johannes's computer or in CI |
