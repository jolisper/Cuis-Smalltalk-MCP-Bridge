# Cuis MCP Bridge — Wire Protocol

This document is the single source of truth for the wire protocol between the two
components of the Cuis MCP Bridge:

- **Cuis-side** — `McpBridgeServer` / `McpBridgeConnection`, in `mcp-bridge/image/`.
- **Bridge process** — the Node/TypeScript process in `mcp-bridge/server/`
  (`src/protocol.ts`, `src/cuisClient.ts`).

Both sides implement against this document, not against each other's source. Whenever the
wire schema changes, this file is updated first, and both `PROTOCOL_VERSION` constants are
bumped together by convention (there is no shared types file across Smalltalk and
TypeScript, and no tooling enforces the bump — see "Protocol version" below).

The live-image wire channel defined here exposes read-only reflection, a read-only snapshot of
the user interface and one shared text window. `get_ui_state` reads the image's windows, focus,
selections and pane texts, up to the visibility level the user sets in the image (`text` by
default); the user can lower it or turn it off from the World menu, and no operation can change
it. No level shows live object values. The **only thing the channel can change in the image is
the text of the shared workspace** (the "Agent Workspace" window, see `write_workspace`), and
**nothing sent over the wire is ever executed**: no operation evaluates, compiles or files in
what it receives, and none can define, delete, or otherwise modify a class, method, global or
file. Text in the shared workspace runs only if the user evaluates it. This applies to the wire
channel only: the bridge process also has host-side tools that never use it, including
`run_smalltalk`, which evaluates code only in transient headless Cuis instances and never in or
from the live image.

## Transport

- **Mechanism**: a plain TCP socket.
- **Port**: `6789`, fixed and hardcoded on both sides. There is no discovery or negotiation
  mechanism — this is a single-developer, single-machine setup. The Cuis-side developer
  starts the server with `McpBridgeServer startOn: 6789`; the bridge's `cuisClient` connects
  to `6789` by default.
- **Bind address**: loopback only (`127.0.0.1`). The server is never reachable from outside
  the machine it runs on (invariant 15). This is not configurable.
- **Framing**: newline-delimited JSON (NDJSON). Every message — request or response — is
  exactly one JSON value, UTF-8 encoded, with no embedded literal newline, followed by a
  single `\n` byte. JSON string encoding already escapes `\n` and other control characters
  inside string values (e.g. multi-line method source in a `get_method_source` response), so
  this framing is unambiguous. A message may arrive in any number of TCP packets, and one
  packet may hold several messages: the receiver splits on `\n` only.
- **Encoding**: a request line that is not valid UTF-8 is answered with `invalid_request`. So is
  a line whose text would contain U+FEFF (byte order mark), raw or as a `\ufeff` escape,
  because Cuis would drop that character silently, or an unpaired surrogate, which is not
  valid Unicode. The connection stays usable after any of these.
- **Maximum request line**: 1 MiB (1,048,576 bytes). A longer unfinished line is answered with
  `invalid_request` and the connection is closed. The largest text an operation accepts
  (64 KB, see `write_workspace`) fits even with every byte JSON-escaped.
- **Cardinality**: exactly one active TCP connection per server at a time (invariant 20; see
  "Concurrency and session semantics" below).
- **Pattern**: strict request/response, not pipelined (invariant 19). The client sends one
  request line and then waits for the matching response line before sending the next
  request. The server processes one request to completion, writes exactly one response line,
  and only then reads the next request line.

## Protocol version

A single integer constant, starting at:

```
PROTOCOL_VERSION = 5
```

Both sides hold this constant (Cuis-side: a class-side constant on `McpBridgeServer` or a
dedicated `McpBridgeProtocol` class; bridge-side: `src/protocol.ts`). It increments by 1
whenever any part of this document's wire schema changes — a new operation, a changed
field, a changed error code — regardless of how small the change is. There is no separate
minor/patch scheme; any incompatible or compatible change alike bumps the integer, and the
handshake (below) treats any mismatch, in either direction, as incompatible.

## Handshake

Immediately after the TCP connection is accepted, and before either side sends or accepts
any tool request, the client and server exchange exactly one handshake request/response pair
(invariant 14).

