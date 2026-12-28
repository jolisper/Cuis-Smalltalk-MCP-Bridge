# ui-state — Technical Spec

## Context

Behavior is defined in [functional-spec.md](functional-spec.md); invariant numbers below refer to it.
`get_ui_state` adds one operation to the chain used by the shared workspace (see
`initiatives/_archive/shared-workspace/technical-spec.md`): MCP tool → `CuisClient` → one JSON line
over TCP 6789 → `McpBridgeConnection` → a block run in the Cuis UI process. No research files exist
for this initiative; the Cuis facts below were read in the Cuis 7.8 base source.

**Image side**, `mcp-bridge/image/MCP-Bridge.pck.st`

- `protocolVersion` answers 4 (70–71); the package provides `'MCP-Bridge' 1 3` (3).
- `operationHandlers` (248–266) maps op names to handlers. `descriptionForLogOf:` (235–245) keeps
  the workspace text out of the log.
- `serveInUI:` (421–446) and `runInUI:replyingWith:` (449–465) are the UI hand-off: `no_ui` check,
  `whenUIinSafeState:`, 3 s wait, one claim per request, reply before the rest of the block. They
  are reused unchanged. `hasVisibleUI` (473–478) holds the `-headless` check.
- `McpBridgeSharedWorkspace` (36–44, 730–927) owns the Agent Workspace window (class-side `window`)
  and the text form: `sourceBytesOf:` (788–813) maps the styler's arrows back to `:=` and `^` and
  line ends to LF, as UTF-8 bytes. `isOpen` (776–780) checks the window.
- `sendSuccess:` (540–546) renders with `Json render:`, which writes `", "` between elements and
  `\u007F` for DEL. The bridge re-serializes the result with `JSON.stringify`, so the reply on the
  wire is not the JSON the tool returns.

**Bridge side**, `mcp-bridge/server/src/`

- `protocol.ts`: `PROTOCOL_VERSION` (13), error codes (15–26, unchanged), request union (160–175).
- `tools.ts`: `TOOL_METADATA` (29–162); every forwarded tool shares one handler (202–224) that
  returns `JSON.stringify(result)`, resends reads after a dropped connection, and formats errors as
  `<code>: <message>`. Nothing else in the bridge changes: `cuisClient.ts` already handles UTF-8,
  timeouts and resends.

**Cuis 7.8 facts the design depends on**

- Windows are the `SystemWindow`s among `UISupervisor ui submorphs`, front to back
  (`SystemWindow class>>windowsIn:satisfying:`). Collapsed means hidden (`Morph>>isCollapsed` is
  `visible not`). The active window is `SystemWindow topWindow`. Focus is the active hand's
  `keyboardFocus`; `owningWindow` finds its window.
- Tool windows: `BrowserWindow` (subclasses `HierarchyBrowserWindow`, `CodeFileBrowserWindow`),
  `MethodSetWindow` (`MessageNamesWindow`, `ProtocolBrowserWindow`, `TestResultWindow`, refactoring
  wizard steps), `DebuggerWindow`, `PreDebugWindow` (the notifier), `InspectorWindow`,
  `WorkspaceWindow` (what `Workspace>>openLabel:` opens, so also the Agent Workspace) and
  `TranscriptWindow`, which draws the `Transcript` class with a `TranscriptMorph` and has no text
  pane.
- Browser state is plain instance variables: `selectedSystemCategory`, `selectedClassName` (a
  Symbol, kept even if the class is removed), `metaClassIndicated`, `selectedMessageCategory`,
  `selectedMessage`. A `MethodSet` holds its selection as a `MethodReference` (`classSymbol`,
  `classIsMeta`, `methodSymbol`). `BrowserWindow` and `MethodSetWindow` keep their `codePane`.
