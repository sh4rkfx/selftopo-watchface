import { readdirSync, readFileSync } from "node:fs";
import { join, relative } from "node:path";
import { parseAcTitle } from "./parse-title";
import { MissingMetadataError, type TestRecord } from "./types";

/** One Monkey C source file that may contain `(:test)` functions. */
export interface CiqSource {
  /** Path relative to the repository root. */
  file: string;
  text: string;
}

/**
 * A criterion comment directly above a test function:
 * `// #9-AC1 | Given … | When … | Then …`, then `(:test)`, then `function <name>(`.
 */
const ANNOTATED_TEST =
  /^[ \t]*\/\/[ \t]*(#\d+-AC\d+ \| .+?)[ \t]*\r?\n[ \t]*\(:test\)[ \t]*\r?\n[ \t]*function[ \t]+(\w+)[ \t]*\(/gm;
const RESULT_ROW = /^(\w+)\s+(PASS|FAIL|ERROR)$/;

interface Metadata {
  title: string;
  file: string;
}

function metadataByName(sources: CiqSource[]): Map<string, Metadata> {
  const byName = new Map<string, Metadata>();
  for (const source of sources) {
    for (const match of source.text.matchAll(ANNOTATED_TEST)) {
      byName.set(match[2]!, { title: match[1]!, file: source.file });
    }
  }
  return byName;
}

/** The `Exception:` line of one test's block, or a fixed text when there is none. */
function failureOf(output: string, name: string, status: string): string {
  const start = output.indexOf(`Executing test ${name}...`);
  const end = output.indexOf("Executing test ", start + 1);
  const block = output.slice(start, end === -1 ? output.indexOf("RESULTS", start) : end);
  const exception = /^Exception: (.+)$/m.exec(block);
  if (exception) {
    return exception[1]!.trim();
  }
  return status === "FAIL" ? "the test returned false" : "the test ended with an error";
}

/**
 * Parses the output of `monkeydo <prg> <device> -t` into one record per test.
 * The criterion ID and Given/When/Then text come from the comment above each
 * test function in the sources. Throws `MissingMetadataError` for tests
 * without such a comment, and an Error when the output has no results table.
 */
export function parseCiqOutput(output: string, sources: CiqSource[]): TestRecord[] {
  const lines = output.split(/\r?\n/).map((line) => line.trim());
  const header = lines.findIndex((line) => line.startsWith("Test:") && line.includes("Status:"));
  if (header === -1) {
    throw new Error("The Run No Evil output has no results table. Did the build or the run fail?");
  }
  const metadata = metadataByName(sources);
  const records: TestRecord[] = [];
  const untitled: string[] = [];

  for (const line of lines.slice(header + 1)) {
    const row = RESULT_ROW.exec(line);
    if (!row) {
      break;
    }
    const [, name, result] = row as unknown as [string, string, string];
    const meta = metadata.get(name);
    const parsed = meta ? parseAcTitle(meta.title) : null;
    if (!meta || !parsed) {
      untitled.push(name);
      continue;
    }
    const status = result === "PASS" ? "passed" : "failed";
    records.push({
      ...parsed,
      title: meta.title,
      status,
      actual: status === "passed" ? "as expected" : failureOf(output, name, result),
      durationMs: 0,
      file: meta.file,
    });
  }

  if (untitled.length > 0) {
    throw new MissingMetadataError(untitled);
  }
  return records;
}

function monkeyCFiles(dir: string): string[] {
  return readdirSync(dir, { withFileTypes: true }).flatMap((entry) => {
    const path = join(dir, entry.name);
    if (entry.isDirectory()) {
      return monkeyCFiles(path);
    }
    return entry.name.endsWith(".mc") ? [path] : [];
  });
}

/** Reads a saved Run No Evil output and the test sources under `test/`. */
export function readCiqReport(outputPath: string, repoRoot: string): TestRecord[] {
  const sources = monkeyCFiles(join(repoRoot, "test")).map((path) => ({
    file: relative(repoRoot, path),
    text: readFileSync(path, "utf8"),
  }));
  return parseCiqOutput(readFileSync(outputPath, "utf8"), sources);
}