**Handshake request** (bridge → Cuis, first line on the wire):

```json
{"op": "handshake", "params": {"protocol_version": 5}}
```

- `protocol_version` (integer, required): the `PROTOCOL_VERSION` the bridge process was
  built with.

**Handshake response, version match** (Cuis → bridge):

```json
{"ok": true, "result": {"protocol_version": 5}}
```

- `protocol_version` (integer): the `PROTOCOL_VERSION` the Cuis-side package was loaded
  with. Matches the request's value.

**Handshake response, version mismatch** (Cuis → bridge):

```json
{"ok": false, "error": {"code": "protocol_mismatch", "message": "protocol version mismatch: expected 5, got 4"}}
```

- The `message` names both versions: the one the bridge sent (expected, from the client's
  point of view) and the one the Cuis-side package actually has (actual).
- On a mismatch, the server does not accept any further requests on this connection — the
  connection is torn down. The bridge process fails every tool call for this connection
  attempt with `protocol_mismatch` (surfaced to Claude Code with both versions named) rather
  than sending requests the other side cannot understand.

**Decision (spec silent on exact shape):** the handshake reuses the same generic
request/response envelope as every other operation (see below), with reserved operation name
`handshake` and a single `protocol_version` field in both the request's `params` and the
success response's `result`. This keeps the framing code identical for the handshake and for
tool calls — there is no separate wire format for the handshake.

## Request/response envelope

Every message after the handshake follows the same two shapes.

**Request** (bridge → Cuis):

```json
{"op": "<operation_name>", "params": { ... }}
```

- `op` (string, required): one of the 16 operation names below (or `handshake`, handshake
  only).
- `params` (object, required, may be `{}`): the operation's parameters, as documented per
  operation below.

**Response, success** (Cuis → bridge):

```json
{"ok": true, "result": ...}
```

- `result` may be any JSON value the operation defines (array, object, string, or `null`).

**Response, error** (Cuis → bridge):

```json
{"ok": false, "error": {"code": "<error_code>", "message": "<human-readable text>"}}
```

- `code` (string, required): one of the ten error codes below — machine-readable, exact
  snake_case spelling (invariant 8/9/22).
- `message` (string, required): a human-readable description naming what went wrong.

**Decision (spec silent on exact field naming):** the top-level discriminator is a boolean
`ok` field rather than an `error`-is-present-or-absent convention, since `McpBridgeConnection`
described in the technical spec always "encodes the response with `Json`" from a single
Dictionary — a boolean discriminator is simplest to build in Smalltalk (`ok: true/false`)
and simplest to switch on in TypeScript.

Malformed JSON on a request line, or an `op` value the server does not recognize, is
answered with `invalid_request` (see below) and never crashes the connection loop
(invariants 9, 10).

## Operations

There are 16 operations. All but `get_ui_state`, `read_workspace` and `write_workspace` are
read-only reflection calls. `get_ui_state` and `read_workspace` read the user interface and change
nothing, and `write_workspace` changes only the text of the shared workspace. None accepts code
to compile or evaluate.

### `list_categories`

- **Params**: `{}` (none).
- **Success result**: array of category name strings, sorted alphabetically (invariant 2).

```json
{"op": "list_categories", "params": {}}
{"ok": true, "result": ["Collections-Sequenceable", "Kernel-Classes", "MCP-Bridge"]}
```

### `list_classes`

- **Params**:
  - `category` (string, required): the category name.
- **Success result**: array of class name strings belonging to `category`, sorted
  alphabetically. A category that exists but currently has zero classes returns `[]`, not an
  error (invariant 4).
- **Errors**: `not_found` if `category` does not exist in the image.

```json
{"op": "list_classes", "params": {"category": "MCP-Bridge"}}
{"ok": true, "result": ["McpBridgeConnection", "McpBridgeServer"]}
```

### `list_protocols`

- **Params**:
  - `class` (string, required): the class name.
- **Success result**: an object carrying instance-side and class-side protocol names
  separately (functional-spec item 17), each sorted alphabetically:

