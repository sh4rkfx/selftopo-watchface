import { readFileSync } from "node:fs";
import { expect } from "vitest";
import { acTest } from "../tools/testing/ac-test";

acTest(
  "#28-AC6",
  {
    given: "LICENSES.md",
    when: "it is read",
    then: "it names Bebas Neue under SIL OFL 1.1 and Tabler Icons under MIT, each with version and SHA-256 of the source file",
  },
  () => {
    const text = readFileSync(new URL("../LICENSES.md", import.meta.url), "utf8");
    const section = (name: string): string =>
      text.split(/^## /m).find((part) => part.startsWith(name)) ?? "";
    const bebas = section("Bebas Neue");
    const tabler = section("Tabler Icons");
    expect(bebas).toMatch(/SIL Open Font License 1\.1/);
    expect(tabler).toMatch(/MIT License/);
    for (const part of [bebas, tabler]) {
      expect(part).toMatch(/Version: \S+/);
      expect(part).toMatch(/SHA-256: [0-9a-f]{64}/);
    }
  },
);
