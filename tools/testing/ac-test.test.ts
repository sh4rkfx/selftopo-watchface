import { expect, test } from "vitest";
import { formatAcTitle } from "./ac-test";

test("#10-AC56 | Given an ID and a Given/When/Then spec | When the test title is formatted | Then it follows the title grammar", () => {
  expect(formatAcTitle("#39-AC2", { given: "a", when: "b", then: "c" })).toBe(
    "#39-AC2 | Given a | When b | Then c",
  );
});

test("#10-AC57 | Given an ID without issue number | When the test title is formatted | Then formatting throws and names the expected format", () => {
  expect(() => formatAcTitle("AC2", { given: "a", when: "b", then: "c" })).toThrow(
    /#<issue>-AC<number>/,
  );
});

test("#10-AC58 | Given a spec part containing the separator | When the test title is formatted | Then formatting throws and names the separator", () => {
  expect(() => formatAcTitle("#39-AC2", { given: "a | x", when: "b", then: "c" })).toThrow(
    /separator/,
  );
});