```json
{"op": "list_protocols", "params": {"class": "OrderedCollection"}}
{"ok": true, "result": {"instance": ["accessing", "adding", "removing"], "class": ["instance creation"]}}
```

- **Errors**: `not_found` if `class` does not exist.

**Decision (spec silent on exact shape):** the response is a single object with two keys,
`instance` and `class`, rather than two separate operations or a list of `{side, protocols}`
pairs — this is the most direct JSON encoding of "reported separately for the instance side
and the class side," and mirrors the `side` parameter used by `list_methods` and
`get_method_source` below.

### `list_methods`

- **Params**:
  - `class` (string, required): the class name.
  - `protocol` (string, required): the protocol name.
  - `side` (string, required): `"instance"` or `"class"`.
- **Success result**: array of method selector strings within `class` + `protocol` + `side`,
  sorted alphabetically. Empty if the protocol exists but has zero methods on that side —
  not an error (invariant 5).
- **Errors**: `not_found` if `class` does not exist, if `protocol` does not exist on the
  given `side`, or if `side` is neither `"instance"` nor `"class"` (an unrecognized `side`
  value is treated as "that side does not exist," not as `invalid_request`, since the field
  is present and well-formed — just not a valid enum member). `invalid_request` if `side` is
  missing or not a string.

```json
{"op": "list_methods", "params": {"class": "OrderedCollection", "protocol": "adding", "side": "instance"}}
{"ok": true, "result": ["add:", "addAll:", "addFirst:"]}
```

### `get_method_source`

- **Params**:
  - `class` (string, required): the class name.
  - `selector` (string, required): the method selector.
  - `side` (string, required): `"instance"` or `"class"`.
- **Success result**: a string containing the method's full source text (multi-line source
  is a single JSON string with embedded `\n` escapes; NDJSON framing is unaffected — see
  "Transport").
- **Errors**: `not_found` if `class` does not exist, or if `selector` is not implemented on
  the given `side` (invariant 7 — `instance` and `class` are independent namespaces; a
  selector defined only on one side is `not_found` on the other). `invalid_request` if
  `selector` is empty or `side` is missing/invalid.

```json
{"op": "get_method_source", "params": {"class": "OrderedCollection", "selector": "add:", "side": "instance"}}
{"ok": true, "result": "add: anObject\n\t\"Add anObject...\"\n\t...\n"}
```

### `get_class_definition`

- **Params**:
  - `class` (string, required): the class name.
- **Success result**: an object with:
  - `superclass` (string or `null`): the superclass name, `null` only for a class with no
    superclass (e.g. `Object`).
  - `instance_variable_names` (array of strings): may be `[]`.
  - `class_variable_names` (array of strings): may be `[]`.
  - `category` (string): the class's category name.
- **Errors**: `not_found` if `class` does not exist.

```json
{"op": "get_class_definition", "params": {"class": "OrderedCollection"}}
{"ok": true, "result": {"superclass": "SequenceableCollection", "instance_variable_names": ["firstIndex", "lastIndex"], "class_variable_names": [], "category": "Collections-Sequenceable"}}
```

**Decision (spec silent on exact field naming):** field names use `snake_case`
(`instance_variable_names`, `class_variable_names`) for consistency with the `op` and error
`code` naming convention used throughout this document, rather than Smalltalk-style
camelCase or a `superclass`-only-if-non-nil convention (superclass is always present, `null`
when there is none).

### `get_class_comment`

- **Params**:
  - `class` (string, required): the class name.
- **Success result**: the comment text as a string, or JSON `null` if the class exists but
  has no comment set (invariant 6 — explicitly distinct from a `not_found` error).
- **Errors**: `not_found` if `class` does not exist.

```json
{"op": "get_class_comment", "params": {"class": "OrderedCollection"}}
{"ok": true, "result": "I represent... "}
```

```json
{"op": "get_class_comment", "params": {"class": "SomeUncommentedClass"}}
{"ok": true, "result": null}
```

### `list_senders_of`

- **Params**:
  - `selector` (string, required): the message selector to find senders of.
