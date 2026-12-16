import { existsSync } from "node:fs";
import { join } from "node:path";
import { readCiqReport } from "./read-ciq-report";
import type { TestRecord } from "./types";
import { readVitestReport } from "./read-vitest-report";

/**
 * Records of every test run in the repository: the Vitest report, then the
 * saved Run No Evil output of the Monkey C tests when it exists.
 */
export function readAllRecords(
  repoRoot: string,
  vitestPath = join(repoRoot, "test-results/vitest.json"),
  ciqPath = join(repoRoot, "test-results/ciq.txt"),
): TestRecord[] {
  const records = readVitestReport(vitestPath, repoRoot);
  if (existsSync(ciqPath)) {
    records.push(...readCiqReport(ciqPath, repoRoot));
  }
  return records;
}
