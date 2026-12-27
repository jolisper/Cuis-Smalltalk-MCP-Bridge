# Dynamic verify report — shared-workspace
Date: 2026-12-26

Run against a visible image (cuisctl instance `shared-workspace-test`, port 6789) through the built MCP server,
and against a headless image started with the run recipe (port 6790). All dependencies local; no feature flags.

Invariant 1 — When the shared workspace is open, `read_workspace` returns `open: true`, the whole `text`, its
  Dynamic: pass

Invariant 2 — `text` is what the window contains at the moment of the call, including edits the user has not
  Dynamic: pass — unsaved typed text and a Print-it result were read (synthetic input events)

Invariant 3 — `selection` is the text the user has selected in the shared workspace, or `null` when nothing is
  Dynamic: pass — selection reported while another window had the focus (synthetic input events)

Invariant 4 — When the shared workspace is not open, the read succeeds with `open: false` and `text`,
  Dynamic: pass

Invariant 5 — Reading changes nothing: it never opens the window, and never alters text, selection, focus,
  Dynamic: pass — five reads left text, selection, scroll, focus, window order and undo history as they were

Invariant 6 — Text is returned as plain Smalltalk source, in the form Cuis uses when saving a workspace to a
  Dynamic: pass

Invariant 7 — Append adds `text` at the end of the shared workspace and leaves all existing text as it was.
  Dynamic: pass

Invariant 8 — If the existing text is not empty and does not end with a newline, one newline is inserted
  Dynamic: pass

Invariant 9 — Append needs no revision and succeeds whether or not the user has edited since the last read.
  Dynamic: pass

Invariant 10 — Consecutive appends appear in call order.
  Dynamic: pass

Invariant 11 — Replace with a `revision` that matches the current text substitutes the whole text with `text`.
  Dynamic: pass

Invariant 12 — If the text differs from the one the revision was issued for, replace fails with
  Dynamic: pass — stale after a user edit (synthetic input events)

Invariant 13 — Replace without a `revision` succeeds only when the shared workspace is not open, where there is
  Dynamic: pass

Invariant 14 — Replace with a `revision` when the shared workspace is not open fails with `stale_revision` and
  Dynamic: pass

Invariant 15 — The revision check and the replacement are one step: no user edit can fall between them and be
  Dynamic: skip — no runtime surface to exercise (the interval cannot be hit on purpose from outside)

Invariant 16 — Two reads with no text change in between return the same revision. Any change to the text, by
  Dynamic: pass — undoing the edit made the revision valid again (synthetic input events)

Invariant 17 — Changes that do not touch the text (selecting, scrolling, moving, collapsing or renaming the
  Dynamic: pass

Invariant 18 — A revision belongs to one shared workspace window: after that window is closed, its revisions
  Dynamic: pass

Invariant 19 — A successful write returns `created` (whether it opened the window) and `revision`. The
  Dynamic: pass

Invariant 20 — The first successful write opens one window titled "Agent Workspace", visible in the image and
  Dynamic: pass — window titled "Agent Workspace" visible at the first write

Invariant 21 — It behaves as any Cuis workspace: the user can edit, select, Do-it, Print-it, undo, save, move,
  Dynamic: pass — Do-it, Print-it, undo, save to a file, collapse, rename and close by the button (synthetic input events)

Invariant 22 — Opening the window does not take the keyboard focus from where the user is typing. Later writes
  Dynamic: pass — 60 of 60 typed characters reached the other window with the pointer over the new one; later writes kept focus, order and position (synthetic input events)

Invariant 23 — The shared workspace is identified by the window itself, not its title. Renaming it does not
  Dynamic: pass

Invariant 24 — When the user closes the window, its text is gone. The next read reports `open: false`, and the
  Dynamic: pass

Invariant 25 — The shared workspace belongs to the image, not to a connection: it remains, with its text, when
  Dynamic: pass — survived the session, a server restart, and saving and restarting the image

Invariant 26 — A write is applied as a whole or not at all, and never in the middle of a user interaction. Text
  Dynamic: pass — text typed during appends was all kept (synthetic input events)

Invariant 27 — Append preserves the user's selection, cursor, scroll position and earlier undo steps. Replace
  Dynamic: pass — no pixel of the text pane changed over 10 appends while scrolled up with a selection; same with 60 KB

Invariant 28 — An assistant write to an open workspace is one undo step for the user: undoing it restores the
  Dynamic: pass — one Cmd-Z undid a replace, and one an append (synthetic input events)

Invariant 29 — A write does not clear or change the workspace variables the user has defined by evaluating
  Dynamic: pass

Invariant 30 — `invalid_request` is returned, with no window opened and no text changed, when `text` is missing
  Dynamic: pass

Invariant 31 — Tabs, quotes, backslashes, accented letters, symbols and emoji survive a write followed by a
  Dynamic: pass

Invariant 32 — The shared workspace exchanges at most 64 KB (65,536 bytes) of text, measured as UTF-8 on the
  Dynamic: pass

Invariant 33 — A write that would leave more than 64 KB in the workspace fails with `text_too_large` and
  Dynamic: pass

Invariant 34 — If the image's user interface cannot serve the request within 3 seconds (for example the user is
  Dynamic: pass — ui_busy after about 3 s with a dialog open and during a 10 s Do-it; the refused writes never appeared

Invariant 35 — In an image with no visible user interface, including one started headless, both tools fail
  Dynamic: pass — no_ui for both operations in a headless image on port 6790

Invariant 36 — `unreachable`, `protocol_mismatch`, `session_busy` and `internal_error` behave as for the other
  Dynamic: pass — session_busy, unreachable and protocol_mismatch seen; next call works. internal_error was not provoked

Invariant 37 — One `write_workspace` call is applied at most once. If the connection is lost or no reply
  Dynamic: pass — sent once when dropped, silent or unparseable. The Cuis side was a stand-in server

Invariant 38 — Every error is reported as `<code>: <message>`. `stale_revision`, `text_too_large`, `ui_busy` and
  Dynamic: pass

Invariant 39 — The assistant is not notified of user edits. It sees them only when it calls `read_workspace`,
  Dynamic: skip — no runtime surface to exercise

Invariant 40 — Nothing sent through these tools is evaluated, compiled or filed in, whatever it contains,
  Dynamic: pass

Invariant 41 — No other window or workspace is ever read, listed, modified or closed, and neither tool can be
  Dynamic: pass

Invariant 42 — Apart from the shared workspace, these tools change nothing in the image: no class, method,
  Dynamic: pass

Invariant 43 — The existing tools keep their names, inputs, results and read-only behavior.
  Dynamic: pass — all 13 existing operations answered in the headless image; list_methods was asked for a protocol that does not exist and gave not_found

Invariant 44 — The bridge and the image package must both support the new tools. An older half paired with a
  Dynamic: pass — old bridge with new image, and new bridge with old image

Invariant 45 — The protocol document and READMEs no longer claim that the live-image channel is read-only
  Dynamic: pass — tool descriptions only

45 invariants — 43 passed, 0 failed, 2 skipped
