# Changelog

All notable changes to this project are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and the project uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
Version 1.0.0 is the first build accepted on the watch.
The project was created from [sh4rkfx/project-template](https://github.com/sh4rkfx/project-template) 1.0.0; its history is in that repository.

## [0.5.0] - 2026-12-16

### Added

- `Renderer` draws the five groups of the mock-up from one snapshot: battery arc and label; date, clock with layered minutes and cuts, next sun event; weather and altitude; the Body Battery mountain in four bands with ridge, now marker, daylight bar, hour labels and vitals; steps and calories (#25).
- Placeholder icons from simple shapes (`Icons`) until the icon font of epic #6 (#25).
- Rules for the seven weather icons, the sun label and the thousands separator per language; layout for battery segments, minute layers, band edges and the daylight bar; strings "Sunrise"/"Sunset" and "Aufgang"/"Untergang" (#25).
- Demo build: `scripts/ciq.sh demo <state>` shows one of six fixed states in the simulator; release builds contain no demo code (#25).

### Changed

- The face draws itself instead of printing the snapshot as text (#25).
- The sun group moved from x 215 to x 220 so the wider system-font digits clear the clock (#25).

## [0.4.0] - 2026-12-16

### Added

- `DataProvider` and `FaceData`: one snapshot per update with time, date, battery, weather, sun times, altitude, Body Battery and its half-hour history, pulse, stress, steps and calories; each source is guarded, a missing one only leaves its own field empty (#22).
- Rules for the newest valid sensor sample, temperature and altitude in the device's units, and sun times from the complications (#22).
- Permissions `SensorHistory` and `ComplicationSubscriber`; the face still needs no position permission (#22).

### Changed

- Until the renderer exists, the face prints the snapshot as text (#22).

## [0.3.0] - 2026-12-16

### Added

- `History.bucket`: Body Battery samples since local midnight averaged into 48 half-hour buckets; null, out-of-range, pre-midnight and future samples are dropped (#17).
- `Layout`: chart mapping (`timeToX`, `bbToY`), the mountain outline with at most 50 points, the now marker on the newest bucket, and the element positions from the spec's layout table (#17).

## [0.2.1] - 2026-12-16

### Fixed

- The CI step "Monkey C unit tests on fenix7" now fails when the Monkey C build or tests fail; before, `| tee` hid the exit code of the tester (#18).

## [0.2.0] - 2026-12-16

### Added

- `Rules` module: Body Battery and stress levels with Garmin's thresholds, values outside 0–100 ignored, lit watch battery segments (36) and the critical state at 10 % or less, the next sun event, clock in 12/24-hour format with two hour digits, thousands separator and the dash for missing values (#14).
- `Palette` module: mock-up colours, mountain bands and accent per Body Battery state (green, orange, red) and stress colours (#14).

### Changed

- `scripts/ciq.sh` compiles with strict type checking (`-l 3`), as the CI image does, so local runs catch the same type errors (#14).

## [0.1.1] - 2026-12-16

### Fixed

- The 57 tests inherited from the template carried issue IDs of the template repository, which collide with this repository's issues; they are renumbered to `#10-AC2` to `#10-AC58`, and a guard test keeps them there (#10).

## [0.1.0] - 2026-12-16

### Added

- Project setup: Connect IQ watch face project for the fēnix 7 (`manifest.xml`, `monkey.jungle`, `SelftopoApp`, `FaceView`) that shows the time on black, with English and German app names (#9).
- Monkey C unit tests with Run No Evil, run locally with `npm run test:ciq` and in CI in the `ghcr.io/matco/connectiq-tester` image (#9).
- Run No Evil output parser: Monkey C tests carry their criterion ID in a comment and appear in the checks and on the test dashboard next to the Vitest tests (#9).
- `scripts/ciq.sh` to build, test and run the face in the simulator (#9).

### Changed

- The version check treats a `main` that still holds the template's `package.json` as version 0.0.0, so the project's numbering starts at 0.1.0 (#9).
- `.gitignore` ignores `bin/` and key files (`*.der`, `*.pem`) (#9).

### Removed

- The template's sample code under `src/sample/` (#9).
