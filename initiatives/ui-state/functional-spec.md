# ui-state — Functional Spec

## Summary

One read-only MCP tool, `get_ui_state`, answers a snapshot of the running Cuis image's user
interface: its windows, focus, what each tool points at and the text in its panes, up to a
visibility level that only the user sets from inside the image. Consumers: the AI assistant (MCP
tool caller), which combines the snapshot with the existing reflection tools, and the user working
in the image, who owns the level.

Terms: a **window** is a `SystemWindow` in the World, collapsed or not. A **snapshot** is one
`get_ui_state` result. The **level** is the image's single visibility setting. A **text** is a
string the snapshot copies from the screen: a pane's text or the text selected in a pane.

## Design

Design: none provided. The level is set through a standard World menu entry.

## Behavior

### The tool

1. `get_ui_state()` takes no parameters. Arguments it is given are ignored. None of them can
   change the level, choose windows or ask for more than the level allows.
2. A snapshot is taken only when the tool is called. Nothing is pushed to the assistant, recorded
   or kept between calls. The assistant is not notified when the UI changes.
3. A snapshot shows one moment. No window opens, closes or changes partway through it.
4. Taking a snapshot changes nothing the user can see or that the image's code can observe. That
   covers windows, their order, collapse state, focus, selections, scroll positions, text, undo
   history, unaccepted edits, a debugger's loaded stack, the Transcript and every class, method,
   global or file. The user gets no indication that a snapshot was taken.
5. Every snapshot has `level` (the level in effect when it was taken) and `levels`, the names of
   all levels the image knows, in order from lowest to highest. Today that is
   `["off", "layout", "context", "text"]`.

### Levels

6. Levels form an ordered scale. Each includes everything in the levels below it. At a level, the
   fields that belong to a higher level are absent from the snapshot, not `null`. Below, every
   field is marked with the lowest level that includes it.
7. At `off`, the snapshot has only `level`, `levels` and `message`. The message says that the user
   has turned UI sharing off, that `layout` is the lowest level that shows windows, and that only
   the user can change the level, from the World menu. This answer is given at once, even when the
   UI is busy or the image is headless.
8. A fresh install of the package, and an image where the user has never chosen a level, is at the
   highest level the package defines. Today that is `text`. A later package that adds a higher
   level (`live`, from `ui-inspection`) raises such an image to that level. A level the user chose
   is kept, including through package updates that add levels.
9. The level survives an image save and restart, and reloading or updating the package.
10. The level applies to every call, from every session, with no per-call approval. There is one
    global level and no per-window hiding.
11. A change of level applies from the next snapshot taken. A call that is still waiting for the UI
    when the user changes the level uses the new level.

### Who sets the level

12. The World menu has an entry whose label shows the current level, for example
    "Agent visibility: text". Choosing it offers every level, with a one-line description of what
    each adds and the current one marked. Choosing a level applies it at once.
13. Only the user can change the level, by acting in the image. No wire operation or tool sets,
    raises or lowers it. Text the assistant writes to the Agent Workspace changes nothing unless
    the user evaluates it. The tool description says that the assistant cannot change the level
    and should ask the user when a question needs a higher one.

### `layout`

14. `windows` lists every window in the World, front to back. Collapsed windows are kept in their
    place in that order. Morphs that are not windows (menus, balloons, halos, flaps, dialogs that
    are not windows) are not listed. A World with no window gives `windows: []`.
15. Each window has:
    - `id`: an opaque string. It stays the same in every snapshot while the window is open, from
      any session. It is never given to another window while the image runs. It may change after
      the image is restarted.
    - `title`: the title bar label, exactly as shown. It may mention a class, method or error,
      because the window is named that way on screen. The structured fields of higher levels stay
      absent.
    - `kind`: `"Browser"`, `"Debugger"`, `"Inspector"`, `"Workspace"`, `"Transcript"` or
      `"Other"`. Later versions may add kinds. A consumer treats a kind it does not know as
      `"Other"`.
    - `window_class`: the name of the window's Cuis class, such as `"BrowserWindow"`.
    - `collapsed`: boolean.
