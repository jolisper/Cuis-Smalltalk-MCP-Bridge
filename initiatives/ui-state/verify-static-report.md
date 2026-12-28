# Static verify report — ui-state
Date: 2026-12-27

Invariant 1 — `get_ui_state()` takes no parameters. Arguments it is given are ignored. None of them can
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3452 (params ignored); mcp-bridge/server/src/tools.test.ts:362

Invariant 2 — A snapshot is taken only when the tool is called. Nothing is pushed to the assistant, recorded
  Static: no coverage found — nothing is pushed or kept; there is no code path to test (a snapshot is built only by the request handler)

Invariant 3 — A snapshot shows one moment. No window opens, closes or changes partway through it.
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3550 (two snapshots equal; a queued UI message runs before, not during)

Invariant 4 — Taking a snapshot changes nothing the user can see or that the image's code can observe. That
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3564 (fixture state before/after at every level)

Invariant 5 — Every snapshot has `level` (the level in effect when it was taken) and `levels`, the names of
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2415, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2594

Invariant 6 — Levels form an ordered scale. Each includes everything in the levels below it. At a level, the
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2594, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2926, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3232 (exact key sets per level)

Invariant 7 — At `off`, the snapshot has only `level`, `levels` and `message`. The message says that the user
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3482

Invariant 8 — A fresh install of the package, and an image where the user has never chosen a level, is at the
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2420, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2426, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2433

Invariant 9 — The level survives an image save and restart, and reloading or updating the package.
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2447 (server restart); save, restart and package reload checked live in phase 9

Invariant 10 — The level applies to every call, from every session, with no per-call approval. There is one
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3534

Invariant 11 — A change of level applies from the next snapshot taken. A call that is still waiting for the UI
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3515

Invariant 12 — The World menu has an entry whose label shows the current level, for example
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2454, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2470, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2484

Invariant 13 — Only the user can change the level, by acting in the image. No wire operation or tool sets,
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3465, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3474, mcp-bridge/server/src/tools.test.ts:422

Invariant 14 — `windows` lists every window in the World, front to back. Collapsed windows are kept in their
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2605, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2616, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2628, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2639

Invariant 15 — Each window has:
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2648, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2658, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2492, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2511

Invariant 16 — Kinds:
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2670, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2688, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2697, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2706

Invariant 17 — `active_window` is the `id` of the window whose title bar is active, or `null`.
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2721

Invariant 18 — `focus` is `{"window": id, "pane": name}` for the window holding the keyboard focus, or `null`
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2731, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2739, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2745, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2757, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2764, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2774, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2780, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2789

Invariant 19 — `selection` is the text the user has selected in the focused pane, as a text object
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2936, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2945, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2953

Invariant 20 — A Browser window has `category`, `class`, `side` (`"instance"` or `"class"`), `protocol` and
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2970, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2982, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2990, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2998, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3012

Invariant 21 — A Browser's `class`, `side` and `selector` can be passed unchanged to `get_method_source`. They
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3019

Invariant 22 — A Debugger window has:
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3043, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3051, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3093, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3106, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3143

Invariant 23 — Each frame has:
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3051, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3075, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3115, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3135

Invariant 24 — An Inspector window has `object_class`, the name of the inspected object's class, and
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3153, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3166

Invariant 25 — Workspace, Transcript and Other windows have no context fields beyond the shared `selection`.
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:2926 (Workspace); Transcript and Other windows only at layout/text

Invariant 26 — Frame `id`s and Inspector window `id`s are the references a later initiative (`ui-inspection`)
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3115, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3135, mcp-bridge/image/Tests-MCP-Bridge.pck.st:2658 (stable, never reused ids); the lookup itself belongs to ui-inspection

Invariant 27 — Each window has `panes`, a list of its text panes in the order invariant 18 names them, each with
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3232, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3241, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3250, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3274, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3280

Invariant 28 — Text is what the pane displays at that moment: the whole text, not only the visible part,
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3290, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3303

Invariant 29 — Panes that show the value of an inspected object (the Inspector's `value` pane and the
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3263

Invariant 30 — Texts are plain source in the form Cuis saves a workspace to a file. The editor's arrows come
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3303

Invariant 31 — The whole snapshot, as the JSON the tool returns, is at most 64 KB (65,536 bytes) of UTF-8.
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3313, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3330, mcp-bridge/server/src/tools.test.ts:385

Invariant 32 — When it would be larger, only texts are shortened. They are cut to one common maximum length,
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3357, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3379, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3396

Invariant 33 — Every text (each pane and `selection`) is an object `{"text": string, "truncated": boolean,
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3342, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3407

Invariant 34 — If the snapshot would be larger than 64 KB with every text cut to empty, the call fails with
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3419

Invariant 35 — Building a snapshot runs none of the user's code. It never sends messages to inspected objects,
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3178

Invariant 36 — No level returns live values: no debugger variables, no inspector field values, no print strings
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3178, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3263

Invariant 37 — If one window's details cannot be read, it is still listed with its layout fields and
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3195

Invariant 38 — Above `off`, the snapshot is taken in the image's UI process. If the UI cannot serve it within
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3506

Invariant 39 — In an image with no visible UI, including one started headless, the call fails promptly with
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3500

Invariant 40 — `unreachable`, `protocol_mismatch`, `session_busy` and `internal_error` behave as for the other
  Static: covered — mcp-bridge/server/src/tools.test.ts:370, mcp-bridge/server/src/tools.test.ts:399 (resend after a drop); session_busy by the existing transport tests

Invariant 41 — Every error is reported as `<code>: <message>`. This tool adds no new error codes.
  Static: covered — mcp-bridge/server/src/tools.test.ts:370

Invariant 42 — Nothing sent over the wire is evaluated, compiled or filed in. The live-image channel still
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3474, mcp-bridge/image/Tests-MCP-Bridge.pck.st:3564 (class and global counts)

Invariant 43 — `read_workspace` and `write_workspace` behave exactly as before at every level, `off` included.
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:3621 (every level, off included) and the existing shared workspace tests

Invariant 44 — The existing tools keep their names, inputs, results and behavior.
  Static: covered — the existing SUnit and Vitest suites, unchanged and passing

Invariant 45 — The new operation raises the protocol version from 4 to 5. An older bridge or image package
  Static: covered — mcp-bridge/image/Tests-MCP-Bridge.pck.st:181, mcp-bridge/server/src/cuisClient.test.ts:445, mcp-bridge/server/src/tools.test.ts:411

Invariant 46 — `PROTOCOL.md`, both READMEs and the tool descriptions no longer say that no other window is
  Static: covered — mcp-bridge/server/src/tools.test.ts:422 (tool description); the documents by review

46 invariants — 45 covered, 1 uncovered
