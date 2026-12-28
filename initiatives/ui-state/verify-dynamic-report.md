# Dynamic verify report — ui-state
Date: 2026-12-27

Run against a visible image (cuisctl instance `ui-state-test`, port 6789) through a fresh build of the current server
source in the scratchpad and a real MCP client over stdio, plus headless images on 6790 (run recipe) and 6789 (old package).
The image side was scripted from Smalltalk through a test-only driver installed in the test instance only. All
dependencies were local. Pointer, keyboard and menu input was simulated by script, not done with a real pointer or keyboard.

Invariant 1 — `get_ui_state()` takes no parameters. Arguments it is given are ignored. None of them can
  Dynamic: pass — args {"level":"off","windows":["w1"]} gave the same text snapshot as {}

Invariant 2 — A snapshot is taken only when the tool is called. Nothing is pushed to the assistant, recorded
  Dynamic: skip — no runtime surface to exercise (nothing is pushed; observed only that no message arrives between calls)

Invariant 3 — A snapshot shows one moment. No window opens, closes or changes partway through it.
  Dynamic: pass — consecutive snapshots with no change were byte-identical; each is built in one UI-process block

Invariant 4 — Taking a snapshot changes nothing the user can see or that the image's code can observe. That
  Dynamic: pass — an image fingerprint (window order, visibility, positions, top window, focus, text hashes, undo positions, editors, selections, scroll offsets, list rows, debugger stacks, Transcript index, class and global counts) was the same before and after snapshots at every level

Invariant 5 — Every snapshot has `level` (the level in effect when it was taken) and `levels`, the names of
  Dynamic: pass — every result had level and levels ["off","layout","context","text"]

Invariant 6 — Levels form an ordered scale. Each includes everything in the levels below it. At a level, the
  Dynamic: pass — layout had no selection, truncated, context or panes fields; context had no panes; off had only level, levels, message

Invariant 7 — At `off`, the snapshot has only `level`, `levels` and `message`. The message says that the user
  Dynamic: pass — off answered in 147 ms during a 7 s Do-it, and in a headless image (port 6790)

Invariant 8 — A fresh install of the package, and an image where the user has never chosen a level, is at the
  Dynamic: pass — a fresh instance answered at text; raising to a later level (live) cannot be exercised, no such package exists

Invariant 9 — The level survives an image save and restart, and reloading or updating the package.
  Dynamic: pass — context survived reinstalling MCP-Bridge.pck.st in the running image, then cuisctl stop --save and start

Invariant 10 — The level applies to every call, from every session, with no per-call approval. There is one
  Dynamic: pass — every MCP client process (a new session each) saw the same level

Invariant 11 — A change of level applies from the next snapshot taken. A call that is still waiting for the UI
  Dynamic: pass — a call queued while the UI was busy for 1.5 s, during which the level was set to layout (then off), answered layout (then off)

Invariant 12 — The World menu has an entry whose label shows the current level, for example
  Dynamic: pass — World menu showed "Agent visibility: <level>" right after Restore Display; its chooser listed four levels with descriptions and <on> on the current one; choosing applied at once (menu items invoked by script, not clicked)

Invariant 13 — Only the user can change the level, by acting in the image. No wire operation or tool sets,
  Dynamic: pass — writing chooseLevel: code to the Agent Workspace left the level unchanged; no tool sets it; the tool description says the assistant cannot change it and should ask the user

Invariant 14 — `windows` lists every window in the World, front to back. Collapsed windows are kept in their
  Dynamic: pass — 16 windows front to back with the collapsed one in place; an open MenuMorph was not listed

Invariant 15 — Each window has:
  Dynamic: pass — ids stable across snapshots and sessions; a closed and reopened window got a new id; titles exactly as shown (also kept over a save and restart)

Invariant 16 — Kinds:
  Dynamic: pass — BrowserWindow, HierarchyBrowserWindow, MethodSetWindow, MessageNamesWindow, ProtocolBrowserWindow as Browser; CodeFileBrowserWindow and a plain SystemWindow as Other; DebuggerWindow and PreDebugWindow (notifier true) as Debugger; Inspector, Workspace (Agent Workspace true), Transcript

Invariant 17 — `active_window` is the `id` of the window whose title bar is active, or `null`.
  Dynamic: pass — active_window was the activated window

Invariant 18 — `focus` is `{"window": id, "pane": name}` for the window holding the keyboard focus, or `null`
  Dynamic: pass — workspace text, browser methods, debugger stack, inspector value named; focus on the world gave null (focus and selection set by script, not a real pointer or keyboard)

Invariant 19 — `selection` is the text the user has selected in the focused pane, as a text object
  Dynamic: pass — selected "unsaved edit" returned; a bare cursor and a value pane gave null (focus and selection set by script, not a real pointer or keyboard)

Invariant 20 — A Browser window has `category`, `class`, `side` (`"instance"` or `"class"`), `protocol` and
  Dynamic: pass — System Browser on OrderedCollection>>add: gave Collections-Sequenceable, OrderedCollection, instance, adding, add:, unaccepted_edits false; method lists gave class/side/selector with null category/protocol

Invariant 21 — A Browser's `class`, `side` and `selector` can be passed unchanged to `get_method_source`. They
  Dynamic: pass — fields passed to get_method_source returned the source; a class removed after browsing was still named and get_method_source answered not_found

