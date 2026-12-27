# shared-workspace — Functional Spec

## Summary

Two MCP tools, `read_workspace` and `write_workspace`, let the AI assistant and the user exchange
Smalltalk code through one visible "Agent Workspace" window in the running Cuis image. The
assistant only reads and writes text; only the user evaluates it. Consumers: the assistant (MCP
tool caller) and the user working in the image.

Terms: the **shared workspace** is that one window and its text. It is **open** while the window
exists in the image, even collapsed or behind other windows. A **revision** is an opaque string
identifying the text of the shared workspace at one moment.

## Design

Design: none provided. The window is a standard Cuis workspace.

## Behavior

### Tools

- `read_workspace()`: returns the state of the shared workspace.
- `write_workspace(text, mode?, revision?)`: `mode` is `"append"` (default) or `"replace"`.

### Reading

1. When the shared workspace is open, `read_workspace` returns `open: true`, the whole `text`, its
   `revision` and the user's `selection`.
2. `text` is what the window contains at the moment of the call, including edits the user has not
   saved and results inserted by Print-it. Nothing is cached between calls.
3. `selection` is the text the user has selected in the shared workspace, or `null` when nothing is
   selected (a bare cursor is not a selection). It is reported even if another window has focus.
4. When the shared workspace is not open, the read succeeds with `open: false` and `text`,
   `revision` and `selection` all `null`. An open but empty workspace returns `open: true` and
   `text: ""`, so the two cases are distinguishable.
5. Reading changes nothing: it never opens the window, and never alters text, selection, focus,
   scroll position, undo history or window order.
6. Text is returned as plain Smalltalk source, in the form Cuis uses when saving a workspace to a
   file: assignment and return arrows shown by the editor come back as `:=` and `^`, and fonts and
   colors are not included. `selection` follows the same rule.

### Writing: append

7. Append adds `text` at the end of the shared workspace and leaves all existing text as it was.
8. If the existing text is not empty and does not end with a newline, one newline is inserted
   first, so the added text starts on its own line. Nothing else is added: no blank line,
   trailing newline, marker or attribution.
9. Append needs no revision and succeeds whether or not the user has edited since the last read.
   Supplying `revision` with append is `invalid_request`, because it would not be checked.
10. Consecutive appends appear in call order.

### Writing: replace

11. Replace with a `revision` that matches the current text substitutes the whole text with `text`.
    An empty `text` is valid and clears the workspace; the window stays open.
12. If the text differs from the one the revision was issued for, replace fails with
    `stale_revision` and changes nothing. The message tells the caller to read again. The same
    holds for a revision that was never issued.
13. Replace without a `revision` succeeds only when the shared workspace is not open, where there is
    nothing to overwrite. If it is open, even if empty, the call fails with `stale_revision` and
    changes nothing.
14. Replace with a `revision` when the shared workspace is not open fails with `stale_revision` and
    does not open a window.
15. The revision check and the replacement are one step: no user edit can fall between them and be
    lost.

### Revisions

16. Two reads with no text change in between return the same revision. Any change to the text, by
    the user or the assistant, makes earlier revisions stale. If an edit is undone so that the text
    is again exactly the one read, that revision may be used, since nothing would be lost.
17. Changes that do not touch the text (selecting, scrolling, moving, collapsing or renaming the
    window, syntax highlighting) do not make a revision stale.
18. A revision belongs to one shared workspace window: after that window is closed, its revisions
    never match a later one, even with identical text.
19. A successful write returns `created` (whether it opened the window) and `revision`. The
    revision is given only when the assistant knows the whole text: after a replace, or an append
    that opened the window. After an append to an open workspace it is `null`, since the user may
    have made edits the assistant has not seen; a later replace requires a read.

### The window

20. The first successful write opens one window titled "Agent Workspace", visible in the image and
    containing the written text. Later writes reuse it; there is never more than one shared
    workspace.
21. It behaves as any Cuis workspace: the user can edit, select, Do-it, Print-it, undo, save, move,
    collapse, rename and close it.
