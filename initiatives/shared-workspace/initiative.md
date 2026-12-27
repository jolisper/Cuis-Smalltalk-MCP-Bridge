# shared-workspace

## Problem

The agent can browse a live Cuis image through the bridge, but it has no way to hand code to the user inside that image, or to see code the user is working on there. Exchanging a snippet today means copying text between the terminal and a Cuis window by hand, in both directions.

That makes the most natural Smalltalk way of collaborating, trying small pieces of code in a workspace, awkward: the agent's suggestions live in the terminal, away from the environment where they can be evaluated, and the user's edits never reach the agent unless they are pasted back.

## Goals

- Give the agent and the user one visible place in the running image where they can exchange Smalltalk code in both directions.
- Keep the user in control of execution: the agent proposes text, and only the user evaluates it.
- Protect the user's work: the agent never silently overwrites the user's edits, and never sees or touches any other workspace.
- Preserve the bridge's core safety promise in its new form: nothing sent over the wire is executed.

## Non-goals

- Evaluating code in the live image. `run_smalltalk` covers throwaway headless runs.
- Class and method changes with diffs or per-method accept. This is a possible later initiative.
- Notifying the agent when the user edits the workspace. Turn-taking is manual.
- Multiple or named workspaces.

## Scope

Both halves of the bridge are affected: the Cuis-side package (`mcp-bridge/image/MCP-Bridge.pck.st`) and the server process (`mcp-bridge/server/`), plus the wire protocol between them. The feature itself is small, but it is the bridge's first write to the live image, so the "read-only reflection only" statements in the protocol document and the READMEs need revising, and it is the first time the bridge interacts with the image's user interface. That interaction, and coordinating a reply with it, is the main source of design effort.

## Given requirements

- **Text only.** The agent reads and writes text. The bridge never evaluates it; only the user does (Do-it / Print-it).
- **One shared workspace**, e.g. titled "Agent Workspace". No named or multiple workspaces.
- `read_workspace`: returns the text and a revision (or hash). Also returns the user's current selection, if that is easy to get.
- `write_workspace`: appends (default) or replaces the whole text.
  - Creates the window on first write.
  - Replace takes the revision from the last read and fails if the text has changed since, so the user's edits are never silently overwritten.
- The agent can neither see nor modify any other workspace.
- Turn-taking is manual: the user tells the agent to check the workspace.
- `mcp-bridge/PROTOCOL.md` promises "read-only reflection only", so that statement must be revised. The promise to keep: nothing sent over the wire is executed.
- New wire operations probably need a `PROTOCOL_VERSION` bump.
- UI changes should run through `UISupervisor whenUIinSafeState:`. How the reply waits for the deferred change, with a timeout, needs design.
- Success criteria:
  - The agent writes a snippet; it appears in the window and the user can evaluate it.
  - The user edits the text; the agent's next read returns the edited version.
  - A replace with a stale revision fails and leaves the text unchanged.
  - Other open workspaces are never read or modified.
  - No operation evaluates the text it receives.
