import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { expect } from "vitest";
import { acTest } from "../testing/ac-test";

const root = fileURLToPath(new URL("../..", import.meta.url));

/** Tests the repository inherited from sh4rkfx/project-template, with their IDs there. */
const inherited = JSON.parse(
  readFileSync(new URL("./__fixtures__/template-tests.json", import.meta.url), "utf8"),
) as { file: string; id: string; given: string }[];

const TEST_PATTERN =
  /(?:acTest\(\s*"(#\d+-AC\d+)",\s*\{\s*given:\s*"((?:[^"\\]|\\.)*)")|(?:\btest\(\s*"(#\d+-AC\d+) \| Given (.*?) \| When)/g;

/** ID and Given text of every test declared in one file. */
function testsIn(file: string): { id: string; given: string }[] {
  const source = readFileSync(`${root}/${file}`, "utf8");
  return [...source.matchAll(TEST_PATTERN)].map((match) => ({
    id: (match[1] ?? match[3])!,
    given: (match[2] ?? match[4])!,
  }));
}

acTest(
  "#10-AC1",
  {
    given: "the Vitest tests inherited from the template",
    when: "their criterion IDs are listed",
    then: "every ID refers to issue #10",
  },
  () => {
    const files = [...new Set(inherited.map((test) => test.file))];
    for (const file of files) {
      const current = testsIn(file);
      const before = inherited.filter((test) => test.file === file);
      for (const old of before) {
        expect(current, `${file} still has ${old.id}`).not.toContainEqual({
          id: old.id,
          given: old.given,
        });
      }
      const ofThisStory = current.filter((test) => test.id.startsWith("#10-"));
      expect(ofThisStory.length, `${file}: tests with a #10 ID`).toBe(before.length);
    }
  },
);
