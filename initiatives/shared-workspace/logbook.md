---
status: complete
started: 2026-12-26
---
# shared-workspace — Logbook

Plan: technical-spec phases 1–8 in order. Phase 1 scaffolding (protocol document), 2–6 TDD, 7 documentation,
8 visible-image checks run with `cuisctl` on a test instance named `shared-workspace-test`.

phase 1 done: `mcp-bridge/PROTOCOL.md` describes version 4, two operations, four codes, encoding and size rules
phase 2 done: requests are buffered per line, checked and decoded as UTF-8, limited to 1 MiB; log arguments only when verbose
phase 3 done: `McpBridgeSharedWorkspace` with window, text form, revisions, read, append, replace, undo and view refresh; 42 tests
phase 4 done: UI hand-off with one claim per request, `no_ui` and `ui_busy`, the two handlers, version 4; SUnit 122 passes
phase 5 done: version 4 types, writes sent at most once, timeouts and unparseable replies close the socket, UTF-8 decoding
phase 6 done: `read_workspace` and `write_workspace` tools with the local size check; Vitest 384 passed, 7 skipped
phase 7 done: both READMEs, driver version 4, test counts; updating an image that has the old package is explained
phase 8 done: visible checks run with `cuisctl` and synthetic input events; found and fixed replies with only Latin characters not being UTF-8 (`testRepliesWithOnlyLatinCharactersAreUtf8`); SUnit 123 passes

Implementation complete. Phases executed: 2 scaffolding or documentation (1, 7), 5 TDD (2–6), 1 visible checks (8).
Tests: SUnit 123 passes; Vitest 384 passed, 7 skipped.

## Auto verification

Round 1
- Static: 43 of 45 invariants covered. 21 (user commands in the window) and 39 (no notification) have no test: the first is ordinary Cuis behavior and was checked live, the second has nothing to call.
- Dynamic: 43 passed, 0 failed, 2 skipped (15 and 39, no runtime surface).
- Findings: no defects. Failures seen while running came from the test scripts (`environment`): reading before the typed events had been handled, and a file name collision in the test helper that opened a debugger.
- Fixes: none in this round.
- Not exercised: a physical keyboard and pointer (events were synthetic); `internal_error` live; a real image dropping the connection during a write (a stand-in server was used).
- Stop reason: the round fixed nothing.

## Implementation files

README.md
mcp-bridge/PROTOCOL.md
mcp-bridge/README.md
mcp-bridge/image/MCP-Bridge.pck.st
mcp-bridge/image/Tests-MCP-Bridge.pck.st
mcp-bridge/server/src/cuisClient.ts
mcp-bridge/server/src/cuisClient.test.ts
mcp-bridge/server/src/protocol.ts
mcp-bridge/server/src/tools.ts
mcp-bridge/server/src/tools.test.ts
.claude/skills/run-cuis-mcp-bridge/SKILL.md
.claude/skills/run-cuis-mcp-bridge/driver.mjs
.claude/skills/test-cuis-mcp-bridge/SKILL.md
