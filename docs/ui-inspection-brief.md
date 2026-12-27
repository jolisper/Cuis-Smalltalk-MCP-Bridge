# Brief: ui-inspection

## Goal

Let the agent inspect live objects in the running image the way the user does with the Cuis
Inspector: see an object's class and fields, and drill into them. Starting points are what a
`ui-state` snapshot exposes, mainly a debugger's frames (receiver, arguments, temporaries) and
open inspectors. The user can then ask "why is this nil here?" and the agent can look at the
actual values instead of asking the user to print them.

Depends on `ui-state`, which must be implemented first.

## Decided

- **Adds level `live` to the `ui-state` scale, above `text`, and makes it the default.** At any
  lower level, none of this initiative's data is returned.
- **Always on while the bridge runs**, governed by the same single global level the user sets in
  the image. The agent cannot change it.
- **Structure first, based on Cuis's own inspection machinery, not on `printString`.**

## Proposed behavior

- **Structural reading with no messages sent to the object.** Like `Inspector`'s
  "private - mirror interface" (`object:instVarAt:` primitive 73, `object:basicAt:` primitive
  60, `objectClass:` primitive 111, `objectSize:`), the bridge reads an object's class, its named
  instance variables (from `allInstVarNames`) and its indexed elements through mirror
  primitives, so overrides of `instVarAt:`, `class` or `size` cannot interfere.
- **Values:** immediates (SmallIntegers, Characters, Booleans, `nil`, and Floats) and Strings and
  Symbols are shown literally (truncated past a limit). Every other object is shown as its class
  plus a handle the agent can inspect further.
- **Specialized views like the Inspector's** for Dictionary, Set, sequenceable collections,
  Context and CompiledMethod, so a Dictionary shows its entries rather than its hash array, and a
  debugger frame shows receiver, arguments and temps by name.
- **Optional short label:** a `printString` next to a value, produced only with the Inspector's
  guards (`safelyPrintWith:`, `printTextLimitedTo:`) plus a time limit; a failing or slow label
  is reported as unavailable, never hangs the bridge or the UI.
- **`get_ui_state` at `live`** includes, for the selected debugger frame and each open
  inspector, the first level of fields.
- **New tool `inspect_object`:** given a handle from a snapshot or a previous inspection, answer
  that object's fields (one level), with paging for large collections.
- **Handles** refer to objects held by the image for a bounded time. A handle that has expired,
  or whose object is gone, answers a clear error, never a different object.

## Constraints

- Nothing sent over the wire is executed. The spec must state exactly which image code may run
  while inspecting (specialized views call methods such as `keys`; labels call `printString`)
  and how each is bounded.
- Inspection must not change the inspected objects, and handles must not keep objects alive
  indefinitely (bounded lifetime, released on session end or after a limit).
- Same UI-process rules as `ui-state` (3 s `ui_busy`, `no_ui`), unless inspection can safely run
  outside the UI process; the spec decides.
- Size and depth limits for every reply.
- New wire operation(s): `PROTOCOL_VERSION` bump.
- Affects `mcp-bridge/image/MCP-Bridge.pck.st` and `mcp-bridge/server/`.

## Out of scope

- Changing any object or variable (no `instVarAt:put:`, no "accept" in inspector fields).
- Evaluating expressions in a frame or on an object ("do it in context").
- Stepping, restarting or otherwise driving the debugger.
- Inspecting globals or arbitrary objects not reachable from a snapshot (for example
  `Smalltalk at: #Foo`); possible later initiative.
- Per-window or per-object hiding.

## Open questions

- Handle lifetime: per connection, time-based, count-based, or released explicitly?
- Do specialized views count as "running user code" when the collection class is user-defined
  (a subclass overriding `keys` or `do:`)? Fall back to raw structure then?
- Are labels on by default, or only when the agent asks for them?
- Paging and limits: elements per page, string truncation length, maximum reply size.
- How are cycles and shared references shown (the same handle for the same object)?
- Which object kinds need special care (Processes, Semaphores, Morphs, very large objects,
  objects with weak slots)?

## Success criteria

- At `live`, a debugger snapshot shows the selected frame's receiver, arguments and temporaries
  by name, with literal values for immediates and strings and handles for the rest.
- `inspect_object` on a handle answers that object's fields; following handles reaches nested
  objects.
- A Dictionary is shown as its entries, not its internal array.
- An object whose class overrides `instVarAt:`, `class` or `printOn:` is still read correctly
  and the bridge stays responsive; a `printOn:` that hangs or fails gives an unavailable label.
- No inspected object changes as a result of inspection.
- At any level below `live`, no value or handle is returned.
- An expired handle answers an error, never a different object.
