---
status: archived
archived: 2026-12-26
started: 2026-12-26
---

# Logbook: cuisctl-help

## Plan (spec-implement-lite, auto)

1. [Scaffold] runInput.ts: export DEFAULT_TIMEOUT_SECONDS / MAX_TIMEOUT_SECONDS
2. [TDD] help.ts + help.test.ts: HelpRow, GLOBAL_OPTIONS, globalHelp, commandHelp, alignment
3. [Scaffold] runCli.ts: Command gains args/usageArgs/summary/options (replacing accepts), VALUE_PLACEHOLDER, COMMANDS reordered, flag check reads options, header comment
4. [TDD] runCli.ts: helpRequested, namedCommand, help branch, global/command help builders (tests in runCli.test.ts)
5. [TDD] runCli.ts: usageHint(command?) / usage(message, command?) and call sites (tests in runCli.test.ts)
6. [TDD] runCli.test.ts: remaining invariant tests (help-wins, `--`, agreement, lock, platform/home independence)
7. [TDD] cli.test.ts: entry-point help test through dist/cli.js
8. [Scaffold] cuisctl/README.md: Help subsection, exit-code row, hint example
9. [Scaffold] .claude/skills/cuisctl/SKILL.md: help as the exception to "always add --json"

Baseline: 385 passing, 33 skipped (31 files).

## Progress

- phase 1 done: runInput.ts exports DEFAULT_TIMEOUT_SECONDS / MAX_TIMEOUT_SECONDS
- phase 2 done: help.ts (HelpRow, GLOBAL_OPTIONS, globalHelp, commandHelp), 3 layout tests
- phase 3 done: Command table carries args/usageArgs/summary/options; COMMANDS reordered; flag check reads options; VALUE_PLACEHOLDER; header comment (existing suite green)
- phase 4 done: helpRequested, namedCommand (value options derived from OPTIONS), help branch, global/command help builders
- phase 5 done: usageHint(command?) / usage(message, command?), known(); parse-time pointer via namedCommand(argv)
- phase 6 done: invariant tests 1, 2, 9-14, 16, 21 (green on first run: properties hold structurally)
- phase 7 done: cli.test.ts entry-point help test (open stdin pipe, no stderr, no home)
- phase 8 done: README Help subsection, exit-code row, hint example
- phase 9 done: cuisctl skill Invocation bullet

Note: one flaky timeout seen once in runCli "aborts a run in flight via ctx.signal" (53 s stall under full-suite load); passed on re-run alone and in every later full run.

## Summary

Implementation complete. Phases executed: 4 scaffolding (1, 3, 8, 9), 5 TDD (2, 4, 5, 6, 7).
Tests: 451 passing, 33 skipped (real-Cuis integration, opt-in); baseline was 385. Added 66 tests
(help.test.ts 3, runCli.test.ts 62, cli.test.ts 1). Phase 6 and 7 tests were green on first run:
those invariants hold structurally once phases 3-5 were in (one `options` record, help branch
before parsing).

Commits: e1a1e62 feat(cuisctl): add --help / -h and a help pointer in the usage hint;
0b4d991 docs(cuisctl): document help and the usage hint pointer.

## Auto verification

Round 1:
- Static: 25 of 27 invariants covered by tests (verify-static-report.md). 26 and 27 are
  documentation invariants; the technical spec makes them a review step; reviewed, no test added.
- Dynamic (run-cuisctl recipe, local throwaway home): 25 passed, 0 failed, 2 skipped (26, 27: no
  runtime surface). Invariant 11 exercised on macOS only (other platforms not reachable live;
  covered by tests with an injected platform). verify-dynamic-report.md.
- Findings: none. One script error of mine (`--json` placed after `--`) re-run correctly; not a
  defect.
- Fixes: none.
Stop reason: round 1 fixed nothing.

Observation (not a defect, pre-existing behavior kept by invariant 1): `--help=yes` reports
`unknown option: --help` and `-hx` reports `unknown option: -h`, because parseArgs names the option
without its value.

## Implementation files

/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/cuisctl/src/commands/runInput.ts
/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/cuisctl/src/help.ts
/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/cuisctl/src/help.test.ts
/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/cuisctl/src/runCli.ts
/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/cuisctl/src/runCli.test.ts
/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/cuisctl/src/cli.test.ts
/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/cuisctl/README.md
/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/.claude/skills/cuisctl/SKILL.md


## Retrospective

All 9 planned phases were completed in one auto pass: 4 scaffolding (1, 3, 8, 9) and 5 TDD (2, 4, 5, 6, 7). Tests went from 385 to 451 passing (+66), with 33 opt-in real-Cuis tests skipped. Nothing deviated from the functional spec. The only choices made without asking were the flag order in per-command help, which follows invariant 20's order, the flag descriptions, and reviewing documentation invariants 26 and 27 instead of testing them. The verification round found no defects. Static checks covered 25 of 27 invariants with tests; dynamic checks passed 25 and skipped 26 and 27, which have no runtime surface. Invariant 11 was checked live on macOS only, and injected-platform tests cover the other platforms.

Lessons:
- Holding each command's options in one record and checking for help before parsing let the phase 6–7 invariant tests pass on their first run.
- One `runCli` abort test stalled once under full-suite load and passed on rerun. It's worth watching for flakiness.
- `--help=yes` and `-hx` still report `--help` and `-h` as unknown options, because `parseArgs` names the option without its value. The spec meant to keep this existing behavior.
