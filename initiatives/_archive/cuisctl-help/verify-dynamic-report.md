# Dynamic verify report — cuisctl-help
Date: 2026-12-26

Recipe: .claude/skills/run-cuisctl (built `cuisctl/dist/cli.js`, throwaway `CUISCTL_HOME`).
Dependencies: local only (throwaway home in the session scratchpad; pinned Cuis archive download for `create`).

Invariant 1 — Only the exact tokens `--help` and `-h` request help.
  Dynamic: pass — `--help=yes` and `-hx` are `unknown option` usage errors, exit 2

Invariant 2 — `--help` and `-h` behave identically and may appear anywhere before `--`.
  Dynamic: pass — `-h` == `--help`; `start demo -h`, `-h start --help` show start help once

Invariant 3 — Tokens after `--` never request help.
  Dynamic: pass — `status -- -h` is invalid_name (exit 1); `run demo --json -- --help` evaluated `--help` in Cuis (run_failed "Nothing more expected")

Invariant 4 — A help token in an option-value position is still a help request.
  Dynamic: pass — `run demo --file --help` shows run help, exit 0

Invariant 5 — Help with no named command shows the global help.
  Dynamic: pass — `--json -h` shows the global help

Invariant 6 — Only the named command counts.
  Dynamic: pass — `start stop --help` shows start help

Invariant 7 — Unknown named command is `unknown command`, exit 2, JSON honoured.
  Dynamic: pass — `nosuch --help` text error; `nosuch --bogus --help --json` JSON usage error

Invariant 8 — `cuisctl` with no arguments stays `missing command`.
  Dynamic: pass — exit 2, `error: missing command`

Invariant 9 — Help always exits 0.
  Dynamic: pass — `run demo --save --detach --help`, `create Bad_Name --help`, `status a b c --help`, `start --help`, `stop nope --help` (no home): exit 0

Invariant 10 — Help touches nothing.
  Dynamic: pass — `run demo --stdin --file /nonexistent --help` exit 0, home not created; `start/stop demo --help` answered in 0.12 s / 0.09 s while a `run` held demo.lock (a real `start` answered busy); HOME without CUISCTL_HOME untouched

Invariant 11 — Help output depends only on the command line.
  Dynamic: pass — global and start help identical with no home, with a ready home and an instance, and without CUISCTL_HOME (macOS only; other platforms not reachable live)

Invariant 12 — Plain text on stdout, trailing newline, nothing on stderr.
  Dynamic: pass — stderr 0 bytes for every help invocation

Invariant 13 — `--json` ignored when help is shown.
  Dynamic: pass — `--help`, `start --help`, `run -h` byte-identical with `--json`

Invariant 14 — Aligned columns, no line over 80 characters.
  Dynamic: pass — max line lengths 39..79 (run: 79); columns aligned in every screen

Invariant 15 — Exact global help.
  Dynamic: pass — output matches the spec block byte for byte

Invariant 16 — All commands in order, no command-specific flag.
  Dynamic: pass

Invariant 17 — Per-command layout.
  Dynamic: pass — all seven screens; no Options section for create/status/reset

Invariant 18 — Synopses.
  Dynamic: pass — all seven usage lines match

Invariant 19 — Placeholders, fixed order.
  Dynamic: pass — `--file <path>`, `--timeout <seconds>`

Invariant 20 — Flag descriptions with defaults.
  Dynamic: pass

Invariant 21 — Help matches what the CLI accepts.
  Dynamic: pass — 7 commands x 9 flags: no mismatch between listed and accepted

Invariant 22 — General hint pointer, global-help order.
  Dynamic: pass — `cuisctl`, `frobnicate demo`

Invariant 23 — Pointer names an existing named command.
  Dynamic: pass — `start`, `status a b`, `create demo --save`, `start --bogus demo`

Invariant 24 — Same hint in JSON; messages, kinds, exit codes unchanged.
  Dynamic: pass — `start --bogus demo --json` error.hint equals the text hint

Invariant 25 — `run` input usage errors carry no hint.
  Dynamic: pass — `run demo`, `run demo 1 --timeout 0 --json`

Invariant 26 — README documents help.
  Dynamic: skip — no runtime surface to exercise (documentation; reviewed)

Invariant 27 — Skill documents help without `--json`.
  Dynamic: skip — no runtime surface to exercise (documentation; reviewed)

27 invariants — 25 passed, 0 failed, 2 skipped
