# shared-workspace — Technical Spec

## Context

Behavior is defined in [functional-spec.md](functional-spec.md); invariant numbers below refer to it.
The feature adds two operations to the existing chain: MCP tool → `CuisClient` → one JSON line over
TCP 6789 → `McpBridgeConnection` in the image. Three properties of today's code do not fit it:
requests are assumed to be small and ASCII, a request may be sent twice, and no operation touches the UI.

**Image side**, `mcp-bridge/image/MCP-Bridge.pck.st`

- `requestLoop` (65–95) treats each `receiveDataTimeout:` result as one whole request. Cuis returns
  at most 2000 bytes per call, so longer requests break. The bytes are not decoded as UTF-8 (`é`
  arrives as `Ã©`); `sendData:` already encodes output correctly. The log call renders `params`
  even when `verbose` is off.
- `parseRequest:` (116–120) traps only `JsonSyntaxError`; truncated JSON signals a plain `Error`.
- `operationHandlers` (97–114), `selectorParamFrom:` (236–244), `sendSuccess:` and
  `sendError:message:` (295–317) are the patterns new handlers follow. `paramNamed:from:` (285–289)
  cannot tell a missing param from `null`.
- Requests run in a background process at `highIOPriority` (`start`, 58–63), not in the UI process.
- The inactivity check (434–442) destroys the socket after 60 s; `noteActivityFor:` (417–422) is
  called only on send. `McpBridgeServer stop` (400–408) ends only the polling process.

**Bridge side**, `mcp-bridge/server/src/`

- `cuisClient.ts`: `attachResponseHandler` (101–121) decodes UTF-8 per chunk, which corrupts
  characters split across chunks, and calls `JSON.parse` unguarded; `connect` (123–178) has the same
  decoding. `doSendRequest` (180–188) leaves the socket open on timeout, so a late reply can answer
  the next request. `doSendRequestWithReconnect` (190–206) resends after a lost connection.
- `protocol.ts` (version constant at line 13, codes at 15–22, request union at 136–150) and `tools.ts` (`TOOL_METADATA`
  23–142, `createTools` 149–181) are extended. `index.ts` does not change.

**Cuis 7.8 facts the design depends on** (read in the base image source, most confirmed by headless probes)

- `UISupervisor whenUIinSafeState:` queues a block that the world runs between interactions. Modal
  menus and dialogs do not run the queue. With no UI, it runs the block at once in the caller.
- `Smalltalk isHeadless` is **false** under the `-headless` flag, where a world still exists.
- `TextModel>>logUndoAndReplaceFrom:to:with:` records undo; `basicActualContents:` does not keep it.
  `updateActualContents` replaces the editor and loses the selection.
- The syntax styler rewrites characters in the model: `_` becomes a left arrow and, by preference,
  `:=` and `^` become arrow characters. `Workspace>>contentsForFileSaving` maps them back.
- At 64 KB, a model replace takes about 5 ms, but styling takes 7.6–9.1 s and blocks the UI.

## Proposed changes

### Transport in `McpBridgeConnection`

- Keep a byte buffer per connection. Read, append, and process every complete line; keep the rest.
  Note activity on received data, so a request in progress is not cut by the inactivity check.
- An unfinished line over 1 MiB gets `invalid_request` and the connection is closed. A 64 KB text
  is below this even if every byte is JSON-escaped (6 × 64 KB).
- Decode each line with `Character isValidUtf8:` and `UnicodeString fromUtf8Bytes:`; invalid bytes
  are `invalid_request`. `parseRequest:` also traps `Error`, still answering "malformed JSON request".
- Reject a line containing U+FEFF as `invalid_request` with a specific message: the Cuis string
  streams skip that character, so it would be lost silently. This includes a `﻿` escape in `text`.
- Render log arguments only when `verbose` is on. For the two workspace operations, log the name
  and text size, never the text.

### `McpBridgeSharedWorkspace` (new class, `MCP-Bridge` package)

