---
status: archived
archived: 2026-12-26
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

## Retrospective

All 8 planned phases were completed in one auto pass:
- **Scaffolding or documentation:** phases 1 and 7, the protocol document and the READMEs.
- **TDD:** phases 2–6, covering the transport, `McpBridgeSharedWorkspace`, the UI hand-off and the server tools.
- **Visible checks:** phase 8, run on a `cuisctl` instance with a window.

SUnit tests went from 48 to 123, and Vitest from 358 to 384 passing, with 7 skipped. Nothing deviated from the functional spec. The choices the pipeline made without asking are in `decisions.md`: the 64 KB limit, the 3-second UI wait, `revision: null` after an append, no resend for writes, and `no_ui` for headless images. Verification round 1 found no defects. Static checks covered 43 of 45 invariants with tests; dynamic checks passed 43 and skipped 15 and 39, which have no runtime surface. All keyboard and mouse input was synthetic, and a lost connection mid-write was tested only against a stand-in server.

Lessons:
- **The bridge's first write found old bugs.** Requests were cut at about 2000 bytes, incoming UTF-8 wasn't decoded, and dropped requests were resent. These had stayed hidden because every earlier operation sent small, ASCII-only requests. Phase 2 fixed them for every tool, and the existing suites had to pass before phase 3 started.
- **Phase 8 found a defect the unit tests missed.** Replies whose only non-ASCII characters were Latin-1 accents were not valid UTF-8. It's fixed and has a test. Testing in a real windowed image was worth it.
- **Highlighting is slow.** Cuis's syntax highlighting of a near-64 KB text takes 7–9 seconds, longer than the client's 5-second timeout. So replies go out before the window refreshes, and a call right after a large write may get `ui_busy`.
- **Some test failures came from the test scripts, not the code.** Some reads ran before the queued keystrokes were handled, and a file-name collision in the test helper opened a debugger.
- **Two problems remain.** A request with an unterminated `/*` hangs the Cuis JSON parser. And `cuisctl start --bridge` doesn't replace an older bridge package already saved in an image.