16. Kinds:
    - `Browser`: the System Browser, hierarchy browsers and method lists such as senders,
      implementors, message names and protocol browsers.
    - `Debugger`: the full debugger, and the notifier shown before it opens. A Debugger window
      also has `notifier` (boolean).
    - `Inspector`: inspector windows.
    - `Workspace`: every workspace, including the Agent Workspace. A Workspace window also has
      `agent_workspace` (boolean), which is `true` only for the window `read_workspace` reads.
    - `Transcript`: Transcript windows.
    - `Other`: every other window, including the user's own window classes.
17. `active_window` is the `id` of the window whose title bar is active, or `null`.
18. `focus` is `{"window": id, "pane": name}` for the window holding the keyboard focus, or `null`
    when the focus is not in a listed window. `pane` names the focused pane, or is `null` when the
    focus is on something without a name. Pane names are fixed per kind:
    - Browser: `categories`, `classes`, `protocols`, `methods`, `code`.
    - Debugger: `stack`, `code`, `receiver_fields`, `receiver_value`, `context_fields`,
      `context_value`.
    - Inspector: `fields`, `value`, `code`.
    - Workspace and Transcript: `text`.
    - Other: text panes are `text`, `text2`, `text3`… in reading order (top to bottom, then left to
      right). Other focused panes give `null`.

### `context`

19. Selections (revised by "fix: selection without focus" in `decisions.md`). A text pane keeps
    its selection when it loses the keyboard focus, and in Cuis's default *focus follows mouse*
    it loses it as soon as the pointer leaves the pane, for example to go to the terminal.
    - Every text pane listed in `panes` (invariant 27) has `selection`: the text selected in it,
      whether or not it has the focus, as a text object (invariant 33), or `null` when nothing is
      selected. A bare cursor is not a selection.
    - The top-level `selection`, when `focus` is not `null`, is the focused pane's selection. It
      is `null` when the focused pane is not a text pane, is a `value` pane, or has nothing
      selected; no other pane is used then.
    - When `focus` is `null`, it is the selection of the first pane of the active window
      (invariant 17), in `panes` order, that has one. It is `null` when there is no active window
      or none of its panes has a selection. Other windows are never used for it.
    - `selection_from` is `{"window": id, "pane": name}` for the pane the top-level selection comes
      from, with `pane` as `focus` names it (it may be `null` for a focused pane without a name),
      or `null` when `selection` is `null`.
20. A Browser window has `category`, `class`, `side` (`"instance"` or `"class"`), `protocol` and
    `selector`. Each is the item selected in the tool, as it lists it, or `null` when nothing is
    selected or the tool has no such list. `class` is the plain class name, also on the class side.
    A method list gives `class`, `side` and `selector` for its selected method. Every Browser
    window also has `unaccepted_edits` (boolean), for its code pane.
21. A Browser's `class`, `side` and `selector` can be passed unchanged to `get_method_source`. They
    are reported as the tool holds them, even if that class or method has since been removed. In
    that case `get_method_source` answers `not_found`.
22. A Debugger window has:
    - `error`: the description the debugger shows for why it opened, for example
      `"MessageNotUnderstood: UndefinedObject>>foo"` or `"Halt"`, or `null` if it shows none.
    - `frames`: the stack as the debugger lists it, top (most recent) first, with at most 100
      frames.
    - `more_frames`: `true` when the process has frames beyond those listed.
    - `selected_frame`: the `index` of the frame the user selected, or `null`.
    - `unaccepted_edits`: boolean, for the code pane. Always `false` for a notifier.
23. Each frame has:
    - `index`: 1 for the top frame.
    - `id`: an opaque string, unique in the image. It stays the same while that frame remains on
      that debugger's stack, including when the user steps and frames above it change. It is never
      reused.
    - `method`: `Class>>selector`, where `Class` is the class that defines the method, with
      ` class` added on the class side (`Object class>>new`).
    - `class`, `side`, `selector`: the same method, in the form `get_method_source` takes.
    - `receiver_class`: the name of the receiver's class, which can be a subclass of `class`.
    - `block`: `true` when the frame runs a block inside that method.
    A frame of an evaluated expression appears as its Do-it method, for example
    `UndefinedObject>>DoIt`, which `get_method_source` does not find.
24. An Inspector window has `object_class`, the name of the inspected object's class, and
    `selected_field`, the name of the selected field as the inspector lists it (for example
    `"self"`, `"all inst vars"`, an instance variable name or an index), or `null`.
