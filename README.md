# selftopo-watchface

**Selftopo Höhenprofil** is a Connect IQ watch face for the Garmin fēnix 7. It draws the day's Body Battery as a mountain profile, with time, date, sun, weather, altitude, vitals, steps and calories around it. Everything is read on the watch; the face works offline.

Status: version 1.0.0, accepted on the wearer's fēnix 7. Third-party licences are in [LICENSES.md](LICENSES.md). The design is in [the spec](docs/superpowers/specs/2026-12-15-hoehenprofil-watch-face-design.md), the steps in [the plan](docs/superpowers/plans/2026-12-15-hoehenprofil-watch-face.md), and the target look in [the mock-up](docs/mockup/selftopo-watchface-mock.png).

The repository was created from [sh4rkfx/project-template](https://github.com/sh4rkfx/project-template). Its rules apply here: see the sections from "What the template enforces" on.

## What the face shows

![The face with the mock-up's example values in the simulator](docs/screenshots/0.6.0-demo-all.jpg)

From top to bottom:

| Group    | Shows                                                                                                                                                                          |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Watch    | Battery as one smooth arc, filled by the percent, and as a battery icon with the percent                                                                                       |
| Time     | Weekday, day and month; hours and minutes; the next sunrise or sunset with its time                                                                                            |
| Outside  | Weather icon, temperature and today's low; altitude                                                                                                                            |
| Body     | Today's Body Battery since midnight as a mountain in half-hour steps, a marker on the newest value, the daylight span on the time axis; current Body Battery, pulse and stress |
| Activity | Steps and calories today                                                                                                                                                       |

A value that the watch cannot provide shows as a dash; the rest of the face still draws. The clock follows the watch's 12/24-hour setting without AM/PM, temperature and altitude follow its units, and weekday, month and sun label follow its language (German or English, English otherwise).

## Levels and colours

| Value        | Level    | Range     | Colour |
| ------------ | -------- | --------- | ------ |
| Body Battery | High     | 76 to 100 | Green  |
| Body Battery | Medium   | 51 to 75  | Green  |
| Body Battery | Low      | 26 to 50  | Orange |
| Body Battery | Very low | 0 to 25   | Red    |
| Stress       | Rest     | 0 to 25   | Blue   |
| Stress       | Low      | 26 to 50  | Yellow |
| Stress       | Medium   | 51 to 75  | Orange |
| Stress       | High     | 76 to 100 | Red    |

The Body Battery level colours the whole mountain, its ridge, the bolt and the number; the stress level colours the stress icon. The battery arc turns red at 10 percent or less. The display has 64 colours; `Palette.device` maps the mock-up's colours to them.

## Install on the watch

1. Build the release version: `scripts/ciq.sh release` writes `bin/selftopo-release.prg`.
2. Connect the fēnix 7 by USB. It is an MTP device: on a Mac use an MTP app such as [OpenMTP](https://openmtp.ganeshrvel.com/); the Finder does not show it.
3. Copy `bin/selftopo-release.prg` into `GARMIN/Apps` on the watch.
4. Unplug the watch, hold Menu, choose Watch Face and select "Selftopo Höhenprofil". Allow the sensor history and complication access when the watch asks.

The demo app from `scripts/ciq.sh demo` is called "Selftopo Demo"; remove it under Watch Face on the watch when you no longer need it.

## Known limits

- Only the fēnix 7 (API 5.2, 260 × 260 pixels) is supported.
- No Training Readiness, HRV or sleep data: Connect IQ gives a watch face no access to them.
- The mountain shows today only, from local midnight; it is empty right after midnight and starts later when the watch's history does not reach back to midnight.
- Sunrise and sunset come from the watch's complications, because the face asks for no position permission; tomorrow's sunrise is today's plus 24 hours and can be off by a minute or two.
- Pulse, stress and the history are read at most once a minute.
- No settings, no tap actions, no seconds, no night variants of the weather icons.
- Indoors with the backlight on, the reflective display makes every colour look bluish; the colours are chosen for daylight, where the display shows them as intended.
- The simulator's Body Battery history runs into the future, so the mountain in the simulator shows a single step; use the demo states to see the drawing.

## Build and test the watch face

Builds, unit tests and the simulator run locally with **Connect IQ SDK 9.3.1** and the device "fēnix 7 / quatix 7" (`fenix7`, API level 5.2, 260 × 260 px), both installed with the Connect IQ SDK Manager. The SDK Manager needs a Garmin developer account.

1. Install the SDK Manager from [developer.garmin.com](https://developer.garmin.com/connect-iq/sdk/), download SDK 9.3.1 with "Use this SDK", and download the device `fēnix 7 / quatix 7`.
2. Create a developer key outside the repository. Never commit it; `.gitignore` ignores `*.der` and `*.pem`.

   ```sh
   mkdir -p ~/.ciq && chmod 700 ~/.ciq
   openssl genrsa -out ~/.ciq/developer_key.pem 4096
   openssl pkcs8 -topk8 -inform PEM -outform DER -in ~/.ciq/developer_key.pem -out ~/.ciq/developer_key.der -nocrypt
   ```

3. Use the scripts. `CIQ_SDK` and `CIQ_KEY` override the SDK folder and the key. Both build and tests compile with strict type checking (`-l 3`), as CI does.

| Command                       | What it does                                                                                                                                        |
| ----------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------- |
| `npm run build:ciq`           | Builds `bin/selftopo.prg` for `fenix7`                                                                                                              |
| `npm run test:ciq`            | Runs the Monkey C unit tests in the simulator, output in `test-results/ciq.txt`                                                                     |
| `scripts/ciq.sh run`          | Builds the face and opens it in the simulator                                                                                                       |
| `scripts/ciq.sh demo <state>` | Opens the app "Selftopo Demo" with a fixed demo state: `all`, `noweather`, `nohistory`, `battery9`, `bb40` or `bb20`, or the colour strip `palette` |
| `npm run check`               | Lint, format check, type check, Monkey C tests, Vitest tests with coverage                                                                          |

CI runs the Monkey C tests in the Docker image `ghcr.io/matco/connectiq-tester`, pinned by digest. That image ships Connect IQ SDK 9.3.0 with the `fenix7` device files and builds with a throwaway key; local builds stay on 9.3.1.

**Memory.** A watch face on the fēnix 7 may use 131,072 bytes (128 KiB, from the device's `compiler.json`); the simulator shows 123.8 kB available to the app. Version 0.1.0 measured 5.3 kB in use and a peak of 7.5 kB in the simulator's memory view.

**Fonts.** The bitmap fonts in `resources/fonts/` come from two TTFs that are not in the repository. Download them as `LICENSES.md` says, check their SHA-256, and regenerate with:

```bash
swift tools/fonts/make-fonts.swift BebasNeue-Regular.ttf tabler-icons.ttf resources/fonts
```

## Monkey C tests

Monkey C tests are `(:test)` functions under `test/`. A function name cannot carry the title grammar, so the criterion ID and the Given/When/Then text go in a comment directly above the annotation:

```monkeyc
// #9-AC2 | Given the hour 7 and the minute 5 | When the face formats the time | Then the text is 07:05
(:test)
function timeTextPadsHourAndMinute(logger as Test.Logger) as Boolean {
    Test.assertEqual(FaceView.timeText(7, 5), "07:05");
    return true;
}
```

`tools/results/read-ciq-report.ts` reads the Run No Evil output together with these comments. The checks and the test dashboard list Monkey C tests next to the Vitest tests. A test without the comment fails the dashboard build, like a Vitest test outside the title grammar. Run No Evil reports no durations, so Monkey C tests show 0 ms.

## What the template enforces

The full rules are in [Definition of Ready](docs/definition-of-ready.md), [Definition of Done](docs/definition-of-done.md) and [GitHub conventions](docs/github-conventions.md). `CLAUDE.md` holds the short form for coding agents.

| Rule                                                             | Enforced by                                  |
| ---------------------------------------------------------------- | -------------------------------------------- |
| Lint, formatting and type check pass                             | CI job `quality`                             |
| All tests pass and none is skipped                               | CI job `tests`                               |
| Coverage is not below `coverage-baseline.json`                   | CI job `tests`                               |
| Every acceptance criterion of the linked story has a test        | CI job `tests`, on pull requests             |
| The version is raised and the changelog refers to an issue       | CI job `pr-rules`                            |
| The pull request has assignee, label, milestone and linked story | CI job `pr-rules`                            |
| The pull request is on a project board                           | CI job `pr-rules`, needs a secret, see below |
| The branch name starts with the story number                     | CI job `pr-rules`                            |
| Dependencies, secrets and code are scanned                       | CI job `security`                            |
| Monkey C unit tests pass on `fenix7`                             | CI job `tests`                               |
| Every merge is a tagged version with a GitHub release            | Workflow `Release`                           |
| The dashboard shows the tests of the latest version              | Workflow `Release`                           |

Rules that need judgment are not enforced by CI: the story sentence, the quality of the criteria, the OWASP review and the final report. They are part of the issue forms and the pull request template.

## Create a project from the template

1. On GitHub, choose "Use this template" and create the new repository.
2. Clone it and run `npm ci`.
3. Run the setup script, see the next section.
4. Set `"name"` and `"version"` in `package.json`, and start `CHANGELOG.md` with your first version.
5. Delete `src/sample/` and `docs/superpowers/`, and write your first epic, feature and story with the issue forms.

The tools under `tools/` are written in TypeScript and tested with Vitest. A project in another language keeps them for the checks and adds its own test part that writes a report in the same format.

## Run the setup script

```sh
scripts/setup-repo.sh --repo <owner/name> --project-title "<board title>" --milestone "<first outcome>" --areas "<area,area>" --dry-run
```

`--dry-run` prints every command without running it. Without it, the script creates the labels, the milestone and the project board, a ruleset for the default branch, dependency alerts and GitHub Pages. It uses your GitHub CLI; the board needs the `project` scope (`gh auth refresh -s project`).

Two steps stay manual:

- Set the Status options of the board to `Backlog`, `Ready`, `In Progress`, `In Review`, `Done`, and set the filter of the board's "Auto-add to project" workflow to `is:issue,pr is:open`.
- To check the Projects field of pull requests, create a personal access token that can read projects and pass it as `PROJECT_READ_TOKEN` in the environment when running the script. Without the secret, CI prints a warning and skips that one field.

The script has been verified in dry-run only. Its commands for the ruleset, GitHub Pages and the board have not run against a real repository yet.

## Write a test with acTest

A test carries the ID of its acceptance criterion and its Given/When/Then text. Use the `acTest` helper:

```ts
import { expect } from "vitest";
import { acTest } from "../../tools/testing/ac-test";
import { toSlug } from "./slug";

acTest(
  "#13-AC1",
  {
    given: "the title Hero with greeting",
    when: "it is turned into a slug",
    then: "hero-with-greeting is returned",
  },
  () => {
    expect(toSlug("Hero with greeting")).toBe("hero-with-greeting");
  },
);
```

The ID is `#<issue>-AC<number>` and matches a checkbox in the story. A test whose title is outside this format fails the dashboard build, a skipped test fails CI, and a criterion without a test fails the pull request.

Run everything locally with `npm run check`. Raise the coverage baseline with `npx tsx tools/checks/cli.ts coverage --update`; it never goes down.

## The test dashboard

`npm test` followed by `npm run dashboard` writes `dashboard/index.html`: one row per test with what is checked, input, expected result, actual result, status and duration, plus totals, pass rate, coverage and total duration. Nobody edits it by hand.

- On every pull request, CI uploads it as the workflow artifact `test-dashboard`.
- On every merge to `main`, the release workflow publishes it on GitHub Pages.

The page is public. Keep secrets and real personal data out of test names and test data.

## Private repositories on GitHub Free

GitHub Free offers rulesets and GitHub Pages for public repositories only. In a private repository on GitHub Free:

- CI still runs and shows every violation, but nothing blocks the merge.
- The dashboard is available as the workflow artifact only; remove the `pages` job from `.github/workflows/release.yml`.