Invariant 22 — A Debugger window has:
  Dynamic: pass — real errors (DNU and halt in the UI process) gave error, Class>>selector frames, selected_frame; 120-deep recursion gave 50 frames and more_frames, 100 after expanding the stack

Invariant 23 — Each frame has:
  Dynamic: pass — after restart of frame 3 plus a step and a send, the 98 frames still on the stack kept their ids and order (debugger buttons invoked by script)

Invariant 24 — An Inspector window has `object_class`, the name of the inspected object's class, and
  Dynamic: pass — Point inspector gave object_class Point, selected_field null, then "x" after selecting it

Invariant 25 — Workspace, Transcript and Other windows have no context fields beyond the shared `selection`.
  Dynamic: pass — Workspace and Transcript windows had no context fields

Invariant 26 — Frame `id`s and Inspector window `id`s are the references a later initiative (`ui-inspection`)
  Dynamic: skip — no runtime surface to exercise (the consumer is the later ui-inspection initiative); ids were observed stable and never reused

Invariant 27 — Each window has `panes`, a list of its text panes in the order invariant 18 names them, each with
  Dynamic: pass — Browser and Debugger code, Inspector code, Workspace text, Transcript text; a notifier and windows with no text pane gave []

Invariant 28 — Text is what the pane displays at that moment: the whole text, not only the visible part,
  Dynamic: pass — unsaved typed text, a collapsed workspace and the Agent Workspace were included

Invariant 29 — Panes that show the value of an inspected object (the Inspector's `value` pane and the
  Dynamic: pass — no receiver_value, context_value or value pane text in any snapshot, also with an inspector field selected

Invariant 30 — Texts are plain source in the form Cuis saves a workspace to a file. The editor's arrows come
  Dynamic: pass — a styled workspace returned := for both := and _, tabs and \n line ends

Invariant 31 — The whole snapshot, as the JSON the tool returns, is at most 64 KB (65,536 bytes) of UTF-8.
  Dynamic: pass — a snapshot with a 78 KB workspace measured 65,536 bytes as the MCP tool result, equal to what Cuis computed, and the parsed objects were equal

Invariant 32 — When it would be larger, only texts are shortened. They are cut to one common maximum length,
  Dynamic: pass — the large workspace and a 90 KB Transcript were cut to the same 27,046 bytes, other texts whole; the Transcript kept its end

Invariant 33 — Every text (each pane and `selection`) is an object `{"text": string, "truncated": boolean,
  Dynamic: pass — texts had text, truncated and size (full UTF-8 size); top-level truncated true when cut

Invariant 34 — If the snapshot would be larger than 64 KB with every text cut to empty, the call fails with
  Dynamic: pass — a window titled with 70,000 characters gave text_too_large: the snapshot is 104696 bytes with every text cut to empty; the limit is 65536 bytes

Invariant 35 — Building a snapshot runs none of the user's code. It never sends messages to inspected objects,
  Dynamic: pass — with an armed hostile class (printOn:, class, name, size fail and count) inspected and as a real debugger receiver, a text snapshot ran with 0 calls and named the real class

Invariant 36 — No level returns live values: no debugger variables, no inspector field values, no print strings
  Dynamic: pass — no variables, field values or print strings in any snapshot

Invariant 37 — If one window's details cannot be read, it is still listed with its layout fields and
  Dynamic: pass — a System Browser whose model was replaced by a plain Object was listed with layout fields and unreadable true; the others were complete

Invariant 38 — Above `off`, the snapshot is taken in the image's UI process. If the UI cannot serve it within
  Dynamic: pass — ui_busy after 3.2 s during a 7 s Do-it; the next call worked

Invariant 39 — In an image with no visible UI, including one started headless, the call fails promptly with
  Dynamic: pass — no_ui from the headless run-recipe instance on 6790

Invariant 40 — `unreachable`, `protocol_mismatch`, `session_busy` and `internal_error` behave as for the other
  Dynamic: pass — unreachable with the server stopped, session_busy with another connection held, a read resent after the connection was dropped mid-session; internal_error was not provoked

Invariant 41 — Every error is reported as `<code>: <message>`. This tool adds no new error codes.
  Dynamic: pass — errors read "<code>: <message>"

Invariant 42 — Nothing sent over the wire is evaluated, compiled or filed in. The live-image channel still
  Dynamic: pass — write_workspace code was not run; class and global counts unchanged

Invariant 43 — `read_workspace` and `write_workspace` behave exactly as before at every level, `off` included.
  Dynamic: pass — read_workspace and write_workspace worked at off

Invariant 44 — The existing tools keep their names, inputs, results and behavior.
  Dynamic: pass — all 13 earlier image tools answered; list_methods with a missing protocol gave not_found

Invariant 45 — The new operation raises the protocol version from 4 to 5. An older bridge or image package
  Dynamic: pass — the HEAD (protocol 4) bridge against the new image and the new bridge against a HEAD package image both gave protocol_mismatch

Invariant 46 — `PROTOCOL.md`, both READMEs and the tool descriptions no longer say that no other window is
  Dynamic: pass — tool descriptions checked through the MCP tool list; documents by review

46 invariants — 44 passed, 0 failed, 2 skipped