- `Debugger` keeps the listed contexts in `contextStack` (no accessor), `contextStackIndex` (0 when
  none is selected) and `contextStackTop`. `contextStackList` holds their print strings, made by
  `ContextPart>>printOn:`, which sends `class` to the receiver: it is not used. `DebuggerWindow`
  keeps its panes in `stackList`, `codePane`, `receiverInspector`, `receiverInspectorText`,
  `contextVariableInspector` and `contextVariableInspectorText`. A notifier calls `expandStack`
  when built, so `Debugger>>isNotifier` is false for it; the window class tells them apart. The
  error text is the window label (`PreDebugWindow>>debug` passes it on to the full debugger;
  `openFullAt:` labels it just 'Debugger').
- `ContextPart` has mirror primitives: `objectClass:` (111), `object:instVarAt:` (173) and
  `object:perform:withArguments:inClass:` (100), which runs a chosen class's method whatever the
  receiver overrides.
- Side effects to avoid when reading: `InnerTextMorph>>editor` installs an editor when there is
  none; `PluggableTextModel>>actualContents` refetches from the provider when its text is nil (for
  an inspector, a field's print string); `PluggableListMorph>>getList` asks the model again;
  `HandMorph>>keyboardFocus` clears a stale focus. The snapshot reads the instance variables
  instead (`editor`, `actualContents`, `list`, `keyboardFocus`).
- The World menu is rebuilt each time it opens from every class side that implements
  `worldMenuOptions` (`DynamicMenuBuilder>>collectMenuOptions`), so a label can show the current
  level. Menu labels starting with `<on>` or `<off>` get a check mark.
- `EphemeronIdentityDictionary` drops an entry when its key is otherwise unreachable.

## Proposed changes

### `McpBridgeUIState` (new class, class side only)

The user's setting and the identifiers. It knows nothing about sockets or JSON, and survives
`McpBridgeServer stop`, image save and package reload as class-side state (invariant 9).

- `levels` answers `#('off' 'layout' 'context' 'text')`, lowest first. `ui-inspection` appends
  `'live'` here and nowhere else.
- `chosenLevel` holds the name the user chose, or nil if they never chose. `level` answers it, or
  `levels last` when it is nil (invariant 8), or when it is a name these `levels` do not contain
  (an older package loaded after a newer one). Storing the name, not an index, keeps a choice
  meaningful when levels are added.
- `level: aLevel includes: aName` compares positions in `levels`. Every level check goes through it.
- `chooseLevel: aName` sets `chosenLevel`. Only the menu calls it; no operation handler does
  (invariant 13).
- `worldMenuOptions` adds a top-level World menu entry, `'Agent visibility: ', self level`, after
  'Restore Display'. Its action pops up a `MenuMorph` with one item per level:
  `<on>`/`<off>`, the name and a one-line description of what that level adds (invariant 12).
- Identifiers: `idFor: anObject in: aRegistry prefix: aString` answers `'w<n>'` for windows and
  `'f<n>'` for contexts, kept in two `EphemeronIdentityDictionary` registries, so closed windows and
  finished contexts are dropped. `<n>` comes from one counter, started from the microsecond clock
  when nil, so an id is never reused, even after the package is reloaded (invariants 15, 23).
  Recording an id is the only state a snapshot writes, and it is private to the package.

### `McpBridgeUISnapshot` (new class, one instance per call)

Built in the UI process with the level read at that moment, it answers an `OrderedDictionary`
through the same answer and refusal blocks as `McpBridgeSharedWorkspace`. Fields are added only when
the level includes them, so higher-level fields are absent, not null (invariant 6).

- **Windows** (`layout`, invariants 14–18): the world's `SystemWindow` submorphs in order. `kind`
  from the window class: `BrowserWindow` except `CodeFileBrowserWindow`, and every
  `MethodSetWindow` → Browser; `DebuggerWindow` and `PreDebugWindow` (`notifier`) → Debugger;
  `InspectorWindow` → Inspector; `WorkspaceWindow` → Workspace, with `agent_workspace` from a new
  `McpBridgeSharedWorkspace class>>isSharedWindow:`; `TranscriptWindow` → Transcript; anything else
  → Other. `title` is `label` as shown, `window_class` the class name, `collapsed` is `visible not`.
- **Focus**: the hand's `keyboardFocus` variable, its `owningWindow`, then the nearest
  `PluggableListMorph` or `TextModelMorph` owning the focused morph, named by kind: Browser lists by
  their `getListSelector` (`systemCategoryList`, `classItems`, `messageCategoryList`,
  `messageList`) and `codePane` as `code`; Debugger by the `DebuggerWindow` variables (a notifier's
  list is `stack`); Inspector by the field list, then the text pane whose model's `textGetter` is
  `#acceptedContents` (`value`) and the other one (`code`); anything in a Workspace or Transcript
  window is `text`; Other windows number their `TextModelMorph`s in reading order, by world position
  of their top left corner, row first. Any other focused pane gives `pane: null`.
- **Context** (invariants 19–25): read from the tools' own state listed in Context.
  - Browser: `category`, `class`, `side`, `protocol`, `selector` from the Browser variables, or from
    the `MethodReference` for method lists, where category and protocol are null. `side` is null
    when `class` is. `unaccepted_edits` from `codePane`'s `InnerTextMorph`.
  - Debugger: `error` is the window label, or null when it is the generic 'Debugger'. `frames` are
    the first 100 of `contextStack`; `more_frames` when it has more or the last listed context has a
    sender. Per frame: the method from `context method` (`methodClass`, `selector`, falling back as
    `ContextPart>>methodClass` does), `block` from `closure notNil`, `receiver_class` from
    `objectClass:` on `context receiver`. `selected_frame` is `contextStackIndex`, null when 0.
  - Inspector: `object_class` from `objectClass:` on the inspector's `object`; `selected_field` is
    the field list morph's `list` item at its `scroller selectedRow`, the text as displayed.
  - Class names use the mirror primitive `object:perform:withArguments:inClass:` with `#name` on
    `Class` or `Metaclass`, so a class that overrides `name` or `class` is not run (invariant 35).
    Nothing is ever sent to a receiver, argument, inspected object or exception.
  - Selections (revised by "fix: selection without focus" in `decisions.md`): a pane has a
    selection when it is a `TextModelMorph` whose `InnerTextMorph`'s `editor` variable is set and
    `hasSelection`; the text is `contentsOf:` from `startIndex` to `stopIndex - 1`. Each entry of
    `panes`, built at `context` for the text panes of the text naming (`code`/`text` for known
    kinds, every text pane for Other), has its `selection`; text fields are added at `text`. The
    top-level `selection` comes from `selectionSource`: with the hand's `keyboardFocus` in a
    listed window, the focused `InnerTextMorph`'s pane unless it is a value pane; otherwise the
    first pane of `SystemWindow topWindow`, in `panes` order, that has a selection.
    `selection_from` names its window and pane. Reading the source is guarded by `on: Error`, so
    a window that cannot be read gives a null selection instead of failing the snapshot. With
    `focusFollowsMouse` (true in the pinned image) `HandMorph` releases the focus on mouse leave
    and `InnerTextMorph>>keyboardFocusChange:` keeps the editor, so the selection is still there.
- **Texts** (`text`, invariants 27–30): the `panes` entries, listed from `context`, gain the
  `actualContents` variable of each pane's model (empty when nil), in the pane order of the focus
  naming. Debugger and Inspector value panes and every list
  are never read. Transcript text is `Transcript contents`. Each goes through
  `McpBridgeSharedWorkspace sourceBytesOf:`, reused rather than copied, and keeps its UTF-8 bytes
  until rendering.
- **Size limit** (invariants 31–34): the limit applies to the compact JSON that `JSON.stringify`
  writes, measured in Cuis by `jsonSizeOf:`, which follows its rules (no spaces; `\"`, `\\`, `\b`
  `\t` `\n` `\f` `\r` as two bytes, other characters below U+0020 as six, everything else as its
  UTF-8 bytes, DEL included). Procedure: size with every text empty; above 64 KB →
  `text_too_large` with that size and the limit. Otherwise each text gets a prefix table of
  escaped sizes, and a binary search finds the largest common byte length L at which the total
  fits. Every selection is a text record of its own, the top-level one apart from the pane entry
  it repeats. A text longer than L is cut to its first L bytes (the Transcript to its last), moved back
  to a character boundary. Then `{text, truncated, size}` objects and the top-level `truncated`
  are filled in. Cutting by a common length, not largest-first, matches invariant 32.
- **Unreadable** (invariant 37): each window's context and texts are read under `on: Error`;
  on error the window keeps its layout fields, gains `unreadable: true` and loses the rest.

Tradeoffs:
- Messages are sent to windows, panes and tool models, including user-defined window classes.
  The UI process already runs their code on every redraw, so a snapshot adds no new way to hang
  it. The objects tools show are never sent messages.
- Truncation is done in Cuis, not in the bridge, so a snapshot is never sent whole when its texts
  are large (the Transcript keeps 1000 entries, and workspaces have no limit). The cost is a size
  function that must match `JSON.stringify`; the tests compare the two.

### Handler (`McpBridgeConnection`)

`handleGetUiState:` ignores params (invariant 1). If `McpBridgeUIState level` is `off`, it answers
`{level, levels, message}` at once, before `serveInUI:`, so neither `no_ui` nor `ui_busy` applies
(invariant 7). Otherwise it calls `serveInUI:`, whose block reads the level again and answers the
`off` result if it has become `off` (invariant 11), or builds the snapshot. `operationHandlers`
gains the entry; `descriptionForLogOf:` logs only the op name for it. `protocolVersion` becomes 5
and the package provides `1 4`; `Tests-MCP-Bridge.pck.st` requires `1 4`.

### Bridge

- `protocol.ts`: version 5; `GetUiStateParams`, `GetUiStateResult` and per-kind window types, with
  optional fields for the higher levels and `kind: string`, so unknown kinds and levels still parse.
  The operation joins the request union. No new error codes (invariant 41).
- `tools.ts`: one metadata entry, empty input schema, normal resend. The description says that
  `get_ui_state` reads windows, focus, selections and pane texts up to the level the user sets, by
  default `text`; that the assistant cannot change the level and should ask the user, who sets it from the World
  menu; that no level shows object values; that nothing is executed; and that `class`, `side`,
  `selector` can be passed to `get_method_source`. The bridge does no size check: Cuis enforces
  the limit on the exact JSON the tool returns.

### Documentation

- `mcp-bridge/PROTOCOL.md`, changed first: channel statement (15–22: the channel reads the UI up to
  the user's level and still changes only the Agent Workspace text), version 5 (55–58, 77, 86, 95,
  465), operation count 16 (121, 156–158), a `get_ui_state` section after `write_workspace`, the
  "When" lines of `text_too_large`, `ui_busy`, `no_ui` (494–521) and the concurrency note (558–561).
- `mcp-bridge/README.md`: intro (3–6), tool list (after 171), a "What the assistant sees" section
  next to "The shared workspace" with the levels and the World menu entry, line 196 (no other
  workspace is *written*), error notes (365–371). Root `README.md` (5–9). Repeat the existing note
  that an image saved with an older package needs the package reinstalled.
- `.claude/skills/run-cuis-mcp-bridge/driver.mjs:20` and `SKILL.md:120` (version 5);
  `.claude/skills/test-cuis-mcp-bridge/SKILL.md` (test counts).

## Implementation sequence

1. `mcp-bridge/PROTOCOL.md` — version 5, `get_ui_state` operation, levels, result fields, size rules, revised safety statement
2. `mcp-bridge/image/MCP-Bridge.pck.st`, `mcp-bridge/image/Tests-MCP-Bridge.pck.st` — `McpBridgeUIState`: levels, level and default, chooser menu and World menu entry, id registries
3. `mcp-bridge/image/MCP-Bridge.pck.st`, `mcp-bridge/image/Tests-MCP-Bridge.pck.st` — `McpBridgeUISnapshot` at `layout`: windows, kinds, ids, collapsed, active window, focus and pane names
4. `mcp-bridge/image/MCP-Bridge.pck.st`, `mcp-bridge/image/Tests-MCP-Bridge.pck.st` — `context`: selection, Browser, Debugger frames and ids, Inspector, mirror-safe class names, unreadable windows
5. `mcp-bridge/image/MCP-Bridge.pck.st`, `mcp-bridge/image/Tests-MCP-Bridge.pck.st` — `text`: pane texts, Transcript, text form, JSON size, common-length truncation, `text_too_large`
6. `mcp-bridge/image/MCP-Bridge.pck.st`, `mcp-bridge/image/Tests-MCP-Bridge.pck.st` — `handleGetUiState:`, early `off`, level re-read in the UI block, logging, protocol version 5, package versions
7. `mcp-bridge/server/src/protocol.ts`, `mcp-bridge/server/src/tools.ts` and their tests — version 5, result types, `get_ui_state` tool and description
8. `README.md`, `mcp-bridge/README.md`, `.claude/skills/run-cuis-mcp-bridge/`, `.claude/skills/test-cuis-mcp-bridge/` — documentation, driver version, test counts
9. Visible-image checks with `cuisctl` on an instance named `ui-state-test` — no file output; steps listed below

## Testing and validation

**SUnit** (`tools/run-headless-tests.sh mcp-bridge/image/run-tests.st 90`), in `McpBridgeTests` as
for the shared workspace. Tests open their own windows in the headless world and look only at
those, by id; `tearDown` closes them, terminates debugged processes and resets `chosenLevel`. Queued
blocks run only when a test calls `UISupervisor ui runDeferredUIMessages`. Debuggers come from
`Debugger openDebugging:label:`, notifiers from `PreDebugWindow open:label:message:`.

- Invariants 1, 13 — params `level`, `windows` and junk change nothing; no handler or
  `operationHandlers` entry sets the level; a write of `McpBridgeUIState chooseLevel: 'text'` to the
  Agent Workspace leaves it unchanged.
- Invariants 2, 3 — two snapshots with no change between them are equal; a deferred message queued
  before the request runs before or after the snapshot, never during it.
- Invariant 4 — a fixture with a collapsed window, a focused pane with a selection, a scrolled pane,
  unaccepted edits, an inspector and a debugger: compare order, visibility, `TopWindow`, focus,
  selection indexes, scroller offsets, texts, undo position, `hasUnacceptedEdits`, which panes have
  an editor, `contextStack` size, `Transcript lastIndex`, and class and global counts, before and
  after a snapshot at `text`.
- Invariant 5 — `levels` order; a test subclass of `McpBridgeUIState` that adds `live` lists it last.
- Invariants 6, 7 — the exact key set at each level; `off` without pumping and with `hasVisibleUI`
  false answers at once with the message.
- Invariant 8 — `chosenLevel` nil gives `text`, and `live` in the subclass; a chosen level stays
  when `levels` grows; an unknown name gives the highest level.
- Invariants 9, 10 — level kept across `McpBridgeServer stop` and start and a new connection;
  save, restart and package reload in phase 9.
- Invariant 11 — queue at `text`, choose `layout` before pumping: a `layout` snapshot; choose
  `off`: the `off` result.
- Invariant 12 — the World menu entry's label and target; the chooser has one item per level,
  `<on>` only on the current one; its action sets the level.
- Invariants 14–18 — order after `activate`, collapse, a non-window morph and a dialog, the empty
  world, each kind with its window class (System Browser, hierarchy, senders, message names,
  protocol browser, code-file browser → Other), `agent_workspace` true only for the shared window,
  ids stable across snapshots and new for a reopened window, active window, focus and every pane
  name.
- Invariant 19 — selection in a focused workspace, none for a cursor, a focused list or a value
  pane; a selection kept after `releaseKeyboardFocusIf:` (the focus-follows-mouse leave); each
  pane's own selection with and without the focus; the fallback to the active window only, in
  pane order; `selection_from`; value panes give none without focus either.
- Invariants 20, 21 — each Browser field, class side, a method list, unaccepted edits; a selected
  class removed afterwards is still named, and `get_method_source` answers `not_found`.
- Invariants 22, 23 — DNU and `halt` errors; recursion past 100 frames; a block frame, a class-side
  method, a receiver of a subclass, a Do-it; ids kept after `send`, `doStep` and `restart`, new after the
  debugger is closed and reopened; the notifier.
- Invariants 24–26 — `object_class` and `selected_field` for a plain object, a Dictionary and
  indexed fields; Inspector window ids stable.
- Invariants 27–30 — panes per kind; unaccepted edits included; collapsed windows included; value
  panes absent; arrows with the assignment preference on and off; CR becomes LF.
- Invariants 31–34 — `jsonSizeOf:` against hand-computed sizes for quotes, backslashes, control
  characters, DEL and multi-byte text; snapshots at exactly 65,536 bytes and one over; several
  texts cut to one length while shorter ones stay whole; the Transcript keeps its end; a cut next to
  a 4-byte character; `text_too_large` when titles alone are too large.
- Invariants 35, 36 — a test class whose instances and class side override `printOn:`, `class`,
  `name` and `size` to fail and count calls, shown in an inspector and as a debugger receiver: the
  counter stays 0 and the snapshot is complete.
- Invariant 37 — a Browser window whose model is replaced by a stub that fails: `unreadable: true`,
  layout fields present, other windows complete.
- Invariants 38, 39 — `ui_busy` without pumping, and nothing happens when pumping later; `no_ui`
  without the override.
- Invariants 42–44 — existing tests pass; class and global counts unchanged.

**Vitest** (`npm test --prefix mcp-bridge/server`), with the existing fake TCP server

- Invariants 1, 40, 41 — the tool sends `get_ui_state`, is resent after a dropped connection, and
  formats `ui_busy`, `no_ui` and `text_too_large` as `<code>: <message>`.
- Invariant 31 — a fake reply whose compact result is 65,536 bytes is returned byte for byte, so
  the bridge adds nothing.
- Invariant 45 — version 5 in the handshake; a mismatch gives `protocol_mismatch` for the new tool.
- Invariants 13, 46 — the description contains the required statements; the tool list has
  `get_ui_state`. The documents are checked by review.

**Visible-image checks** (phase 9), with `cuisctl start ui-state-test --bridge` and the
`run-cuis-mcp-bridge` driver

- Success criteria from `initiative.md`: several windows, a Browser on a method then
  `get_method_source` with its fields, a debugger from a real error, another workspace with unsaved
  edits, and each lower level.
- Invariants 9, 12 — choose `context` from the World menu, check the label, reinstall the package,
  save, restart: still `context`.
- Invariant 31 — the driver measures the tool result of a snapshot with a large workspace and the
  Transcript: at most 65,536 bytes, and equal to what Cuis computed.
- Invariant 38 — a long Do-it gives `ui_busy`.

Invariant 2's "not notified" needs no code: nothing pushes to the client.

## Risks and mitigations

- **Cuis internals.** Many reads use instance variable names of Cuis tools, which a later Cuis may
  change. They are confined to `McpBridgeUISnapshot`, and every one has a test.
- **The client's 5 s timeout.** Once the UI block runs, the waiter waits for it. A snapshot with many
  large panes converts all their text before cutting it. Phase 5 times a snapshot with ten 1 MB
  workspaces; if it takes over 1 s, measure sizes first and convert only the bytes that will be kept.
- **The size function can drift from `JSON.stringify`.** The phase 9 measurement compares them on a
  real reply. A Cuis string holding a lone surrogate encodes to invalid UTF-8 and comes back as
  U+FFFD (3 bytes); `jsonSizeOf:` counts it that way.
- **Frame ids depend on contexts staying the same object** while the debugger steps or restarts.
  The ids-kept tests cover `send`, `doStep` and `restart`.
- **Images saved with the old package** keep protocol 4 until the package is reinstalled
  (`cuisctl` installs it only when `McpBridgeServer` is absent). Every call then fails with
  `protocol_mismatch`, as invariant 45 requires. The READMEs say how to reinstall.

## Follow-ups

- `ui-inspection` needs a lookup from a frame id to its context and from a window id to its
  inspector. The registries can answer it by scanning the open debuggers and inspectors, so that
  the bridge never keeps a context alive.
- The text form is still a private method of `McpBridgeSharedWorkspace`; move it to a shared place if
  a third user appears.
