# ui-state

## Problem

The agent can read any compiled code in a live Cuis image and can exchange text with the user through the Agent Workspace, but it cannot see what the user is doing in the image. It does not know which windows are open, which one has the focus, which class or method a browser shows, which error a debugger is stopped on, or what the user has selected. Every question therefore starts with the user describing where they are: naming the class, copying the selector, pasting the error.

That makes the most natural kind of question, "why is this failing?" or "what does this do?" while looking at the thing, slow and error-prone. The information the agent needs is already on the user's screen; what is missing is a way for the agent to see it, under the user's control.

## Goals

- Let the agent read a snapshot of the running image's user interface: open windows, focus, the user's selection, what each tool points at, and the text in its panes.
- Let the agent combine that snapshot with the existing reflection tools, so a question about "this" needs no further explanation from the user.
- Keep the user in control of how much the agent sees, with one visibility level that only the user can change, including turning sharing off.
- Keep the bridge's safety promise: nothing sent over the wire is executed, and taking a snapshot changes nothing in the image.
- Leave a clean extension point for the follow-up `ui-inspection` initiative, which adds live object values.

## Non-goals

- Live object values and inspection (level `live`, `inspect_object`): the `ui-inspection` initiative.
- Hiding individual windows from the agent.
- Changing anything in the user interface, apart from the existing Agent Workspace writes.
- Evaluating code in the live image.
- Notifying the agent when the user interface changes.
- Screenshots or pixel capture, and any history of past states.

## Scope

Both halves of the bridge are affected: the Cuis-side package (`mcp-bridge/image/MCP-Bridge.pck.st`) gains a way to describe the open tools and a user-owned visibility setting, and the server (`mcp-bridge/server/`) gains one tool, with a wire protocol change between them. The main effort is on the Cuis side: describing the different kinds of tool windows (browsers, debuggers, inspectors, workspaces, the Transcript and others) without sending messages to user objects, and a place in the image where the user sees and sets the level. The documentation's safety statements, which currently promise that no other window is read, need revising.

The work builds on the shared workspace's handling of the user interface process, busy and headless images, and on its documentation of what the agent may see.

## Given requirements

- One read-only tool, `get_ui_state`, that answers a snapshot of the UI. It is taken only when the agent calls it; nothing is pushed or recorded in between.
- **Visibility levels**, each including everything in the level before it:
  1. `off`: nothing. The tool answers that sharing is off and which level would be needed.
  2. `layout`: open windows (title, kind such as Browser, Workspace, Debugger, Inspector, Transcript), front-to-back order, collapsed or not, the active window, and the focused window and pane.
  3. `context`: what each window points at. Browser: selected category, class, protocol, method, and whether it has unaccepted edits. Debugger: error message, stack frames as `Class>>selector`, selected frame. Inspector: the inspected object's class and selected field name. Also the text the user has selected in the focused pane.
  4. `text`: the full text of each window's text panes, including unaccepted edits, other workspaces and the Transcript. **This is the default.**
- **Highest available level by default.** Out of the box the agent sees everything up to level `text`. When `ui-inspection` adds level `live`, that becomes the default.
- **Always on while the bridge runs.** No per-call approval.
- **One global level.** No per-window hiding.
- **The levels are an ordered scale that later initiatives can extend** (`ui-inspection` adds `live` above `text`). The wire format and the in-image setting must allow a new level without breaking the existing ones.
- **Who changes the level:** only the user, from inside the image (for example a World menu entry or a preference). No wire operation changes or raises the level; the agent cannot change its own visibility.
- **The snapshot reports the current level**, so the agent knows what it is not seeing and can tell the user which level a question needs.
- The level survives an image save and restart.
- The Agent Workspace keeps working as today and is not governed by these levels: it is the explicit sharing channel.
- No live values at any level: no debugger variables, no inspector field values, no print strings of objects. Text shown is only text already in a pane.
- Nothing sent over the wire is executed (the promise kept from shared-workspace).
- Building a snapshot should not run user code. Reading what a tool points at (selected class, selector, stack frames) uses the tools' own state, not messages to arbitrary user objects.
- The snapshot must be taken in the UI process (`UISupervisor whenUIinSafeState:`), with the same 3 s `ui_busy` limit and `no_ui` for headless images as the shared workspace.
- The default reverses a shared-workspace rule ("no other workspace is ever read"). Docs, `PROTOCOL.md` and the README's safety statements must change accordingly.
- New wire operation: `PROTOCOL_VERSION` bump (4 to 5).
- `ui-inspection` depends on this initiative. Its starting points are what a snapshot exposes: debugger frames and open inspectors. This initiative must give those a stable way to be referred to in a later request (for example a window identifier plus frame index), even though it does not itself read their values.
- Success criteria:
  - With several windows open, a snapshot lists them in order, names the active and focused one, and returns the user's selection.
  - A Browser's snapshot names the selected class and method; the agent can then fetch its source with `get_method_source` without the user naming it.
  - A Debugger's snapshot gives the error and the stack as `Class>>selector` frames, with the selected frame marked, and no variable values.
  - At `text`, another workspace's text, including unsaved edits, is returned.
  - At each lower level, the snapshot contains nothing from the levels above it.
  - The agent has no way to change the level.