Owns the window, revisions and text rules; knows nothing about sockets or JSON. Class-side state
holds the window and its revision key. It lives in the image, so it survives `stop` and image save
(25). Every method here runs in the UI process.

- **Open** means the window reference is set, is in the world and has a model. It is checked on
  every call, so a closed window needs no hook; a stale reference is cleared.
- **Text form**: one pass over the UTF-8 bytes maps arrow characters to `:=`, `^` and drops the
  zero-width space the styler adds. It must equal `contentsForFileSaving`, which is not used because
  it takes about 1 s on 64 KB of non-ASCII text. The selection gets the same mapping.
- **Revision**: a random key per window plus a polynomial hash modulo 2^127−1 of the text, with
  `:=`-style arrows read as `:=` and a lone left arrow as `_`. Styling therefore never changes a
  revision (17), and a real edit does. Tradeoff: keeping a copy of each text read would be exact but
  would accumulate memory; a counter could not accept an undone edit (16).
- **Write**, in order: convert CRLF/CR to LF; check open state and revision; build the resulting
  text and check its size; then change the model between two `startNewUndoRedoCommand` calls, so the
  write is one undo step (28). Every check precedes every change. Do not use the accept path (29).
- **View refresh after a write**: recompose the text, restore the editor's mark and point, call
  `userHasEdited` and `updateFromTextComposition`, then restore the scroll with
  `scrollBy: currentOffset - savedOffset`. Setting `scrollerOffset:` directly is reset to 0. For
  replace, clamp the mark and point to the new text.
- **First write**: open an empty `Workspace` with `openLabel: 'Agent Workspace'`, insert the text by
  the same path, clear undo history, and restore the previous `activeHand` keyboard focus. If
  inserting fails, delete the window.

### UI hand-off (instance side of `McpBridgeConnection`)

1. Validate params. Answer `no_ui` if `UISupervisor ui` is nil, `Smalltalk isHeadless` is true, or
   the VM options include `-headless`. A class-side `treatAsVisibleUI` setting, reset in `tearDown`
   like `verbose`, lets headless tests go past this check.
2. Queue a block with `whenUIinSafeState:` and wait on a semaphore for 3 s.
3. The block and the waiter claim the request under a mutex: `pending → running` or
   `pending → cancelled`. A cancelled block does nothing when it later runs (34). If the block is
   already running at 3 s, the waiter waits for its result instead of reporting `ui_busy`.
4. The block applies the change, stores the result and signals the waiter **before** the view
   refresh. Styling a large text would otherwise outlast the client's 5 s timeout.
5. Errors before the signal become `internal_error`. Errors in the refresh are logged and do not
   turn an applied write into a failure. Neither opens a debugger. If the connection process is
   terminated while waiting, an `ensure:` cancels the pending request.

Reads use the same path. `protocolVersion` becomes 4 and the package `provides` version is raised.

```mermaid
sequenceDiagram
  participant T as write_workspace
  participant C as CuisClient
  participant B as McpBridgeConnection
  participant U as Cuis UI process
  T->>C: sendRequest (no resend)
  C->>B: one JSON line
  B->>B: decode, validate, no_ui check
  B->>U: queue block, wait 3 s
  alt UI free
    U->>U: check revision and size, change model
    U-->>B: result
    B-->>C: reply
    U->>U: refresh view and styling
  else 3 s pass, still pending
    B->>B: cancel
    B-->>C: ui_busy
  end
```

### Bridge

- `protocol.ts`: version 4; codes `stale_revision`, `text_too_large`, `ui_busy`, `no_ui`; param and
  result types for `read_workspace` and `write_workspace`.
- `cuisClient.ts`: decode with `setEncoding('utf8')` in both readers. Unparseable replies become
  `UnreachableError` and close the socket. On request timeout, destroy the socket for every
  operation, so a late reply cannot be matched to the next request.
