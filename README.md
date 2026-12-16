# selftopo-watchface

**Selftopo Höhenprofil** is a Connect IQ watch face for the Garmin fēnix 7. It draws the day's Body Battery as a mountain profile, with time, date, sun, weather, altitude, vitals, steps and calories around it. Everything is read on the watch; the face works offline.

Status: version 0.6.0 draws the face from the watch's values with the mock-up's digits (Bebas Neue), outline icons (Tabler Icons) and colours mapped to the display's 64 colours. Third-party licences are in [LICENSES.md](LICENSES.md). The face asks for the permissions `SensorHistory` (Body Battery, stress and pulse history) and `ComplicationSubscriber` (battery, sunrise, sunset, altitude); it uses no position permission. The design is in [the spec](docs/superpowers/specs/2026-12-15-hoehenprofil-watch-face-design.md), the steps in [the plan](docs/superpowers/plans/2026-12-15-hoehenprofil-watch-face.md), and the target look in [the mock-up](docs/mockup/selftopo-watchface-mock.png).

The repository was created from [sh4rkfx/project-template](https://github.com/sh4rkfx/project-template). Its rules apply here: see the sections from "What the template enforces" on.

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
