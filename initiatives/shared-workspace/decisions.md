# Automatic decisions: shared-workspace

Choices the pipeline made without asking. To change one, cite its line and ask.

## spec-initiative
- Initiative name → `shared-workspace` (default)
- What does `read_workspace` return when the window does not exist? → a success result that says the workspace is not open, distinguishable from an open but empty one; reading never creates the window (default)
- What happens to the text when the user closes the window? → it is gone, as with any Cuis workspace; the next write opens a fresh one, and a replace carrying an old revision fails (default)
- What happens in an image with no UI? → both operations fail promptly with a clear error, never hang (default)
- Does a read include edits the user has not saved? → yes; Cuis's `TextModel` applies typed edits to `actualContents` as they are made (prior)
- Is there a size limit? → yes, oversized text is rejected explicitly and never truncated silently; the functional spec sets the value (default)
- Does appended text carry a marker showing it came from the agent? → no; text is inserted as given, starting on a new line when the workspace is not empty (default)

## spec-functional
- In what form is text returned? → plain source as Cuis saves a workspace to a file, so editor arrows come back as `:=` and `^` (prior)
- Size limit value? → 64 KB for the whole workspace text, on reads and writes; same figure as the `run_smalltalk` output cap (prior)
- Is a write retried after a lost connection? → never once sent; the call fails with `unreachable` and says the outcome is unknown, because the client's current resend could duplicate an append (default)
- What if the text was changed and then changed back? → the old revision is valid again; the text is the one that was read (default)
- Does a write return a revision? → yes after a replace or a window-creating append; `null` after an append to an open workspace, so unseen user edits cannot be overwritten (default)
- Replace without a revision? → allowed only when the workspace is not open; otherwise `stale_revision` (default)
- Revision supplied with append? → `invalid_request`, not silently ignored (default)
- Empty text? → rejected on append, clears the workspace on replace (default)
- How long may a call wait for the UI? → 3 seconds, then `ui_busy` and the write is cancelled; below the bridge's 5-second request timeout (default)
- Is a headless image with a bridge treated as having no UI? → yes, `no_ui`; the user could not see the window (default)
- Do writes raise the window or take focus? → no; a new window opens visibly but does not take keyboard focus (default)
- What identifies the shared workspace? → the window itself, not its title; it survives renames, sessions and image save/restart (default)
- Can the user undo an agent write? → yes, as one undo step; append also keeps earlier undo steps (default)
- Line endings? → CRLF and CR are stored as single newlines (default)
- Design mockup? → none (default)

## spec-technical
- Where does the Cuis code live? → a new class, `McpBridgeSharedWorkspace`, in the existing `MCP-Bridge` package (prior)
- Protocol version? → 3 to 4, on both sides (prior)
- What is a revision made of? → a random key per window plus a hash of the text that ignores syntax highlighting; no copies of past texts are kept (default)
- When is a write answered? → once the text has changed, before the window is refreshed; highlighting 64 KB takes up to about 9 s and would outlast the client timeout (default)
- Which operations are never resent? → only `write_workspace`; reads and existing operations keep the current resend (prior)
- What happens to the connection after a request timeout? → it is closed for every operation, so a late reply cannot answer the next request (default)
- How is a headless image detected? → `Smalltalk isHeadless` or the `-headless` VM option, which `isHeadless` does not report (default)
- Text containing U+FEFF (byte order mark)? → `invalid_request`; Cuis would drop the character silently (default)
- Maximum request line? → 1 MiB, then `invalid_request` and the connection is closed (default)
- Where are inputs validated? → in Cuis; the bridge checks only that `text` alone is within 64 KB (default)
- Undo history of a newly opened window? → empty, so undo cannot remove the first text (default)
- Is workspace text logged when `verbose` is on? → no, only the operation and size (default)

## spec-implement-lite
- Exact error messages? → as shown in `mcp-bridge/PROTOCOL.md` (default)
- Unpaired surrogates in a request? → `invalid_request` for the whole line, for every operation, not only in `text` (default)
- Escaped surrogate pairs? → joined into one character before parsing, because the Cuis Json reader keeps the halves apart (default)
- How is the connection closed after an over-long line? → the error is sent first, then the socket is closed with up to 1 s for the client to receive it (default)
- What does a read return for a carriage return typed or pasted by the user? → a newline (default)
- Where is the test switch that treats a headless image as visible? → `McpBridgeServer treatAsVisibleUI`, next to `verbose` (default)
- Is a read resent when no reply arrives? → no, only after a dropped connection (default)
- Replies in Latin-only text were not sent as UTF-8, for every operation. Fix it here? → yes, in `sendEnvelope:`; accented text in the workspace depends on it (default)