- `sendRequest` takes `{ resend: false }`, used only by `write_workspace`. A socket known to be
  closed (`destroyed`, `readableEnded` or not `writable`) is reconnected before sending. After
  sending, a drop or timeout is `UnreachableError` saying the write may or may not have been
  applied. Reads and existing operations keep the current resend after a drop.
- `tools.ts`: two metadata entries. Descriptions say that text is not run and only the user can
  evaluate it, and that replace needs a fresh revision. Validation stays in Cuis, in one place. The
  only check here is `text_too_large` when `text` alone, after newline conversion, exceeds 64 KB, so
  that the caller gets the right code instead of hitting the 1 MiB line cap.

### Documentation

- `mcp-bridge/PROTOCOL.md`, changed first by its own rule (line 11): read-only statement (15–20),
  framing and encoding (31–41), version (48, 67, 76, 85, 388), operation and code counts (111, 130,
  146–147, 343), two operation sections after 339, `unreachable` (407–418), waiting (438–440).
- `mcp-bridge/README.md` (3–5, 42–44, 115, 136–174, 313–328) and root `README.md` (5). Explain that
  an image saved with the old package needs it reinstalled: `cuisctl/src/startScript.ts:154`
  installs the package only when `McpBridgeServer` is absent.
- `.claude/skills/run-cuis-mcp-bridge/driver.mjs:20` and its `SKILL.md:120` (version);
  `.claude/skills/test-cuis-mcp-bridge/SKILL.md` (test counts).
- `cuisctl` needs no code change: `portCheck.ts:18` sends version 0 on purpose.

## Implementation sequence

1. `mcp-bridge/PROTOCOL.md` — version 4, two operations, four error codes, encoding and size rules
2. `mcp-bridge/image/MCP-Bridge.pck.st`, `mcp-bridge/image/Tests-MCP-Bridge.pck.st` — transport: line buffering, UTF-8, parse errors, logging
3. `mcp-bridge/image/MCP-Bridge.pck.st`, `mcp-bridge/image/Tests-MCP-Bridge.pck.st` — `McpBridgeSharedWorkspace`: window, text form, revisions, read, append, replace, undo, view refresh
4. `mcp-bridge/image/MCP-Bridge.pck.st`, `mcp-bridge/image/Tests-MCP-Bridge.pck.st` — UI hand-off, `no_ui`, the two handlers, `protocolVersion` 4
5. `mcp-bridge/server/src/protocol.ts`, `mcp-bridge/server/src/cuisClient.ts` and their tests — types, version 4, no-resend writes, timeout and decoding fixes
6. `mcp-bridge/server/src/tools.ts` and its tests — the two tools, descriptions, size pre-check
7. `README.md`, `mcp-bridge/README.md`, `.claude/skills/run-cuis-mcp-bridge/`, `.claude/skills/test-cuis-mcp-bridge/` — documentation, driver version, test counts
8. Manual GUI check with `cuisctl start <name> --bridge` — no file output; steps listed below

## Testing and validation

**SUnit** (`tools/run-headless-tests.sh mcp-bridge/image/run-tests.st 90`). The suite runs inside the
UI process, so queued blocks run only when a test calls `UISupervisor ui runDeferredUIMessages`. This
makes timing deterministic: pump for success, do not pump for `ui_busy`, pump late to prove that a
cancelled write stays cancelled. `tearDown` also closes the shared window.

- Invariants 1–5 — open, closed and empty reads; selection present, absent and unfocused; state
  compared before and after a read.
- Invariant 6 — text form equals `contentsForFileSaving`, with the arrow preference on and off,
  and for a selection that starts or ends at an arrow.
- Invariants 7–10 — append to empty, with and without a final newline, consecutive, with a revision.
- Invariants 11–14 — matching, stale, unknown and absent revision, each with the window open and closed.
- Invariant 15 — an edit made after the request is queued but before pumping gives `stale_revision`.
- Invariants 16–18 — same text, edit, edit undone, select, scroll, collapse, rename, styling that
  converts `_`, and a second window with identical text.
