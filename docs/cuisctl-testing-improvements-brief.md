# Brief: cuisctl-testing-improvements

## Goal

Make `cuisctl` a smoother tool for testing the MCP bridge in real, windowed Cuis images. The
`shared-workspace` and `ui-state` initiatives both used `cuisctl` instances for their visible-image
checks, and that testing was valuable: it found the one defect unit tests missed in
`shared-workspace` (replies with only Latin-1 accented text were not valid UTF-8). It also showed
friction that cost time and manual steps.

## Problems seen

- **`start --bridge` never updates the bridge package.** It installs `MCP-Bridge.pck.st` only when
  the image has no `McpBridgeServer`. After a protocol change (3 to 4, 4 to 5), every reused
  instance keeps the old package and every image-backed tool fails with `protocol_mismatch` until
  the package is reinstalled by hand.
- **`run` refuses a running instance.** There is no way to script a live, windowed image from
  outside. Test agents had to load ad-hoc, uncommitted helpers into the instance to open windows,
  queue input events and read results.
- **The bridge port is fixed at 6789.** Only one bridge instance can run at a time, so testing
  required stopping the user's own instance (`workspace-test`) to free the port.
- **No real input.** Keyboard and mouse can only be simulated by queueing events inside Cuis;
  physical-input checks remain manual.
- **`cuisctl run` leaves an empty author.** After a run, the image's author initials are empty.
  Compiling code later in a GUI session then opens the modal initials prompt, which hung the UI
  once during `ui-state` testing (the instance had to be restarted without saving).
- **The cuisctl test suite leaks processes.** Six `fakeRunningVm.mjs` stand-in processes (named
  "Squeak", started with `-headless` and a temporary `cuisctl-home-test` home) were found still
  running 29 to 42 days after the test runs that started them.

## Ideas

- **Reinstall on mismatch:** `start --bridge` reinstalls the bridge package when the image's
  package (or protocol) version differs from the checkout's, and reports that it did. Perhaps an
  explicit flag to force a reinstall.
- **Scripting a running instance:** a way to run Smalltalk in an already running instance for test
  setup (open windows, select text, queue events), or a committed test-support package that
  provides those helpers so each initiative does not rebuild them. Must not become an eval
  operation on the bridge's wire channel.
- **Configurable bridge port:** let `start --bridge` (and the bridge server) use a port other than
  6789, so a test instance can run beside the user's own. This conflicts with the current "fixed,
  hardcoded port" design in `mcp-bridge/PROTOCOL.md`; the trade-off needs deciding.
- **Input simulation as a supported helper:** standard helpers for synthetic keyboard and mouse
  events, with the limitation documented, so reports state clearly what was simulated.
- **Restore the author after `run`:** keep or restore the image's previous author initials, so a
  later GUI session does not stop at the initials prompt.
- **Clean up test processes:** make the cuisctl suite kill every fake VM it starts, even on
  failure or timeout, and add a check that none is left after a run.

## Open questions

- Which of these belong in `cuisctl`, which in the bridge, and which in shared test support?
- Should reinstall-on-mismatch be automatic or require a flag?
- Is a second bridge port worth breaking the "one fixed port" rule, or is stopping the other
  instance acceptable?
- What is the smallest safe form of "run code in a running instance" (for example, test-only and
  loopback-only)?

## Out of scope

- Changes to the shared workspace or UI-state features themselves.
- Adding an eval operation to the bridge's wire channel.
