# Static verify report — shared-workspace
Date: 2026-12-26

Invariant 1 — When the shared workspace is open, `read_workspace` returns `open: true`, the whole `text`, its
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2117

Invariant 2 — `text` is what the window contains at the moment of the call, including edits the user has not
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1666

Invariant 3 — `selection` is the text the user has selected in the shared workspace, or `null` when nothing is
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1672

Invariant 4 — When the shared workspace is not open, the read succeeds with `open: false` and `text`,
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1635, mcp-bridge/image/Tests-MCP-Bridge.pck.st:1657

Invariant 5 — Reading changes nothing: it never opens the window, and never alters text, selection, focus,
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1679

Invariant 6 — Text is returned as plain Smalltalk source, in the form Cuis uses when saving a workspace to a
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1819, mcp-bridge/image/Tests-MCP-Bridge.pck.st:1835

Invariant 7 — Append adds `text` at the end of the shared workspace and leaves all existing text as it was.
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1643, mcp-bridge/image/Tests-MCP-Bridge.pck.st:1690

Invariant 8 — If the existing text is not empty and does not end with a newline, one newline is inserted
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1690, mcp-bridge/image/Tests-MCP-Bridge.pck.st:1697

Invariant 9 — Append needs no revision and succeeds whether or not the user has edited since the last read.
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1712, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2194

Invariant 10 — Consecutive appends appear in call order.
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1392 (requests in general; consecutive appends were checked live)

Invariant 11 — Replace with a `revision` that matches the current text substitutes the whole text with `text`.
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1719, mcp-bridge/image/Tests-MCP-Bridge.pck.st:1728

Invariant 12 — If the text differs from the one the revision was issued for, replace fails with
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1735, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2140

Invariant 13 — Replace without a `revision` succeeds only when the shared workspace is not open, where there is
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1747, mcp-bridge/image/Tests-MCP-Bridge.pck.st:1753

Invariant 14 — Replace with a `revision` when the shared workspace is not open fails with `stale_revision` and
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1761

Invariant 15 — The revision check and the replacement are one step: no user edit can fall between them and be
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2150

Invariant 16 — Two reads with no text change in between return the same revision. Any change to the text, by
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1766, mcp-bridge/image/Tests-MCP-Bridge.pck.st:1776

Invariant 17 — Changes that do not touch the text (selecting, scrolling, moving, collapsing or renaming the
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1785, mcp-bridge/image/Tests-MCP-Bridge.pck.st:1798

Invariant 18 — A revision belongs to one shared workspace window: after that window is closed, its revisions
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1809

Invariant 19 — A successful write returns `created` (whether it opened the window) and `revision`. The
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1703, mcp-bridge/image/Tests-MCP-Bridge.pck.st:1719

Invariant 20 — The first successful write opens one window titled "Agent Workspace", visible in the image and
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1889

Invariant 21 — It behaves as any Cuis workspace: the user can edit, select, Do-it, Print-it, undo, save, move,
  Static: no coverage found — only undo, selection and variables are tested; Do-it, Print-it, save and close by the user are ordinary Cuis behavior, checked live

Invariant 22 — Opening the window does not take the keyboard focus from where the user is typing. Later writes
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1925, mcp-bridge/image/Tests-MCP-Bridge.pck.st:1937

Invariant 23 — The shared workspace is identified by the window itself, not its title. Renaming it does not
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1899

Invariant 24 — When the user closes the window, its text is gone. The next read reports `open: false`, and the
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1913

Invariant 25 — The shared workspace belongs to the image, not to a connection: it remains, with its text, when
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2320 (save and restart checked live only)

Invariant 26 — A write is applied as a whole or not at all, and never in the middle of a user interaction. Text
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1712, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2028

Invariant 27 — Append preserves the user's selection, cursor, scroll position and earlier undo steps. Replace
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1952

Invariant 28 — An assistant write to an open workspace is one undo step for the user: undoing it restores the
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1985, mcp-bridge/image/Tests-MCP-Bridge.pck.st:1998

Invariant 29 — A write does not clear or change the workspace variables the user has defined by evaluating
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2017

Invariant 30 — `invalid_request` is returned, with no window opened and no text changed, when `text` is missing
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2194, mcp-bridge/image/Tests-MCP-Bridge.pck.st:1417

Invariant 31 — Tabs, quotes, backslashes, accented letters, symbols and emoji survive a write followed by a
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2173, mcp-bridge/image/Tests-MCP-Bridge.pck.st:1847

Invariant 32 — The shared workspace exchanges at most 64 KB (65,536 bytes) of text, measured as UTF-8 on the
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1863, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2181

Invariant 33 — A write that would leave more than 64 KB in the workspace fails with `text_too_large` and
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:1883, mcp-bridge/image/Tests-MCP-Bridge.pck.st:1875

Invariant 34 — If the image's user interface cannot serve the request within 3 seconds (for example the user is
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2232

Invariant 35 — In an image with no visible user interface, including one started headless, both tools fail
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2222

Invariant 36 — `unreachable`, `protocol_mismatch`, `session_busy` and `internal_error` behave as for the other
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2263, mcp-bridge/image/Tests-MCP-Bridge.pck.st:150

Invariant 37 — One `write_workspace` call is applied at most once. If the connection is lost or no reply
  Static: covered — mcp-bridge/server/src/cuisClient.test.ts:454, mcp-bridge/server/src/cuisClient.test.ts:466, mcp-bridge/server/src/cuisClient.test.ts:477

Invariant 38 — Every error is reported as `<code>: <message>`. `stale_revision`, `text_too_large`, `ui_busy` and
  Static: covered — mcp-bridge/server/src/tools.test.ts:287

Invariant 39 — The assistant is not notified of user edits. It sees them only when it calls `read_workspace`,
  Static: no coverage found — it states that something does not exist (a notification), so there is nothing to call

Invariant 40 — Nothing sent through these tools is evaluated, compiled or filed in, whatever it contains,
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2285

Invariant 41 — No other window or workspace is ever read, listed, modified or closed, and neither tool can be
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2302

Invariant 42 — Apart from the shared workspace, these tools change nothing in the image: no class, method,
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2285

Invariant 43 — The existing tools keep their names, inputs, results and read-only behavior.
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:312, mcp-bridge/server/src/tools.test.ts:11

Invariant 44 — The bridge and the image package must both support the new tools. An older half paired with a
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:126, mcp-bridge/image/Tests-MCP-Bridge.pck.st:224

Invariant 45 — The protocol document and READMEs no longer claim that the live-image channel is read-only
  Static: covered — mcp-bridge/server/src/tools.test.ts:300 (tool descriptions; the documents were read, not tested)

45 invariants — 43 covered, 2 uncovered