- **Success result**: array of objects, each `{"class": string, "selector": string, "side": "instance"|"class"}`, one per method in the image whose compiled body references `selector`. Each row's own `selector` field names the *containing* method (the one doing the referencing), not the queried selector — these are generally different. Sorted by `class` alphabetically, then instance-side before class-side, then the row's own `selector` alphabetically. An empty array is a normal result, not an error.
- **Errors**: `invalid_request` if `selector` is missing, empty, or not a string. There is no `not_found` case — a selector with zero senders simply returns `[]`.

```json
{"op": "list_senders_of", "params": {"selector": "addLast:"}}
{"ok": true, "result": [{"class": "OrderedCollection", "selector": "add:", "side": "instance"}]}
```

### `list_implementors_of`

- **Params**:
  - `selector` (string, required): the message selector to find implementors of.
- **Success result**: array of objects, each `{"class": string, "selector": string, "side": "instance"|"class"}`, one per method in the image that implements `selector`. Every row's own `selector` field equals the queried `selector`. Same sort order as `list_senders_of`. An empty array is a normal result, not an error.
- **Errors**: `invalid_request` if `selector` is missing, empty, or not a string. No `not_found` case, same reasoning as `list_senders_of`.

```json
{"op": "list_implementors_of", "params": {"selector": "add:"}}
{"ok": true, "result": [{"class": "OrderedCollection", "selector": "add:", "side": "instance"}, {"class": "Set", "selector": "add:", "side": "instance"}]}
```

### `get_vm_version`

- **Params**: `{}` (none; any params are ignored, like `list_categories`).
- **Success result**: a JSON string, the running image's `Smalltalk vmVersion`, exactly as the VM reports it.
- **Errors**: none beyond the generic error envelope. Read-only.

```json
{"op": "get_vm_version", "params": {}}
{"ok": true, "result": "Open Smalltalk Cog[Spur] VM [CoInterpreterPrimitives VMMaker.oscog-eem.3738] 7.20260327.1636"}
```

### `get_platform_name`

- **Params**: `{}` (none; any params are ignored).
- **Success result**: a JSON string, `Smalltalk platformName` (e.g. `"Mac OS"`, `"unix"`).
- **Errors**: none beyond the generic error envelope. Read-only.

```json
{"op": "get_platform_name", "params": {}}
{"ok": true, "result": "Mac OS"}
```

### `get_platform_subtype`

- **Params**: `{}` (none; any params are ignored).
- **Success result**: a JSON string, `Smalltalk platformSubtype` (e.g. `"aarch64"`, `"x64"`).
- **Errors**: none beyond the generic error envelope. Read-only.

```json
{"op": "get_platform_subtype", "params": {}}
{"ok": true, "result": "aarch64"}
```

### `get_loaded_modules`

- **Params**: `{}` (none; any params are ignored).
- **Success result**: an object `{"builtin": [string], "loaded": [string]}`. `builtin` is `Smalltalk listBuiltinModules`; `loaded` is `Smalltalk listLoadedModules`. Each entry is the stamp exactly as the VM reports it (suffix such as `" (i)"` / `" (e)"` included), and the arrays are not sorted.
- **Errors**: none beyond the generic error envelope. Read-only.

```json
{"op": "get_loaded_modules", "params": {}}
{"ok": true, "result": {"builtin": ["B2DPlugin (i)", "FilePlugin (i)"], "loaded": ["SocketPlugin (e)"]}}
```

### `read_workspace`

Returns the state of the shared workspace: the one "Agent Workspace" window that
`write_workspace` opens. It is *open* while that window exists, even collapsed or behind other
windows. The window is identified by itself, not by its title.

- **Params**: `{}` (none; any params are ignored). There is no way to name another window.
- **Success result**: an object with:
  - `open` (boolean): whether the shared workspace is open. When `false`, the other three
    fields are `null`.
  - `text` (string or `null`): the whole text, including unsaved edits; `""` when open but
    empty.
  - `revision` (string or `null`): an opaque identifier of that text in that window. It stays the
    same while the text does, and is needed to replace the text.
  - `selection` (string or `null`): the text the user has selected, `null` when nothing is.
- `text` and `selection` are plain source in the form Cuis saves a workspace to a file: the
  editor's arrow characters come back as `:=` and `^`. Lines end in `\n`.