25. Workspace, Transcript and Other windows have no context fields beyond `panes` (invariant 27).
26. Frame `id`s and Inspector window `id`s are the references a later initiative (`ui-inspection`)
    accepts to name a frame or an inspector. A reference to a frame or window that is gone can then
    be answered with an error, never with a different frame or window.

### `text`

27. From `context`, each window has `panes`, a list of its text panes in the order invariant 18
    names them, each with `pane` (its name) and `selection` (invariant 19). From `text`, each also
    has the text fields of invariant 33 for the pane's text. The Transcript's pane has no
    selection (`null`). Panes:
    - Browser and Debugger: `code`, the source or definition shown, including unaccepted edits. A
      notifier has none.
    - Inspector: `code`, the pane where the user types expressions.
    - Workspace: `text`. Transcript: `text`, its current contents.
    - Other: every text pane, except as in invariant 29.
28. Text is what the pane displays at that moment: the whole text, not only the visible part,
    including edits not saved or accepted and output already printed into it. Collapsed and covered
    windows are included. The Agent Workspace's text is included like any workspace's.
29. Panes that show the value of an inspected object (the Inspector's `value` pane and the
    debugger's `receiver_value` and `context_value`) never contribute text at any level. Neither do
    field or variable lists, or any print string of an object.
30. Texts are plain source in the form Cuis saves a workspace to a file. The editor's arrows come
    back as `:=` and `^`, fonts and colors are dropped, and lines end in `\n`.

### Size limit

31. The whole snapshot, as the JSON the tool returns, is at most 64 KB (65,536 bytes) of UTF-8.
    Exactly 64 KB is allowed.
32. When it would be larger, only texts are shortened. They are cut to one common maximum length,
    the largest that lets the snapshot fit, so texts already within it stay whole. A cut keeps the
    beginning of the text, except for the Transcript, which keeps its end. A cut never splits a
    character. Selections are texts like the others; the top-level `selection` is counted apart
    from the pane selection it repeats. Layout and context fields are never cut.
33. Every text (each pane's text, each pane's `selection` and the top-level `selection`) is an object `{"text": string, "truncated": boolean,
    "size": integer}`, where `size` is the full text's length in UTF-8 bytes. The snapshot also has
    `truncated`, which is `true` if any text was cut.
34. If the snapshot would be larger than 64 KB with every text cut to empty, the call fails with
    `text_too_large`. The message gives that size and the limit.

### Not user code, not values

35. Building a snapshot runs none of the user's code. It never sends messages to inspected objects,
    debugger receivers, arguments or exceptions. It reads the tools' own state and what the panes
    display. An inspected object or receiver whose class overrides `printOn:`, `class`, `name` or
    `size`, and fails or never returns, does not change, delay or break the snapshot. Class names
    are the classes' real names.
36. No level returns live values: no debugger variables, no inspector field values, no print strings
    of objects. Every text comes from a pane, under invariant 29.
37. If one window's details cannot be read, it is still listed with its layout fields and
    `unreadable: true`, and its context and text fields are absent. The rest of the snapshot is
    unaffected.

### Waiting, errors and connectivity

38. Above `off`, the snapshot is taken in the image's UI process. If the UI cannot serve it within
    3 seconds (for example during a long Do-it), the call fails with `ui_busy`.
39. In an image with no visible UI, including one started headless, the call fails promptly with
    `no_ui` above `off`.
40. `unreachable`, `protocol_mismatch`, `session_busy` and `internal_error` behave as for the other
    tools that read the image, and a read is resent after a dropped connection as they are. No
    error ends the session.
41. Every error is reported as `<code>: <message>`. This tool adds no new error codes.

### Must not regress

42. Nothing sent over the wire is evaluated, compiled or filed in. The live-image channel still
    changes only the text of the Agent Workspace.
43. `read_workspace` and `write_workspace` behave exactly as before at every level, `off` included.
    The level does not govern them. They still cannot be given another window.
44. The existing tools keep their names, inputs, results and behavior.
45. The new operation raises the protocol version from 4 to 5. An older bridge or image package
    paired with a newer one fails every image-backed call with `protocol_mismatch`.
46. `PROTOCOL.md`, both READMEs and the tool descriptions no longer say that no other window is
    read. They state that:
    - `get_ui_state` reads windows, focus, selections and pane texts up to the level the user sets
      in the image, `text` by default.
    - The user can lower it or turn it off from the World menu, and the assistant cannot change it.
    - No level shows live object values.
    - Nothing sent over the wire is executed.
