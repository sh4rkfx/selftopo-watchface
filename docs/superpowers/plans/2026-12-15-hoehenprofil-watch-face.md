# Höhenprofil Watch Face Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the Selftopo "Höhenprofil" watch face for the Garmin fēnix 7: today's Body Battery as a coloured mountain, with time, date, sun, weather, altitude, vitals, steps, calories and a watch battery arc.

**Architecture:** A Monkey C watch face split into pure logic (`Rules`, `History`, `Layout`), one sensor boundary (`DataProvider` → `FaceData`), and one drawing class (`Renderer`) called from `FaceView.onUpdate`. Pure parts are unit tested with Run No Evil; drawing is checked against the approved mock-up in the simulator and on the watch.

**Tech Stack:** Monkey C, Connect IQ SDK (version fixed in Task 1), target device `fenix7` (API 5.2, 260 × 260, 64 colours), Run No Evil (`Toybox.Test`), GitHub Actions, BMFont bitmap fonts.

**Spec:** `docs/superpowers/specs/2026-12-15-hoehenprofil-watch-face-design.md` (copy of the Claude Doc "Selftopo watch face (Höhenprofil): design", https://claude.ai/artifact/NdBSHmfcA8HYAEteZZYtpi). Mock-up: `docs/mockup/selftopo-watchface-mock.png`.

## Global Constraints

- Repository: public `sh4rkfx/selftopo-watchface`, created from `sh4rkfx/project-template`.
- Everything in the repository (code, comments, issues, commits, docs) is in English.
- Every task starts with a GitHub user story ("As a … I want that … so that …") with Given/When/Then acceptance criteria, linked to its epic on the board, sidebar fully filled. Each criterion has at least one automated test where a test is possible.
- Every merge to `main` is a tagged semantic version with a `CHANGELOG.md` entry and a README update where useful. Task 1 ends at 0.1.0; each later task bumps the minor version; Task 7 ends at 1.0.0.
- Single target device: `fenix7`. No other products in `manifest.xml`.
- Permissions: `SensorHistory` (plus `Complications` only if the SDK requires it for reading native complications). No `Communications`, no `Positioning`.
- Fully offline. No settings, no tap actions, no seconds, no store release in version 1.
- Redraw once per minute; nothing may throw on a null value: a missing value renders as `–`.
- Levels and colours (spec, confirmed 15 Dec 2026):
  - Body Battery: very low 0–25 red, low 26–50 orange, medium 51–75 green, high 76–100 green.
  - Stress: rest 0–25 blue, low 26–50 yellow, medium 51–75 orange, high 76–100 red.
  - Watch battery arc: 36 segments, lit = round(percent / 100 × 36); arc red at ≤ 10 %.
- Body Battery history: 30-minute buckets from local midnight, at most 48 points; no polygon above 60 points.
- Strings in German and English, English default. Clock follows the 12/24 h device setting, always two hour digits, no AM/PM marker.

## Review Focus

1. **Minutes around midnight** — at 00:00–00:29 the mountain must be empty, not show yesterday's curve; at 23:59 the now marker sits at the right edge. Test in Task 3.
2. **Values outside 0–100** — Body Battery below 5 counts as very low; a negative or >100 stress or Body Battery sample (possible device codes, unverified) is treated as null, not drawn or coloured. Tests in Tasks 2 and 3.
3. **History that ends before now** — if the newest sample is an hour old, the ridge stops at the newest sample and the now marker shows that value, without a line to "now". Test in Task 3.
4. **No sun event today** — sunrise or sunset null (no weather sync yet): the sun element shows `–`, the daylight bar is left out, nothing throws. Test in Task 2.
5. **12-hour setting** — 19:02 becomes `07:02`, 00:30 becomes `12:30`, and the sun time follows the same rule. Test in Task 2.

---

## File Structure

```
manifest.xml                 # watchface, fenix7, permissions, languages deu/eng
monkey.jungle
source/
  SelftopoApp.mc             # AppBase, returns FaceView
  FaceView.mc                # WatchFace: onUpdate → provider → renderer
  FaceData.mc                # value snapshot (all fields nullable)
  DataProvider.mc            # the only file touching Toybox sensors
  Rules.mc                   # module Rules: levels, battery, sun, formatting
  History.mc                 # module History: midnight cut, bucketing, null filter
  Layout.mc                  # module Layout: positions and pixel mapping
  Palette.mc                 # module Palette: colour constants per level
  Renderer.mc                # class Renderer: one draw method per group
test/
  RulesTest.mc
  HistoryTest.mc
  LayoutTest.mc
resources/
  strings/strings.xml        # eng
  resources-deu/strings/strings.xml
  fonts/                     # BMFont .fnt + .png: digits44, digits15, digits11, icons14
  drawables/launcher_icon.png
docs/superpowers/specs/2026-12-15-hoehenprofil-watch-face-design.md
docs/superpowers/plans/2026-12-15-hoehenprofil-watch-face.md
docs/mockup/selftopo-watchface-mock.png
.github/workflows/ci.yml
CHANGELOG.md
README.md
```

---

### Task 1: Project setup, build and test pipeline

**Epic:** 1 — Project setup. **Version:** 0.1.0.

**Files:**
- Create: `manifest.xml`, `monkey.jungle`, `source/SelftopoApp.mc`, `source/FaceView.mc`, `test/SmokeTest.mc`, `.github/workflows/ci.yml`, `resources/strings/strings.xml`, `resources-deu/strings/strings.xml`, `resources/drawables/launcher_icon.png`
- Copy in: spec, this plan, mock-up PNG (paths above)
- Modify: `README.md`, `CHANGELOG.md` (from template)

**Interfaces:**
- Produces: `class SelftopoApp extends Application.AppBase`, `class FaceView extends WatchUi.WatchFace` with `onUpdate(dc as Graphics.Dc) as Void` (draws a black screen and the time in a system font for now); app name string `AppName` = "Selftopo Höhenprofil".

- [ ] **Step 1: Repository exists.** `sh4rkfx/selftopo-watchface` was created from the template on 15 Dec 2026; spec, plan and mock-up are on branch `design-docs`. Merge that branch first, then create epics 1–6 and this task's story on the board.
- [ ] **Step 2: Build environment (decided 15 Dec 2026).** Builds, tests and the simulator run on Johannes's Mac with Claude Code: Connect IQ SDK 9.3.1 (latest on 15 Dec 2026) via the SDK Manager, device "fēnix 7 / quatix 7" downloaded there, VS Code Monkey C extension. Generate a developer key outside the repo (e.g. `~/.ciq/developer_key.der`) and add `*.der` to `.gitignore`. CI: try `matco/action-connectiq-tester` for unit tests; if its image lacks `fenix7` or a recent SDK, CI runs only the template's non-Monkey-C checks and the README states that unit tests run locally.
- [ ] **Step 2b: Adapt the template.** The template is built for TypeScript (`npm run check`, `acTest`, coverage baseline). Keep its GitHub conventions; replace the TypeScript checks with Monkey C build + Run No Evil; map each acceptance criterion ID to a test function name (e.g. `ac_12_AC3_bodyBatteryLevelBoundaries`) so the test dashboard can link them. Record this as a convention change in CLAUDE.md and the README.
- [ ] **Step 3: Write the smoke test**

```monkeyc
(:test)
function smokeTestRuns(logger as Test.Logger) as Boolean {
    Test.assertEqual(1 + 1, 2);
    return true;
}
```

- [ ] **Step 4: Run it**

Run: `monkeyc -f monkey.jungle -d fenix7 -y $KEY --unit-test -o bin/test.prg && monkeydo bin/test.prg fenix7 -t`
Expected: one test, PASS. Note the exact SDK version in the README.

- [ ] **Step 5: Build the app and open it in the simulator**

Run: `monkeyc -f monkey.jungle -d fenix7 -y $KEY -o bin/selftopo.prg` then `monkeydo bin/selftopo.prg fenix7`
Expected: simulator shows the time on black. Record peak memory from the simulator and the watch-face memory limit for `fenix7` in the README.

- [ ] **Step 6: CI** — `ci.yml` builds and runs the unit tests on every pull request; adapt the template's test dashboard step to parse `monkeydo -t` output (name, status, duration per test; totals). PR must be green.
- [ ] **Step 7: Commit, merge, tag `v0.1.0`**, changelog entry "Project setup".

---

### Task 2: Rules and palette

**Epic:** 3 — Rules and layout. **Version:** 0.2.0.

**Files:**
- Create: `source/Rules.mc`, `source/Palette.mc`, `test/RulesTest.mc`

**Interfaces:**
- Produces (module `Rules`):
  - `enum Level { LEVEL_1, LEVEL_2, LEVEL_3, LEVEL_4 }` — 1 = worst for Body Battery, 1 = rest for stress.
  - `function sanitize(v as Number?) as Number?` → null if v is null, < 0 or > 100.
  - `function bodyBatteryLevel(v as Number?) as Level?` → 0–25 L1, 26–50 L2, 51–75 L3, 76–100 L4.
  - `function stressLevel(v as Number?) as Level?` → same ranges, L1 = rest.
  - `function litSegments(percent as Number?) as Number` → round(percent / 100 × 36), clamped 0–36, null → 0.
  - `function batteryCritical(percent as Number?) as Boolean` → percent ≤ 10.
  - `function nextSunEvent(now as Number, sunriseToday as Number?, sunsetToday as Number?, sunriseTomorrow as Number?) as Array?` → `[epochSeconds, isSunrise]` or null; all times in epoch seconds.
  - `function formatClock(hour as Number, minute as Number, is24h as Boolean) as String` → always two hour digits.
  - `function formatThousands(v as Number?, separator as String) as String` → `"8.412"` with `"."`; null → `"–"`.
  - `function dash(v as Number?) as String` → value or `"–"`.
- Produces (module `Palette`): `bodyBatteryBands(level as Level) as Array<Number>` (4 band colours, top first), `bodyBatteryAccent(level as Level) as Number`, `stressColor(level as Level) as Number`, plus named constants for the mock-up greys, minute shades, terracotta and heart red. Values: hex from the spec's colour table; amber/red band sets chosen by the builder in the same light-to-dark pattern (final mapping to device colours happens in Task 6).

- [ ] **Step 1: Write failing tests** in `test/RulesTest.mc`, one `(:test)` function per group:

```monkeyc
// bodyBatteryLevelBoundaries
Test.assertEqual(Rules.bodyBatteryLevel(0),   Rules.LEVEL_1);
Test.assertEqual(Rules.bodyBatteryLevel(4),   Rules.LEVEL_1); // below 5 counts as very low
Test.assertEqual(Rules.bodyBatteryLevel(25),  Rules.LEVEL_1);
Test.assertEqual(Rules.bodyBatteryLevel(26),  Rules.LEVEL_2);
Test.assertEqual(Rules.bodyBatteryLevel(50),  Rules.LEVEL_2);
Test.assertEqual(Rules.bodyBatteryLevel(51),  Rules.LEVEL_3);
Test.assertEqual(Rules.bodyBatteryLevel(75),  Rules.LEVEL_3);
Test.assertEqual(Rules.bodyBatteryLevel(76),  Rules.LEVEL_4);
Test.assertEqual(Rules.bodyBatteryLevel(100), Rules.LEVEL_4);
Test.assertEqual(Rules.bodyBatteryLevel(null), null);
Test.assertEqual(Rules.bodyBatteryLevel(101), null);   // Review Focus 2
// stressLevelBoundaries: 0,25 → L1; 26,50 → L2; 51,75 → L3; 76,100 → L4; -1 → null; null → null
// litSegments: 0→0, 1→0, 50→18, 89→32, 100→36, null→0
// batteryCritical: 10→true, 11→false, null→false
// nextSunEvent (now 06:00, rise 07:41, set 16:18) → [rise, true]
// nextSunEvent (now 12:00) → [set, false]
// nextSunEvent (now 17:00, tomorrow's rise 07:42) → [tomorrowRise, true]
// nextSunEvent (all null) → null                         // Review Focus 4
// formatClock(19, 2, true) → "19:02"; (19, 2, false) → "07:02"; (0, 30, false) → "12:30"; (0, 30, true) → "00:30"   // Review Focus 5
// formatThousands(8412, ".") → "8.412"; (2130, ".") → "2.130"; (999, ".") → "999"; (null, ".") → "–"
```

- [ ] **Step 2: Run tests** — Run: the Task 1 test command. Expected: FAIL, symbols not found.
- [ ] **Step 3: Implement `Rules.mc` and `Palette.mc`** with the signatures above.
- [ ] **Step 4: Run tests** — Expected: all PASS.
- [ ] **Step 5: Commit, merge, tag `v0.2.0`.**

---

### Task 3: History and layout

**Epic:** 3 — Rules and layout. **Version:** 0.3.0.

**Files:**
- Create: `source/History.mc`, `source/Layout.mc`, `test/HistoryTest.mc`, `test/LayoutTest.mc`

**Interfaces:**
- Consumes: `Rules.sanitize`.
- Produces (module `History`):
  - `function bucket(samples as Array<Array>, midnight as Number, now as Number) as Array<Array>` — input `[[epochSeconds, value?], …]` in any order; output `[[bucketIndex 0–47, average], …]` ascending, only buckets with ≥ 1 valid sample, nothing before `midnight` or after `now`. Averages are rounded to whole numbers.
- Produces (module `Layout`, all values in device pixels for 260 × 260):
  - `const CHART_X0 = 27, CHART_X1 = 234, CHART_Y_TOP = 127, CHART_Y_BASE = 199`
  - `function timeToX(secondsSinceMidnight as Number) as Number` → 0 → 27, 86400 → 234.
  - `function bbToY(value as Number) as Number` → 0 → 199, 100 → 127.
  - `function mountainOutline(buckets as Array<Array>) as Array<Array>` → polygon points: ridge points at bucket centres, then base corners; ≤ 50 points.
  - `function nowMarker(buckets as Array<Array>) as Array?` → `[x, y]` of the newest bucket or null.
  - Position constants for every element in the spec's layout table (`BATTERY_ARC_*`, `DATE_*`, `CLOCK_*`, `SUN_*`, `WEATHER_*`, `ALTITUDE_*`, `VITALS_*`, `ACTIVITY_*`, `CUT_LINES = [57, 68, 79]`).

- [ ] **Step 1: Write failing tests**

```monkeyc
// History: bucketFullDay — 288 samples every 5 min, value 60 → 48 buckets, all 60
// History: bucketDropsNulls — [[t, null], [t+60, 40]] → one bucket, value 40
// History: bucketDropsOutOfRange — [[t, -1], [t+60, 120]] → []             // Review Focus 2
// History: bucketEmpty — [] → []
// History: bucketJustAfterMidnight — now = midnight + 600, samples from yesterday 23:00–23:59 → []   // Review Focus 1
// History: bucketStartsLate — first sample at 06:00 → first bucket index 12
// History: bucketEndsEarly — now 18:00, last sample 16:50 → last bucket index 33  // Review Focus 3
// Layout: timeToX(0) == 27; timeToX(86400) == 234; timeToX(43200) == 130 (±1)
// Layout: bbToY(0) == 199; bbToY(100) == 127
// Layout: outlineMaxPoints — 48 buckets → mountainOutline size ≤ 50
// Layout: nowMarkerUsesNewestBucket — buckets ending at index 33 → x == timeToX(33*1800+900)
// Layout: nowMarkerEmpty — [] → null
```

- [ ] **Step 2: Run tests** — Expected: FAIL.
- [ ] **Step 3: Implement `History.mc` and `Layout.mc`.** Bucket index = floor((t − midnight) / 1800). Position constants are the spec's mock-up values scaled by 0.65 (400 → 260); the builder may shift elements by a few pixels later.
- [ ] **Step 4: Run tests** — Expected: all PASS.
- [ ] **Step 5: Commit, merge, tag `v0.3.0`.**

---

### Task 4: Data snapshot and provider

**Epic:** 2 — Data. **Version:** 0.4.0.

**Files:**
- Create: `source/FaceData.mc`, `source/DataProvider.mc`
- Modify: `source/FaceView.mc` (call the provider, print values as text for checking)

**Interfaces:**
- Produces `class FaceData` with public nullable members:
  `hour, minute, weekday (String), day, month (String), is24h (Boolean), batteryPercent, conditionCode, temperature, temperatureLow, sunriseToday, sunsetToday, sunriseTomorrow, altitude, bodyBattery, bodyBatteryHistory (Array<Array>), heartRate, stress, steps, calories, midnight, now` (times as epoch seconds; temperature and altitude already converted to the device units).
- Produces `class DataProvider` with `function read() as FaceData`.
- Consumes: `Rules.sanitize`, `History.bucket` (provider stores bucketed history in `bodyBatteryHistory`).

Sources per field are exactly the spec's "Data sources" table. Rules for the provider:
- Every Toybox access is guarded with `has` checks and wrapped so one failing source leaves only its own fields null.
- `getBodyBatteryHistory` is called with `{ :order => SensorHistory.ORDER_NEWEST_FIRST }` and no `:period` (duration periods crash on some devices); iterate until a sample is older than midnight.
- Current Body Battery and stress = newest non-null sample after `sanitize`.
- Battery: complication `COMPLICATION_TYPE_BATTERY` first, `System.getSystemStats().battery` as fallback.
- Sun: location from the current weather observation; if null, the `SUNRISE`/`SUNSET` complications.
- Cache the bucketed history and refresh it at most once per redraw minute.

- [ ] **Step 1: Verify the API names marked "verify" in the spec** against the SDK docs of the version fixed in Task 1; record any correction in the spec copy and the changelog.
- [ ] **Step 2: Implement `FaceData` and `DataProvider`.**
- [ ] **Step 3: Simulator check, all present** — set data in the simulator (battery, weather, activity monitor, sensor history) and confirm each printed value. Expected: all fields filled.
- [ ] **Step 4: Simulator check, all missing** — clear weather and history. Expected: no crash, fields null.
- [ ] **Step 5: Watch check** — sideload (`GARMIN/APPS`) and compare each value with the watch's own widgets; note how far back Body Battery history reaches (spec risk 1).
- [ ] **Step 6: Commit, merge, tag `v0.4.0`.**

---

### Task 5: Renderer

**Epic:** 4 — Rendering. **Version:** 0.5.0.

**Files:**
- Create: `source/Renderer.mc`
- Modify: `source/FaceView.mc`

**Interfaces:**
- Consumes: `FaceData`, `Layout`, `Rules`, `Palette`.
- Produces `class Renderer` with `function draw(dc as Graphics.Dc, data as FaceData) as Void`, calling in order `drawWatch`, `drawTime`, `drawOutside`, `drawBody`, `drawActivity` (each `(dc, data) as Void`).

Drawing rules (from the spec; positions from `Layout`):
- Watch: 36 arc segments from 318° over the top to 42°, lit count `Rules.litSegments`, lit colour red when `Rules.batteryCritical`, else light grey.
- Time: hours white, minutes in four shades; three 2 px black lines at `CUT_LINES` across the clock width. Weekday pill, day, month. Sun icon (rise/set variant), time, label "Aufgang/Sunrise" or "Untergang/Sunset" from `Rules.nextSunEvent`.
- Outside: weather icon (7 conditions), temperature, low; mountain icon, altitude, unit.
- Body: four bands of 25 points each clipped by `Layout.mountainOutline` (clip method is the builder's choice: `setClip` per band or one polygon per band), colours from `Palette.bodyBatteryBands(level)`; ridge line; now marker with dashed line; daylight bar only when both sun times exist; hour labels 6, 12, 18; vitals column: bolt + Body Battery in accent colour, red heart + pulse, stress icon in `Palette.stressColor`.
- Activity: steps and calories with icons, `Rules.formatThousands` (separator "." for German, "," for English).
- Any null value → `Rules.dash`.

Until Task 6, use system fonts and simple shapes for icons.

- [ ] **Step 1: Implement the renderer**, one group per commit.
- [ ] **Step 2: Simulator screenshots** in six states: all values present, no weather, no Body Battery history, battery 9 %, Body Battery 40 (orange), Body Battery 20 (red). Save them under `docs/screenshots/` and compare side by side with the mock-up. Expected: same five groups in the same places; no overlapping text.
- [ ] **Step 3: Run the unit tests** — Expected: all PASS (renderer must not break them).
- [ ] **Step 4: Commit, merge, tag `v0.5.0`.**

---

### Task 6: Fonts, icons and device colours

**Epic:** 5 — Fonts, icons and colours. **Version:** 0.6.0.

**Files:**
- Create: `resources/fonts/digits44.*`, `digits15.*`, `digits11.*`, `icons14.*`, `resources/fonts/fonts.xml`, `LICENSES.md`
- Modify: `source/Renderer.mc`, `source/Palette.mc`

- [ ] **Step 1: Check licences** of Bebas Neue and Tabler Icons; record them in `LICENSES.md`. If either does not allow redistribution, pick a replacement and note it in the changelog.
- [ ] **Step 2: Build bitmap fonts** with BMFont: digits fonts filtered to `0123456789:.°%–` (plus `m` for the altitude unit in the small font); one icon font with the 14 glyphs (battery, sunrise, sunset, 7 weather, mountain, bolt, brain, walk, flame; heart may stay a polygon).
- [ ] **Step 3: Map colours to the 64-colour palette.** Render a test strip of all palette candidates in the simulator and on the watch; pick values where the four mountain bands and the four minute shades stay distinguishable; if not possible, reduce to the most distinct three and note it.
- [ ] **Step 4: Memory check** — Expected: peak memory below the limit recorded in Task 1 with ≥ 10 % headroom.
- [ ] **Step 5: Readability check on the watch** — labels at about 9 px (weekday, month, sun label, hour labels): if not readable at arm's length, enlarge them and shift the layout constants.
- [ ] **Step 6: Re-run unit tests and the six simulator screenshots** — Expected: tests PASS; screenshots match the mock-up.
- [ ] **Step 7: Commit, merge, tag `v0.6.0`.**

---

### Task 7: Acceptance and release 1.0.0

**Epic:** 6 — Acceptance. **Version:** 1.0.0.

- [ ] **Step 1: Install on the watch** — copy `bin/selftopo.prg` to `GARMIN/APPS` (fēnix 7 is an MTP device); select "Selftopo Höhenprofil".
- [ ] **Step 2: Johannes wears it for 24 hours** and checks, recording results in the story:
  - each value matches the watch's own widget within one minute;
  - all text readable indoors and in daylight;
  - no crash after 24 hours (check `GARMIN/APPS/LOGS` for a CIQ log);
  - battery drain not noticeably higher than with his previous face.
- [ ] **Step 3: Fix findings** as separate stories (patch versions 0.6.x).
- [ ] **Step 4: Final README** — what the face shows, levels and colours, build and install steps, known limits (no Readiness/HRV, history depth).
- [ ] **Step 5: Tag `v1.0.0`** after Johannes's acceptance; closing report with evidence per Definition of Done point.
