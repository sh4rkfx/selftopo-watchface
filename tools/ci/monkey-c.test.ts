import { readFileSync } from "node:fs";
import { expect } from "vitest";
import { parse } from "yaml";
import { acTest } from "../testing/ac-test";

interface Step {
  name?: string;
  run?: string;
}
interface Workflow {
  jobs: Record<string, { steps: Step[] }>;
}

const ci = parse(
  readFileSync(new URL("../../.github/workflows/ci.yml", import.meta.url), "utf8"),
) as Workflow;

acTest(
  "#9-AC5",
  {
    given: "the CI workflow",
    when: "it is read",
    then: "the tests job runs the Monkey C unit tests on fenix7",
  },
  () => {
    const runs = (ci.jobs.tests?.steps ?? []).map((step) => step.run ?? "");
    const monkeyC = runs.find((run) => run.includes("ghcr.io/matco/connectiq-tester@sha256:"));
    expect(monkeyC).toBeDefined();
    expect(monkeyC).toMatch(/\bfenix7\b/);
    expect(monkeyC).toContain("test-results/ciq.txt");
  },
);

acTest(
  "#18-AC1",
  {
    given: "the CI workflow",
    when: "the Monkey C test step is read",
    then: "it runs in a shell with pipefail",
  },
  () => {
    const step = (ci.jobs.tests?.steps ?? []).find(
      (s) => s.name === "Monkey C unit tests on fenix7",
    );
    expect(step?.run).toMatch(/^set -[a-z]*o pipefail/m);
  },
);

acTest(
  "#31-AC2",
  {
    given: "scripts/ciq.sh",
    when: "its release command is read",
    then: "it builds bin/selftopo-release.prg with the compiler's release flag -r, which leaves out debug-only code such as the demo states",
  },
  () => {
    const script = readFileSync(new URL("../../scripts/ciq.sh", import.meta.url), "utf8");
    const release = script.match(/^ {2}release\)\n([\s\S]*?)\n {4};;/m)?.[1] ?? "";
    expect(release).toMatch(/monkeyc" -f monkey\.jungle .*-o bin\/selftopo-release\.prg .*-r\b/);
  },
);