22. Opening the window does not take the keyboard focus from where the user is typing. Later writes
    do not take focus, bring the window to the front, expand or move it.
23. The shared workspace is identified by the window itself, not its title. Renaming it does not
    detach it, and another workspace titled "Agent Workspace" is not treated as shared.
24. When the user closes the window, its text is gone. The next read reports `open: false`, and the
    next append, or replace without a revision, opens a fresh window containing only the new text.
25. The shared workspace belongs to the image, not to a connection: it remains, with its text, when
    the assistant's session ends or the bridge server stops, and a later session continues with it.
    The same applies after the image is saved with the window open and started again.

### Protecting the user's work

26. A write is applied as a whole or not at all, and never in the middle of a user interaction. Text
    the user is typing at that time is kept.
27. Append preserves the user's selection, cursor, scroll position and earlier undo steps. Replace
    may reset the selection, cursor and scroll position.
28. An assistant write to an open workspace is one undo step for the user: undoing it restores the
    previous text, including after a replace.
29. A write does not clear or change the workspace variables the user has defined by evaluating
    code, and does not mark the user's unsaved edits as saved.

### Inputs and limits

30. `invalid_request` is returned, with no window opened and no text changed, when `text` is missing
    or not a string, `text` is empty on append, `mode` is anything but `"append"` or `"replace"`,
    `revision` is present but not a string, or `text` is not valid Unicode.
31. Tabs, quotes, backslashes, accented letters, symbols and emoji survive a write followed by a
    read unchanged, apart from the arrows in invariant 6. CRLF and CR line endings are stored as
    single newlines, and reads always use `\n`.
32. The shared workspace exchanges at most 64 KB (65,536 bytes) of text, measured as UTF-8 on the
    text a read would return. Exactly 64 KB is accepted.
33. A write that would leave more than 64 KB in the workspace fails with `text_too_large` and
    changes nothing. A read when the user has made the text larger also fails with
    `text_too_large`. Both messages give the actual size and the limit; text is never truncated.

### Waiting, errors and connectivity

34. If the image's user interface cannot serve the request within 3 seconds (for example the user is
    running a long Do-it or a dialog is open), the call fails with `ui_busy`. A write that reported
    `ui_busy` was not applied and is never applied later.
35. In an image with no visible user interface, including one started headless, both tools fail
    promptly with `no_ui`. Nothing is created.
36. `unreachable`, `protocol_mismatch`, `session_busy` and `internal_error` behave as for the other
    tools that talk to the image. No error from these tools ends the session: the next call proceeds
    normally.
37. One `write_workspace` call is applied at most once. If the connection is lost or no reply
    arrives after the write was sent, the call fails with `unreachable`, says that the write may or
    may not have been applied, and is not retried automatically. A connection that was already
    closed for inactivity before the call is re-established transparently, as today.
38. Every error is reported as `<code>: <message>`. `stale_revision`, `text_too_large`, `ui_busy` and
    `no_ui` are new codes, each distinct from the existing ones.
39. The assistant is not notified of user edits. It sees them only when it calls `read_workspace`,
    normally because the user asks it to.

### Must not regress

40. Nothing sent through these tools is evaluated, compiled or filed in, whatever it contains,
    including class definitions, file-in syntax or an expression that would quit the image. Code in
    the workspace runs only when the user evaluates it.
41. No other window or workspace is ever read, listed, modified or closed, and neither tool can be
    given a window name or other target.
42. Apart from the shared workspace, these tools change nothing in the image: no class, method,
    global or file.
43. The existing tools keep their names, inputs, results and read-only behavior.
44. The bridge and the image package must both support the new tools. An older half paired with a
    newer one fails every image-backed call with `protocol_mismatch`, as for any protocol change.
45. The protocol document and READMEs no longer claim that the live-image channel is read-only
    reflection only. They state that the only thing it can change is the text of the shared
    workspace and that nothing sent over the wire is executed. The tool descriptions tell the
    assistant that written text is not run and that only the user can evaluate it.
