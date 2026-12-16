import { readFileSync } from "node:fs";
import { expect } from "vitest";
import { acTest } from "../testing/ac-test";
import { parseCiqOutput, type CiqSource } from "./read-ciq-report";
import { MissingMetadataError } from "./types";

const output = readFileSync(new URL("./__fixtures__/ciq-output.txt", import.meta.url), "utf8");

/** Monkey C source with one criterion comment above each test function. */
const annotated = (names: string[], skip: string[] = []): CiqSource => ({
  file: "test/Sample.mc",
  text: names
    .map((name, index) =>
      [
        skip.includes(name)
          ? ""
          : `// #4-AC${index + 1} | Given case ${index + 1} | When ${name} runs | Then it reports`,
        "(:test)",
        `function ${name}(logger as Test.Logger) as Boolean {`,
        "    return true;",
        "}",
      ].join("\n"),
    )
    .join("\n\n"),
});

const ALL = [
  "timeTextPadsHourAndMinute",
  "smokeTestRuns",
  "fixtureFails",
  "fixtureReturnsFalse",
  "fixtureThrows",
];

acTest(
  "#9-AC3",
  {
    given: "a Run No Evil output with a passed and a failed test",
    when: "the output is parsed",
    then: "each test becomes a test record with its criterion ID, Given/When/Then text and status",
  },
  () => {
    const records = parseCiqOutput(output, [annotated(ALL)]);
    expect(records.map((r) => [r.id, r.status])).toEqual([
      ["#4-AC1", "passed"],
      ["#4-AC2", "passed"],
      ["#4-AC3", "failed"],
      ["#4-AC4", "failed"],
      ["#4-AC5", "failed"],
    ]);
    expect(records[2]).toMatchObject({
      issue: 4,
      title: "#4-AC3 | Given case 3 | When fixtureFails runs | Then it reports",
      given: "case 3",
      when: "fixtureFails runs",
      then: "it reports",
      actual: "ASSERTION FAILED: two is not three",
      file: "test/Sample.mc",
    });
    expect(records[0]?.actual).toBe("as expected");
    expect(records[3]?.actual).toBe("the test returned false");
    expect(records[4]?.actual).toBe("boom");
  },
);

acTest(
  "#9-AC4",
  {
    given: "a Monkey C test function without a criterion comment",
    when: "the output is parsed",
    then: "the parser reports the test as missing metadata",
  },
  () => {
    const parse = () => parseCiqOutput(output, [annotated(ALL, ["smokeTestRuns"])]);
    expect(parse).toThrow(MissingMetadataError);
    expect(parse).toThrow(/smokeTestRuns/);
  },
);