- **Errors**: `text_too_large` if the text exceeds 64 KB; `ui_busy`; `no_ui`. Reading never
  opens the window or changes anything.

```json
{"op": "read_workspace", "params": {}}
{"ok": true, "result": {"open": true, "text": "x := 3 + 4", "revision": "5c1e0f-2a94b7", "selection": null}}
```

```json
{"op": "read_workspace", "params": {}}
{"ok": true, "result": {"open": false, "text": null, "revision": null, "selection": null}}
```

### `write_workspace`

- **Params**:
  - `text` (string, required): the text to write. CRLF and CR are stored as `\n`. It is never
    evaluated.
  - `mode` (string, optional): `"append"` (default) or `"replace"`.
  - `revision` (string, optional): for `replace` only, the revision of the text to be replaced.
- **Append** adds `text` at the end, first inserting one newline if the existing text is not
  empty and does not end with one. It needs no revision.
- **Replace** substitutes the whole text, which may be `""`. If the shared workspace is open,
  `revision` must match its current text; if it is not open, `revision` must be omitted.
- When the shared workspace is not open, a successful write opens it.
- **Success result**: an object with:
  - `created` (boolean): whether this write opened the window.
  - `revision` (string or `null`): the revision of the resulting text, after a `replace` or a
    write that opened the window. `null` after an append to an open workspace, whose text may
    contain edits the client has not seen.
- **Size limit**: the resulting text, in the form `read_workspace` returns it, may take at most
  65,536 bytes of UTF-8.
- **Errors**: `invalid_request` if `text` is missing or not a string, `text` is empty on append,
  `mode` is anything else, `revision` is present but not a string (`null` included), or
  `revision` is sent with append; `stale_revision`; `text_too_large`; `ui_busy`; `no_ui`. On any
  of these the write was not applied and will not be applied later.
- **Never resent**: the client sends a write at most once. If the connection drops or times out
  after sending, it reports `unreachable` and says the outcome is unknown.

```json
{"op": "write_workspace", "params": {"text": "Transcript show: 'hi'", "mode": "append"}}
{"ok": true, "result": {"created": false, "revision": null}}
```

```json
{"op": "write_workspace", "params": {"text": "x := 5", "mode": "replace", "revision": "5c1e0f-2a94b7"}}
{"ok": true, "result": {"created": false, "revision": "5c1e0f-81d03c"}}
```

### `get_ui_state`

Returns a snapshot of the image's user interface at one moment: its windows (`SystemWindow`s in
the World), focus, what each tool points at and the text in its panes, up to the **visibility
level** the user has set in the image. The snapshot is taken only when this operation is called,
in the UI process, and taking it changes nothing in the image. Nothing is pushed or recorded
between calls.

- **Params**: `{}`. Any params are ignored; none can change the level, choose windows or ask for
  more than the level allows.
- **Levels**: an ordered scale, lowest first, each including everything below it. Today
  `["off", "layout", "context", "text"]`; a later version may append higher levels (`live`). An
  image where the user never chose a level is at the highest level its package defines (`text`
  today). Only the user changes the level, from the World menu entry "Agent visibility: <level>";
  no operation sets it. It survives saving the image and reloading the package.
- **Success result** at `off`: only `level`, `levels` and `message`, which says that the user
  turned UI sharing off, that `layout` is the lowest level that shows windows and that only the
  user can change the level, from the World menu. This answer is given at once, even when the UI
  is busy or the image is headless.
- **Success result** above `off`, an object with the fields below. Each field is marked with the
  lowest level that includes it; at a lower level it is **absent, not `null`**.
  - `level` (string), `levels` (array of strings): every snapshot.
  - `windows` (array, `layout`): every window front to back, collapsed ones in their place. Menus,
    halos and other morphs that are not windows are not listed.
  - `active_window` (string or `null`, `layout`): the `id` of the window whose title bar is active.
  - `focus` (`layout`): `{"window": id, "pane": name or null}` for the window holding the keyboard
    focus, or `null` when the focus is not in a listed window.
  - `selection` (text object or `null`, `context`): when `focus` is not `null`, the text selected
    in the focused pane, `null` when that pane is not a text pane, is a `value` pane, or has
    nothing selected (a bare cursor). When `focus` is `null` (with Cuis's default
    `focusFollowsMouse`, the focus is released as soon as the pointer leaves a pane, while the
    pane keeps its selection), the selection of the first pane of the active window, in `panes`
    order, that has one; `null` when there is no active window or none of its panes has one.
    Other windows are never used for it.
  - `selection_from` (`context`): `{"window": id, "pane": name or null}`, where `selection` comes
    from, or `null` when `selection` is `null`.
  - `truncated` (boolean, `context`): whether any text was cut to fit the size limit.
