import { copyFileSync, mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import { expect } from "vitest";
import { acTest } from "../testing/ac-test";
import { readAllRecords } from "./read-all";

const fixture = (name: string): string =>
  fileURLToPath(new URL(`./__fixtures__/${name}`, import.meta.url));

/** A repository folder with a Vitest report and, optionally, a Run No Evil output. */
function repo(withCiq: boolean): string {
  const root = mkdtempSync(join(tmpdir(), "read-all-"));
  mkdirSync(join(root, "test-results"));
  copyFileSync(fixture("vitest-report.json"), join(root, "test-results/vitest.json"));
  if (withCiq) {
    copyFileSync(fixture("ciq-output.txt"), join(root, "test-results/ciq.txt"));
    mkdirSync(join(root, "test"));
    const names = [
      "timeTextPadsHourAndMinute",
      "smokeTestRuns",
      "fixtureFails",
      "fixtureReturnsFalse",
      "fixtureThrows",
    ];
    writeFileSync(
      join(root, "test/Sample.mc"),
      names
        .map((n, i) => `// #5-AC${i + 1} | Given g | When w | Then t\n(:test)\nfunction ${n}(l) {}`)
        .join("\n\n"),
    );
  }
  return root;
}

acTest(
  "#9-AC3",
  {
    given: "a Vitest report and a saved Run No Evil output",
    when: "all test records are read",
    then: "the records of both runs are returned, Vitest first",
  },
  () => {
    const records = readAllRecords(repo(true));
    expect(records).toHaveLength(8);
    expect(records[0]?.id).toBe("#39-AC1");
    expect(records.slice(3).map((r) => r.file)).toEqual(Array(5).fill("test/Sample.mc"));
  },
);

acTest(
  "#9-AC3",
  {
    given: "a Vitest report and no Run No Evil output",
    when: "all test records are read",
    then: "only the Vitest records are returned",
  },
  () => {
    expect(readAllRecords(repo(false))).toHaveLength(3);
  },
);
