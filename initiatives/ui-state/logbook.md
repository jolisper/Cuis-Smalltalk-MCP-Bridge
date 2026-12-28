---
status: complete
started: 2026-12-27
---
# ui-state — Logbook

Plan: technical-spec phases 1–9 in order (auto mode).
1. [Scaffold] `mcp-bridge/PROTOCOL.md`: version 5, `get_ui_state`, levels, fields, size rules, safety statement
2. [TDD] `McpBridgeUIState`: levels, level and default, chooser and World menu entry, id registries
3. [TDD] `McpBridgeUISnapshot` at `layout`: windows, kinds, ids, collapsed, active window, focus, pane names
4. [TDD] `context`: selection, Browser, Debugger frames and ids, Inspector, mirror-safe class names, unreadable windows
5. [TDD] `text`: pane texts, Transcript, text form, JSON size, common-length truncation, `text_too_large`
6. [TDD] `handleGetUiState:`, early `off`, level re-read in the UI block, logging, version 5, package versions
7. [TDD] `protocol.ts`, `tools.ts` and tests
8. [Scaffold] READMEs, run/test skills
9. Visible-image checks with `cuisctl` on `ui-state-test`

SUnit baseline before phase 1: 123 passes.

phase 1 done: `PROTOCOL.md` at version 5 with the `get_ui_state` section, revised channel statement, error notes
phase 2 done: `McpBridgeUIState` with levels, default, World menu entry and chooser, id registries; 13 tests
phase 3 done: `McpBridgeUISnapshot` at `layout`: windows, kinds, ids, collapsed, active window, focus and pane names; 21 tests
phase 4 done: `context`: selection, Browser, Debugger frames and ids, Inspector, mirror class names, unreadable windows; SUnit 179 passes
phase 5 done: `text`: pane texts, Transcript, text form, `jsonSizeOf:`, common-length truncation, `text_too_large`; ten 1 MB workspaces take about 140 ms, so no extra optimisation was needed
phase 6 done: `handleGetUiState:` with early `off` and level re-read in the UI block, logging by op name, protocol 5, package `1 4`; SUnit 207 passes
phase 7 done: protocol 5 types, `get_ui_state` tool with its description; Vitest 394 passed, 7 skipped
phase 8 done: both READMEs ("What the assistant sees"), driver and run recipe at version 5, test counts
phase 9 done: visible checks on cuisctl instance `ui-state-test` through a fresh scratch build of the server and a real MCP client; image scripted by a test-only file-drop driver installed only in that instance; input simulated by script; no defects found

Implementation complete. Phases executed: 2 scaffolding or documentation (1, 8), 6 TDD (2–7), 1 visible checks (9).
Tests: SUnit 208 passes (from 123); Vitest 394 passed, 7 skipped (from 384).

Notes:
- TDD was done in small batches of tests per behavior (each batch confirmed red, then green), not strictly one test per cycle, because the Cuis harness runs the whole suite each time (about 25 s).
- `workspace-test` was not running and port 6789 was free, so it was not stopped.

## Auto verification

Round 1
- Static: 45 of 46 invariants covered (`verify-static-report.md`). Invariant 2 (nothing pushed or kept) has no code path to test. Invariant 43 had no test at `off`; `testTheSharedWorkspaceIsNotGovernedByTheLevel` was added and passed at once, since the workspace handlers never read the level.
- Dynamic: 44 passed, 0 failed, 2 skipped (2 and 26, no runtime surface) (`verify-dynamic-report.md`).
- Findings: no defects. One hang came from the test script (compiling in the GUI instance after `cuisctl run` had restored the empty author opened the initials prompt): `environment`; the instance was restarted without saving.
- Fixes: none.
- Not exercised: a real pointer, keyboard or menu click (all simulated by script); `internal_error`; a later package that adds `live`.
- Stop reason: the round fixed nothing.

## Implementation files

/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/mcp-bridge/PROTOCOL.md
/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/mcp-bridge/image/MCP-Bridge.pck.st
/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/mcp-bridge/image/Tests-MCP-Bridge.pck.st
/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/mcp-bridge/server/src/protocol.ts
/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/mcp-bridge/server/src/tools.ts
/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/mcp-bridge/server/src/tools.test.ts
/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/mcp-bridge/server/src/cuisClient.test.ts
/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/README.md
/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/mcp-bridge/README.md
/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/.claude/skills/run-cuis-mcp-bridge/SKILL.md
/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/.claude/skills/run-cuis-mcp-bridge/driver.mjs
/Users/jolisper/Source/Cuis-Smalltalk-MCP-Bridge/.claude/skills/test-cuis-mcp-bridge/SKILL.md

## 2026-12-27 — fix: selection without focus

Defect: the user selected a line in a Workspace of a windowed image, switched to the terminal and
asked; `get_ui_state` answered `focus: null` and `selection: null`. The pinned image has
`focusFollowsMouse` true, so `HandMorph` releases the keyboard focus (`releaseKeyboardFocusIf:`)
when the pointer leaves the pane; the editor keeps its selection, but the snapshot only read the
focused pane's. Phase 9 missed it because the focus was set by script and the pointer never left.

Fix (choices in `decisions.md`, "fix: selection without focus"): from `context`, every window has
`panes`, each text pane with its own `selection` read from the `InnerTextMorph`'s `editor`
variable, focused or not (text fields are still added at `text`); the top-level `selection` is
the focused pane's, or with no focus the first pane of the active window that has one, and the
new `selection_from` names its window and pane. Selections are texts in the size limit. Protocol
stays 5. Functional invariants 19, 25, 27, 32, 33 revised in place, numbering unchanged.

- Red: `testSelectionKeptAfterTheFocusLeaves` (focus, select, `releaseKeyboardFocusIf:`) failed on
  `selection` nil; green after the fix. Then per-pane, fallback, `selection_from`, value pane and
  size tests. SUnit 216 passes (from 208); Vitest 394 passed, 7 skipped; `tsc --noEmit` clean.
- Visible check on `ui-state-test` (GUI, bridge on 6789) through a fresh scratch build of the server
  and a real MCP client: a workspace opened and placed by script, the pointer moved into its pane
  with a synthetic `MouseMoveEvent` dispatched from the hand (focus follows mouse gave it the
  focus), "second line" selected through the editor (simulating the drag), then a synthetic move to
  a World spot no window covers (the focus went to the World). With the image's saved package:
  `focus` and `selection` null, the defect reproduced. After reinstalling the fixed package in the
  running image: `focus` null, `selection` "second line", `selection_from` the workspace's `text`
  pane, and the pane's own `selection`; at `text` the result was 65,535 bytes. Real pointer and
  keyboard were not used. `ui-state-test` stopped without saving; `ui-state-demo` restarted with
  `--bridge`.
