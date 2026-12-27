# Brief: ui-state

## Goal

Let the agent read the current state of the running image's user interface: which windows are
open, where the keyboard focus is, what the user has selected, what each tool is pointing at,
and the text in its panes. The user can then ask "why is this failing?" or "what does this do?"
without describing where they are. The agent combines the snapshot with the existing reflection
tools to fetch the details.

Live object values (inspection) are a separate, follow-up initiative, `ui-inspection` (see
"Relation to ui-inspection" below).

## Decided

- **Highest available level by default.** Out of the box the agent sees everything up to level
  `text` below. When `ui-inspection` adds level `live`, that becomes the default.
- **Always on while the bridge runs.** No per-call approval.
- **The user can opt out and set the visibility level.** This is the user's control, not the
  agent's.
- **One global level.** No per-window hiding.

## Proposed behavior

- One read-only tool, `get_ui_state`, that answers a snapshot of the UI. It is taken only when
  the agent calls it; nothing is pushed or recorded in between.
- **Visibility levels**, each including everything in the level before it:
  1. `off`: nothing. The tool answers that sharing is off and which level would be needed.
  2. `layout`: open windows (title, kind such as Browser, Workspace, Debugger, Inspector,
     Transcript), front-to-back order, collapsed or not, the active window, and the focused
     window and pane.
  3. `context`: what each window points at. Browser: selected category, class, protocol,
     method, and whether it has unaccepted edits. Debugger: error message, stack frames as
     `Class>>selector`, selected frame. Inspector: the inspected object's class and selected
     field name. Also the text the user has selected in the focused pane.
  4. `text`: the full text of each window's text panes, including unaccepted edits, other
     workspaces and the Transcript. **This is the default.**
- **The levels are an ordered scale that later initiatives can extend** (`ui-inspection` adds
  `live` above `text`). The wire format and the in-image setting must allow a new level without
  breaking the existing ones.
- **Who changes the level:** only the user, from inside the image (for example a World menu
  entry or a preference). No wire operation changes or raises the level; the agent cannot
  change its own visibility.
- **The snapshot reports the current level**, so the agent knows what it is not seeing and can
  tell the user which level a question needs.
- The level survives an image save and restart.
- The Agent Workspace keeps working as today and is not governed by these levels: it is the
  explicit sharing channel.
- No live values at any level: no debugger variables, no inspector field values, no print
  strings of objects. Text shown is only text already in a pane.

## Constraints

- Nothing sent over the wire is executed (the promise kept from shared-workspace).
- Building a snapshot should not run user code. Reading what a tool points at (selected class,
  selector, stack frames) uses the tools' own state, not messages to arbitrary user objects.
- The snapshot must be taken in the UI process (`UISupervisor whenUIinSafeState:`), with the
  same 3 s `ui_busy` limit and `no_ui` for headless images as the shared workspace.
- The default reverses a shared-workspace rule ("no other workspace is ever read"). Docs,
  `PROTOCOL.md` and the README's safety statements must change accordingly.
- New wire operation: `PROTOCOL_VERSION` bump (4 to 5).
- Affects `mcp-bridge/image/MCP-Bridge.pck.st` and `mcp-bridge/server/`.

## Out of scope

- Live object values and inspection (level `live`, `inspect_object`): the `ui-inspection`
  initiative.
- Hiding individual windows from the agent (per-window opt-out); one global level only.
- Changing anything in the UI: focusing, opening, closing or editing windows (apart from the
  existing Agent Workspace writes).
- Evaluating code in the live image.
- Notifying the agent when the UI changes; snapshots only on request.
- Screenshots or pixel capture.
- History of past UI states.

## Open questions

- Is the user told the agent took a snapshot (for example a brief indicator or a Transcript
  line), or is it silent?
- At level `text`, are all panes included or only visible ones? What is the size limit for the
  whole snapshot, and what is cut first when it is exceeded?
- Which window kinds get a dedicated `context` view in v1 (Browser, Debugger, Inspector,
  Workspace, Transcript, File List, Test Runner…), and what does an unknown kind show?
- How are Morphic windows that are not `SystemWindow`s (dialogs, menus, flaps) represented?
- Where exactly does the user change the level, and how is the current level made visible in
  the image?
- How does a debugger's error message get read without sending messages to the exception or
  its receiver (it is usually already the window's label or a tool field)?

## Relation to ui-inspection

`ui-inspection` depends on this initiative. Its starting points are what a snapshot exposes:
debugger frames and open inspectors. This initiative must give those a stable way to be
referred to in a later request (for example a window identifier plus frame index), even though
it does not itself read their values.

## Success criteria

- With several windows open, a snapshot lists them in order, names the active and focused one,
  and returns the user's selection.
- A Browser's snapshot names the selected class and method; the agent can then fetch its source
  with `get_method_source` without the user naming it.
- A Debugger's snapshot gives the error and the stack as `Class>>selector` frames, with the
  selected frame marked, and no variable values.
- At `text`, another workspace's text, including unsaved edits, is returned.
- At each lower level, the snapshot contains nothing from the levels above it.
- The agent has no way to change the level.