- Invariant 19 — `created` and `revision` for each kind of write.
- Invariants 20, 23, 24 — one window; rename; a decoy titled "Agent Workspace"; close, then write.
- Invariant 22 — focus unchanged on opening; focus, order, position and collapsed state on later writes.
- Invariant 25 — text remains after `McpBridgeServer stop` and restart; image restart is manual.
- Invariants 26, 34 — `ui_busy` without pumping, then pump and check nothing changed; repeat with the
  connection terminated while waiting; an error in the block gives `internal_error` and no change.
- Invariant 27 — selection, cursor, scroll (scrolled down in a long text) and earlier undo after append.
- Invariant 28 — one undo restores the previous text after append and after replace, including
  directly after a user edit (Cuis merges edits made within one second).
- Invariant 29 — bindings and the unsaved-edits flag before and after a write.
- Invariant 30 — each invalid input, including `null` revision, lone surrogates and invalid UTF-8;
  no window appears.
- Invariant 31 — round trip over a real socket, with accents and emoji placed across the 2000-byte
  read boundary; CRLF, CR and mixed endings.
- Invariants 32, 33 — 65,536 and 65,537 bytes, ASCII and multi-byte; a user-enlarged text on read.
- Invariant 35 — `no_ui` without the override in the headless test image; no window appears.
- Invariant 36 — a normal call succeeds on the same connection after each error.
- Invariants 40, 42 — write class definitions, file-in chunks and `Smalltalk quit`; compare class
  and global counts.
- Invariant 41 — another workspace is identical after reads and writes; an unknown target param
  has no effect.
- Invariant 43 — existing tests pass; two requests in one packet and one request in many packets
  are answered in order. `McpBridgeFailingSocketStub` still ends the loop cleanly.

**Vitest** (`npm test --prefix mcp-bridge/server`), against the fake TCP server already used there

- Invariant 37 — the server drops the connection, or never replies, after receiving a write: one
  request received, message says the outcome is unknown. A connection closed beforehand reconnects
  and sends once. The existing "transparently reconnects and retries" test stays green for reads.
- Invariants 36, 38 — each new code is formatted as `<code>: <message>`; a reply that arrives after
  a timeout is not given to the next request; a multi-byte character split across chunks survives.
- Invariant 33 — an oversized `text` fails locally with actual size and limit.
- Invariant 44 — version 4 in the handshake; a mismatch gives `protocol_mismatch` for the new tools.
- Invariant 45 — tool descriptions contain the two required statements. Documents are checked by review.

**Manual GUI check** (phase 8), for what a headless image cannot show

- Invariants 20–22 — window visible on first write while typing in another window with the pointer
  over the new one; typing continues uninterrupted. Do-it, Print-it, save and close work as usual.
- Invariant 25 — save the image with the window open, restart, read.
- Invariant 27 — no visible jump when appending while scrolled up with text selected.
- Invariant 34 — a dialog left open, then a long Do-it: both give `ui_busy`, and nothing appears later.

Invariant 39 needs no code: nothing pushes to the client.

## Risks and mitigations

- **Styling blocks the UI on large texts** (up to about 9 s at 64 KB). This is the cost Cuis already
  has when the user edits such a text. The reply is sent first, but the next call may get `ui_busy`.
  Typical snippets are not affected: 4 KB takes about 28 ms.
- **A text at the size limit can grow after the write**, when styling turns `_` into an arrow that
  reads back as `:=`. A later read then gives `text_too_large`, which is correct and explicit.
- **The transport change affects every operation.** It is phase 2, on its own, and the existing
  suites must pass before phase 3.
- **View refresh uses Cuis editor internals** (`userHasEdited`, `updateFromTextComposition`), which
  may change in later Cuis versions. The tests for invariants 27 and 28 would show it.