- **Window fields**:
  - `layout`: `id` (opaque string, stable while the window is open, never reused while the image
    runs), `title` (exactly as shown), `kind` (`"Browser"`, `"Debugger"`, `"Inspector"`,
    `"Workspace"`, `"Transcript"` or `"Other"`; treat an unknown kind as `"Other"`),
    `window_class` (Cuis class name) and `collapsed` (boolean). A Debugger window also has
    `notifier` (boolean); a Workspace window has `agent_workspace` (boolean, `true` only for the
    window `read_workspace` reads).
  - `context`, Browser (System Browser, hierarchy browsers and method lists): `category`, `class`,
    `side` (`"instance"` or `"class"`), `protocol`, `selector`, each the selected item or `null`,
    and `unaccepted_edits` (boolean). `class`, `side` and `selector` can be passed to
    `get_method_source` unchanged.
  - `context`, Debugger: `error` (the reason the debugger shows, or `null`), `frames` (top first,
    at most 100), `more_frames` (boolean), `selected_frame` (frame `index` or `null`) and
    `unaccepted_edits` (boolean, `false` for a notifier). Each frame has `index` (1 for the top),
    `id` (opaque, stable while the frame stays on that debugger's stack, never reused), `method`
    (`DefiningClass>>selector`, with ` class` on the class side), `class`, `side`, `selector` (as
    `get_method_source` takes them), `receiver_class` and `block` (boolean).
  - `context`, Inspector: `object_class` (the inspected object's class name) and `selected_field`
    (the selected field as the inspector lists it, or `null`).
  - `context`, every kind: `panes`, an array of the window's text panes, each
    `{"pane": name, "selection": text object or null}`: the text selected in that pane, whether
    or not it has the focus (always `null` for the Transcript, which has no selection). Browser
    and Debugger: `code` (none for a notifier); Inspector: `code` (the expression pane); Workspace
    and Transcript: `text`; Other: `text`, `text2`… in reading order. Value panes are never listed.
  - `text`: each entry of `panes` also has the pane's `text`, `truncated` and `size`:
    `{"pane": name, "selection": ..., "text": ..., "truncated": ..., "size": ...}`.
  - `unreadable: true` replaces the `context` and `text` fields of a window whose details could
    not be read.
- **Pane names** (`focus.pane`): Browser `categories`, `classes`, `protocols`, `methods`, `code`;
  Debugger `stack`, `code`, `receiver_fields`, `receiver_value`, `context_fields`,
  `context_value`; Inspector `fields`, `value`, `code`; Workspace and Transcript `text`; Other
  `text`, `text2`… Any other focused pane gives `null`.
- **Texts**: each text (a pane's text, a pane's `selection` or the top-level `selection`) is `{"text": string, "truncated": boolean,
  "size": integer}`, `size` being the full text's length in UTF-8 bytes. Texts are plain source in
  the form Cuis saves a workspace to a file (`:=` and `^`, lines ending in `\n`), including
  unaccepted edits, and come only from panes. Inspector `value` panes, debugger `receiver_value`
  and `context_value` panes, field lists and print strings of objects are never read: no level
  returns live object values.
- **Size limit**: the result, as the compact JSON the bridge returns (`JSON.stringify`), is at most
  65,536 bytes of UTF-8. When it would be larger, only texts are cut, to one common maximum
  length in bytes, the largest that fits, never splitting a character. A cut keeps the beginning
  of a text, except the Transcript's, which keeps its end. Selections are texts, cut like the
  others; the top-level `selection` counts separately from the pane selection it repeats. Layout
  and context fields are never cut.
- **Errors**: `text_too_large` when the snapshot would exceed the limit with every text empty;
  `ui_busy`; `no_ui`. Neither of the last two applies at `off`.

```json
{"op": "get_ui_state", "params": {}}
{"ok": true, "result": {"level": "text", "levels": ["off", "layout", "context", "text"], "windows": [{"id": "w12", "title": "System Browser: OrderedCollection", "kind": "Browser", "window_class": "BrowserWindow", "collapsed": false, "category": "Collections-Sequenceable", "class": "OrderedCollection", "side": "instance", "protocol": "adding", "selector": "add:", "unaccepted_edits": false, "panes": [{"pane": "code", "selection": {"text": "addLast:", "truncated": false, "size": 8}, "text": "add: newObject\n\t^ self addLast: newObject", "truncated": false, "size": 41}]}], "active_window": "w12", "focus": null, "selection": {"text": "addLast:", "truncated": false, "size": 8}, "selection_from": {"window": "w12", "pane": "code"}, "truncated": false}}
```

```json
{"op": "get_ui_state", "params": {}}
{"ok": true, "result": {"level": "off", "levels": ["off", "layout", "context", "text"], "message": "..."}}
```

## Error codes

Exactly ten codes, `snake_case`, spelled exactly as follows. Every error response uses the
generic error envelope (`{"ok": false, "error": {"code": ..., "message": ...}}`) shown above.

### `not_found`

- **When**: the requested category, class, protocol, method selector, or class+selector+side
  combination does not exist in the image (invariants 8, satisfies the "clean failure, no
  hang, no unstructured exception" requirement). Emitted by the Cuis side.
- **Example**:
  ```json
  {"ok": false, "error": {"code": "not_found", "message": "class not found: 'FooBarBaz'"}}
  ```

### `invalid_request`

- **When**: a request has a missing or malformed required argument (e.g. empty class name,
  missing `params` field, `op` naming an unrecognized operation, malformed JSON on the
  request line) — the Cuis side never attempts to reach the image for this request
  (invariant 9). Also used for malformed JSON that cannot be parsed into a request at all, and
  for an unrecognized `op` value (invariant 10 — never crashes the connection loop).
- **Example**:
  ```json
  {"ok": false, "error": {"code": "invalid_request", "message": "missing required parameter: 'category'"}}
  ```

### `internal_error`

- **When**: an unexpected failure occurs while performing a reflection operation on the Cuis
  side — a genuine bug or unforeseen condition, not a "doesn't exist" case. `McpBridgeConnection`
  catches any unhandled `Error` signaled while dispatching an operation and converts it to
  this code rather than letting it propagate, crash the connection, or crash the image
  (invariant 22).
- **Example**:
  ```json
  {"ok": false, "error": {"code": "internal_error", "message": "unexpected error reflecting on 'OrderedCollection': doesNotUnderstand: #fooBarBaz"}}
  ```

### `protocol_mismatch`

- **When**: during the handshake (invariant 14), the bridge's `PROTOCOL_VERSION` does not
  match the Cuis-side package's `PROTOCOL_VERSION`. Emitted by the Cuis side as the handshake
  response; also synthesized locally by the bridge process (`cuisClient`) if it detects the
  mismatch itself before sending any further request. Always names both versions.
- **Example**:
  ```json
  {"ok": false, "error": {"code": "protocol_mismatch", "message": "protocol version mismatch: expected 5, got 4"}}
  ```

### `session_busy`

- **When**: a second TCP connection attempt arrives at the Cuis-side server while one
  connection is already active (invariant 20). The server writes a single `session_busy`
  error message to the new socket — with no handshake exchanged first, since a session slot
  isn't available to negotiate on — and closes it immediately. It never creates a second
  `McpBridgeConnection` and never disturbs the existing session.
- **Example**:
  ```json
  {"ok": false, "error": {"code": "session_busy", "message": "a session is already active; only one connection is allowed at a time"}}
  ```
- **Decision (spec silent on framing for this one case):** because no handshake has
  occurred on the rejected connection, this is the one message the server may send before a
  version has been negotiated. It is still framed as one NDJSON line using the standard
  error envelope, so the bridge's parser needs no special case.

### `stale_revision`

- **When**: a `write_workspace` replace names a revision that is not the current one, names none
  while the shared workspace is open, or names one while it is not open. Nothing was changed.
  The client should call `read_workspace` again.
- **Example**:
  ```json
  {"ok": false, "error": {"code": "stale_revision", "message": "the shared workspace changed since that revision was read; call read_workspace again"}}
  ```

### `text_too_large`

- **When**: the shared workspace holds, or a write would leave it holding, more than 64 KB. The
  message gives the actual size and the limit; workspace text is never truncated. Also when a
  `get_ui_state` snapshot would exceed 64 KB even with every text cut to empty. The bridge process
  also answers this itself when the `text` it is asked to write is over the limit on its own.
- **Example**:
  ```json
  {"ok": false, "error": {"code": "text_too_large", "message": "text is 65537 bytes; the limit is 65536 bytes"}}
  ```

### `ui_busy`

- **When**: the image's user interface could not serve a workspace request or a `get_ui_state`
  snapshot above `off` within 3 seconds,
  for example because a dialog is open or a long Do-it is running. The request was cancelled.
- **Example**:
  ```json
  {"ok": false, "error": {"code": "ui_busy", "message": "the Cuis user interface did not respond within 3 seconds; nothing was done"}}
  ```

### `no_ui`

- **When**: a workspace operation, or `get_ui_state` above `off`, reaches an image with no visible
  user interface, for example one started headless.
- **Example**:
  ```json
  {"ok": false, "error": {"code": "no_ui", "message": "this image has no visible user interface"}}
  ```

### `unreachable`

- **When**: emitted by the **bridge process only** (never by the Cuis side, which by
  definition cannot answer if it is unreachable) — the Cuis-side socket server cannot be
  reached at all: server not started, image not running, port closed (invariant 12), a
  connect or per-request timeout elapses, or a reconnect attempt after a mid-session
  disconnect also fails (invariant 13). Surfaced to Claude Code as the MCP tool error result
  for every tool call made in this state, never as an indefinite hang. After a per-request
  timeout the bridge closes the connection, so a late reply cannot be taken for the answer to
  the next request. A reply that is not valid JSON is handled the same way. For
  `write_workspace`, once the request was sent, the message says that the write may or may not
  have been applied, and the bridge does not resend it.
- **Example** (constructed by `src/tools.ts`, not received over the wire):
  ```json
  {"ok": false, "error": {"code": "unreachable", "message": "could not connect to Cuis-side server at 127.0.0.1:6789: connection refused"}}
  ```

## Concurrency and session semantics

(Informational — see functional-spec invariants 19-23 for the authoritative behavioral
requirements; this section only restates how they map onto the wire protocol above.)

- **Single active connection**: the server accepts at most one `McpBridgeConnection` at a
  time. A second concurrent connection attempt is rejected with `session_busy` and closed
  (invariant 20).
- **Request/response, not pipelined**: within one connection, the client sends one request
  line and waits for its response line before sending the next (invariant 19). There is no
  request ID or correlation field in the envelope, because there is never more than one
  request in flight per connection — the response order is always the request order.
- **Inactivity timeout**: if the active connection goes silent (no requests) past a
  server-side inactivity timeout, the server treats the session as dead, frees the slot, and
  a subsequent connection attempt succeeds instead of getting `session_busy` indefinitely
  (invariant 21). A clean disconnect (TCP close) frees the session immediately, without
  waiting for the timeout. The exact timeout duration is a Cuis-side implementation detail,
  not part of this wire protocol, and is not itself communicated over the wire.
- **No cancellation**: once a request is sent, the client cannot cancel it; there is no cancel
  message in this protocol. Reflection operations are expected to complete quickly
  (invariant 23). The two workspace operations and `get_ui_state` wait for the user interface for
  at most 3 seconds, below the bridge's 5-second request timeout, and the server then cancels them
  itself and answers `ui_busy`.
- **Outlives the session**: the shared workspace belongs to the image. It stays, with its text,
  when a connection ends or the server stops.
