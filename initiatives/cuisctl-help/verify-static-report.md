# Static verify report — cuisctl-help
Date: 2026-12-26

Invariant 1 — Only the exact tokens `--help` and `-h` request help.
  Static: covered — cuisctl/src/runCli.test.ts:1164 (`--help=yes`, `-hx`, `--help=1` are unknown options), :1001

Invariant 2 — `--help` and `-h` behave identically and may appear anywhere before `--`.
  Static: covered — cuisctl/src/runCli.test.ts:1176 (positions and repeats), :1001, :1026 (`-h`) vs :1014 (`--help`)

Invariant 3 — Tokens after `--` never request help.
  Static: covered — cuisctl/src/runCli.test.ts:1112 (`status -- -h` invalid_name; `run demo -- --help` off macOS), :1124 (code `--help` runs)

Invariant 4 — A help token in an option-value position is still a help request.
  Static: covered — cuisctl/src/runCli.test.ts:1082 (`run demo --file --help`), :1191 (`destroy demo --file --help`)

Invariant 5 — Help with no named command shows the global help.
  Static: covered — cuisctl/src/runCli.test.ts:1001, :1082 (`--file x --help`, `--json -h`)

Invariant 6 — Help with an existing named command shows that command's help; only the named command counts.
  Static: covered — cuisctl/src/runCli.test.ts:1014, :1026, :1082 (`start stop --help`, `-h -- start`)

Invariant 7 — Help with an unknown named command is `unknown command`, exit 2, JSON honoured.
  Static: covered — cuisctl/src/runCli.test.ts:1067, :1100, :1384 (general hint)

Invariant 8 — `cuisctl` with no arguments stays `missing command`.
  Static: covered — cuisctl/src/runCli.test.ts:45, :1384 (`[]` exact hint, exit 2)

Invariant 9 — Help always exits 0, whatever else is wrong.
  Static: covered — cuisctl/src/runCli.test.ts:1191, :1220

Invariant 10 — Help touches nothing (home, lock, process, --file, stdin).
  Static: covered — cuisctl/src/runCli.test.ts:1229, :1253, :1191; cuisctl/src/cli.test.ts (entry-point help test)

Invariant 11 — Help output depends only on the command line.
  Static: covered — cuisctl/src/runCli.test.ts:1281

Invariant 12 — Help is plain text on stdout ending with a newline; nothing on stderr.
  Static: covered — cuisctl/src/runCli.test.ts:1305, :1001; cuisctl/src/cli.test.ts (stderr empty)

Invariant 13 — `--json` is ignored when help is shown.
  Static: covered — cuisctl/src/runCli.test.ts:1305

Invariant 14 — Aligned columns, one-line descriptions, no line over 80 characters.
  Static: covered — cuisctl/src/runCli.test.ts:1321; cuisctl/src/help.test.ts

Invariant 15 — Exact global help text.
  Static: covered — cuisctl/src/runCli.test.ts:1001 (GLOBAL_HELP literal)

Invariant 16 — Every command listed in order, no command-specific flag.
  Static: covered — cuisctl/src/runCli.test.ts:1339

Invariant 17 — Per-command help layout.
  Static: covered — cuisctl/src/runCli.test.ts:1026; cuisctl/src/help.test.ts

Invariant 18 — Synopses.
  Static: covered — cuisctl/src/runCli.test.ts:1026

Invariant 19 — Placeholders and fixed flag order.
  Static: covered — cuisctl/src/runCli.test.ts:1014 (START_HELP, RUN_HELP literals)

Invariant 20 — Per-command flag descriptions with defaults.
  Static: covered — cuisctl/src/runCli.test.ts:1014, :1055

Invariant 21 — Help matches what the CLI accepts.
  Static: covered — cuisctl/src/runCli.test.ts:1350, :1339

Invariant 22 — Usage hint with the general pointer, in global-help order.
  Static: covered — cuisctl/src/runCli.test.ts:1384

Invariant 23 — Pointer names an existing named command.
  Static: covered — cuisctl/src/runCli.test.ts:1384 (missing name, too many, flag check, parse-time)

Invariant 24 — Same hint in JSON `error.hint` and text `hint:`; messages, kinds, exit codes unchanged.
  Static: covered — cuisctl/src/runCli.test.ts:1384

Invariant 25 — `run` input usage errors still carry no hint.
  Static: covered — cuisctl/src/runCli.test.ts:1418

Invariant 26 — README documents help.
  Static: no coverage found (documentation; review step per technical spec — reviewed: cuisctl/README.md `### Help`, exit-code row, hint example)

Invariant 27 — Skill tells the agent to use help without `--json`.
  Static: no coverage found (documentation; review step per technical spec — reviewed: .claude/skills/cuisctl/SKILL.md Invocation bullet)

27 invariants — 25 covered, 2 uncovered (documentation, reviewed)
