# cuisctl-help — technical spec

## Context

Adds `--help` / `-h` to `cuisctl` and a help pointer to the usage hint. Consumer-visible
behavior is in `functional-spec.md` (invariants 1–27); this plan only says how to build it.
No research directory exists for this initiative.

Everything lives in `cuisctl/src/runCli.ts` today:

- `Command` (`runCli.ts:83-99`) — a table entry: `accepts: (keyof Flags)[]`, `platformFree`,
  `nameOptional`, `maxArgs`, `run`. No descriptions.
- `COMMANDS` (`runCli.ts:102-151`) — key order is start, stop, create, status, reset, destroy,
  run, and the comment says key order is the usage hint's order.
- `OPTIONS` (`runCli.ts:198-209`) — the `node:util` `parseArgs` option set; `--file` and
  `--timeout` are the only `type: 'string'` options. No short options are declared.
- `FLAG_OPTION` (`runCli.ts:212-222`) — `Flags` key to CLI option name.
- `parseCli` (`runCli.ts:232-264`) — `parseArgs` in strict mode; any unknown token such as
  `--help` throws and becomes `unknown option: --help` (which is why `cuisctl --help` is exit 2).
- `runCli` (`runCli.ts:266-273`) — parse, then `json` is `parsed.json`, or
  `argv.includes('--json')` on a parse failure; then `finish(await execute(...))`.
- `execute` (`runCli.ts:276-300`) — the ordered checks: parse error, missing/unknown command,
  platform gate, flag check (`entry.accepts.includes(flag)`, line 293), name/extras, dispatch.
- `usageHint` / `usage` (`runCli.ts:312-319`) — every `usage` error built here carries
  `usage: cuisctl <start|stop|...> [--json] [name]`. Usage errors raised inside `run` input
  resolution (`commands/runInput.ts`, `usageError` at line 26) carry no hint (invariant 25).
- `renderError` (`output.ts:182-185`) prints `hint: <hint>`; `renderJson` puts it in
  `error.hint`. Neither changes.
- Run timeout limits are module constants in `commands/runInput.ts:7-8`
  (`DEFAULT_TIMEOUT_SECONDS = 60`, `MAX_TIMEOUT_SECONDS = 300`), not exported.

Rendering of results is already split out of `runCli.ts` into `output.ts` (pure functions of a
`Result`); the help text follows the same split.

## Proposed changes

### 1. Command table carries the help data (`runCli.ts`)

Extend `Command` and make it the single source of both the accepted flags and the help:

```ts
interface Command {
  /** Arguments shown in the global help's command column, e.g. '<name>', '[<name>]', '<name> ...'. */
  args: string;
  /** Arguments in the command's own usage line, when they differ from `args` (only `run`). */
  usageArgs?: string;
  /** One-line description, shared by the global and the command help. */
  summary: string;
  /** The non-global flags the command accepts, in help order, each with its description. */
  options: Partial<Record<keyof Flags, string>>;
  platformFree?: true; nameOptional?: true; maxArgs?: number; run: ...;
}
```

- `accepts` is replaced by `options`; the flag check at `runCli.ts:291-295` becomes
  `!Object.hasOwn(entry.options, flag)`. Because the same object drives the flag check and the
  `Options:` section, a flag cannot be accepted without being listed or listed without being
  accepted (invariant 21 by construction). Object key order is the fixed flag order
  (invariant 19).
- `COMMANDS` is reordered to create, status, start, stop, reset, destroy, run (invariants 15,
  16, 22); the existing comment "key order is the order shown in the usage hint" becomes "…in
  the help and the usage hint".
- Placeholders for value-taking flags: a `VALUE_PLACEHOLDER` map
  `{ file: '<path>', timeout: '<seconds>' } as const satisfies Record<Exclude<keyof Flags, BooleanFlag>, string>`
  next to `FLAG_OPTION`. The option label is `--${FLAG_OPTION[flag]}` plus
  ` ${VALUE_PLACEHOLDER[flag]}` when present (invariant 19).
- The usage line is derived:
  `cuisctl ${name} ${usageArgs ?? args}${hasOptions ? ' [options]' : ''} [--json]`. `run` sets
  `usageArgs: '<name> (<code> | --file <path> | --stdin)'`. This yields exactly the synopses of
  invariant 18.
- Table content (summaries are the global-help lines of invariant 15; every row is at most 80
  characters once aligned):

  | Command | args | options (in order) |
  |---|---|---|
  | create | `<name>` | none |
  | status | `[<name>]` | none |
  | start | `<name>` | headless "Start with no window (default: a window)", bridge "Also serve the MCP bridge on port 6789" |
  | stop | `<name>` | save "Save the image before stopping (default: not saved)" |
  | reset | `<name>` | none |
  | destroy | `<name>` | yes "Confirm the deletion, including the user files" |
  | run | `<name> ...` | file "Read the code from a file", stdin "Read the code from piped standard input", headless "Run with no window (the default)", gui "Open the window", save "Keep the changes of a passed run (default: discarded)", detach "Leave the VM running after the run", timeout "Time limit for the code, 1 to 300 seconds (default: 60)" |

- `runInput.ts` exports `DEFAULT_TIMEOUT_SECONDS` and `MAX_TIMEOUT_SECONDS`; the `run --timeout`
  description interpolates them so the stated default cannot drift from the enforced one.
- The file header comment (`runCli.ts:13-22`) lists flags per command; replace that list with a
  pointer to the table plus a short description of the help path (detected before parsing,
  bypasses `execute`).

### 2. Pure help layout (`src/help.ts`, new)

Mirrors `output.ts`: pure string functions with no knowledge of `Flags` or dispatch.

```ts
export interface HelpRow { label: string; description: string }
export function globalHelp(commands: HelpRow[]): string;
export function commandHelp(usageLine: string, summary: string, options: HelpRow[]): string;
```

- `GLOBAL_OPTIONS: HelpRow[]` (`--json` "Print the result as JSON", `-h, --help` "Show help") is
  a constant here, used by both screens (invariant 17: identical sections).
- Alignment: one column per screen, computed over every row of that screen (commands or
  options plus global options): rows are `'  ' + label.padEnd(width) + description` with
  `width = max(label length) + 3`. For the global screen the longest label is
  `status [<name>]` (15), which puts descriptions at column 20 and reproduces invariant 15
  byte for byte. For `run` the longest label is `--timeout <seconds>` (19), column 24, and the
  longest description must stay ≤ 56 characters (invariant 14) — the table above respects that.
- `globalHelp` emits `usage: cuisctl <command> [options] [--json]`, blank, `Commands:`, rows,
  blank, `Global options:`, rows, blank, `Run 'cuisctl <command> --help' for its options.`,
  trailing newline.
- `commandHelp` emits `usage: <usageLine>`, blank, summary, blank, then `Options:` + rows +
  blank only when `options` is non-empty, then `Global options:` + rows, trailing newline
  (invariant 17).

`runCli.ts` builds the rows from `COMMANDS` (label `${name} ${args}`) and from each entry's
`options`, and calls these.

### 3. Help detection before parsing (`runCli.ts`)

Two small pure scanners over raw argv, both stopping at the first `--` for option purposes:

- `helpRequested(argv)`: true when any token before the first `--` (or any token, without `--`)
  is exactly `--help` or `-h` (invariants 1–4). An option-value position does not matter:
  `run demo --file --help` is a help request.
- `namedCommand(argv)`: the first positional, scanning left to right: a token starting with `-`
  (other than `--` and bare `-`) is an option; `--file` and `--timeout` (written without `=`)
  also skip the next token, unless that token is `--`; the set of value-taking options is
  derived from `OPTIONS` entries with `type: 'string'`, not hard-coded. After `--` every token
  is positional. This matches how `parseArgs` assigns the first positional in a successful
  parse, and also works on argv that `parseArgs` would reject.

`runCli` becomes:

```ts
export async function runCli(argv, ctx) {
  if (helpRequested(argv)) {
    const command = namedCommand(argv);
    if (command === undefined) return { stdout: renderGlobalHelp(), exitCode: 0 };
    if (Object.hasOwn(COMMANDS, command)) return { stdout: renderCommandHelp(command), exitCode: 0 };
    return finish(usage(`unknown command: ${command}`), argv.includes('--json'));   // invariant 7
  }
  ...existing parse / execute / finish...
}
```

- The help branch returns before `parseCli`, the platform gate, `homeFrom`, `readStdin` or any
  command code runs, so invariants 9–11 hold structurally: no `ctx` field is read, nothing in
  the home is touched, no lock is taken, stdin is never read. It writes only to stdout; nothing
  calls `ctx.onProgress` (invariant 12).
- `--json` is not consulted on the help path (invariant 13) except for the one error case,
  where it uses the same `argv.includes('--json')` rule as today's parse failures (a help
  request always fails strict parsing, so this is the rule that already applies).
- `cuisctl` with no arguments has no help token and still reaches `missing command`
  (invariant 8).

### 4. Usage hint pointer (`runCli.ts`)

- `usageHint(command?: string)` returns
  `usage: cuisctl <${Object.keys(COMMANDS).join('|')}> [--json] [name]; run 'cuisctl ${command === undefined ? '' : command + ' '}--help' for details`.
- `usage(message, command?)` passes it through. Call sites:
  - parse failure in `execute`: `usage(parsed.error, known(namedCommand(argv)))` — so
    `cuisctl start --bogus demo` points to `cuisctl start --help` (invariant 23). `execute`
    therefore also receives `argv` (or `runCli` passes the precomputed named command).
  - `missing command`, `unknown command` (both in `execute` and in the help branch): no command
    → general pointer.
  - `unknown option` from the flag check, `missing instance name`, `too many arguments`: the
    parsed `command`, which is known at that point.
  - `known(c)` is `c` when `Object.hasOwn(COMMANDS, c)`, else `undefined`.
- `run` input usage errors keep coming from `runInput.ts` without a hint (invariant 25); nothing
  changes there besides the constant exports.
- Text and JSON renderings already carry `hint` verbatim (invariant 24); `output.ts` is untouched.

### 5. Documentation

- `cuisctl/README.md`: a `### Help` subsection under `## Commands` (after the synopsis block,
  `README.md:26-40`): `--help` / `-h`, `<command> --help`, help wins with its one exception
  (`unknown command`), exit 0, `--json` ignored, the `--` rule, nothing touched. In
  `## Output and exit codes` (`README.md:346-372`): exit code 0 row reads "ok (including help)";
  the text-errors paragraph shows the hint with its pointer, e.g.
  `hint: usage: cuisctl <create|...|run> [--json] [name]; run 'cuisctl start --help' for details`
  (invariant 26). The README synopsis block is already in the new table order; unchanged.
- `.claude/skills/cuisctl/SKILL.md`: in `## Invocation`, next to "Always add `--json`", add the
  one exception: to discover commands or flags run `cuisctl --help` or
  `cuisctl <command> --help` without `--json` (help is text only) (invariant 27).

### Tradeoffs

- Help module vs. inlining in `runCli.ts`: a separate pure `help.ts` keeps `runCli.ts` about
  parsing and dispatch, follows the `output.ts` precedent and is unit-testable on its own; the
  cost is one more file and an interface (`HelpRow`) the table has to be mapped to.
- `options` as an ordered record instead of `accepts` array + separate descriptions map: one
  structure means drift is impossible rather than merely tested; it relies on string-key
  insertion order, which is guaranteed for non-integer keys.
- Scanning argv by hand instead of adding `help`/`h` to `OPTIONS`: `parseArgs` strict mode
  would still throw on other unknown options and on `--file --help` (ambiguous value) before
  help could win, so raw-argv detection is required (as the given requirements say).

## Implementation sequence

1. cuisctl/src/commands/runInput.ts — export `DEFAULT_TIMEOUT_SECONDS` and `MAX_TIMEOUT_SECONDS`
2. cuisctl/src/help.ts and cuisctl/src/help.test.ts — `HelpRow`, `GLOBAL_OPTIONS`, `globalHelp`, `commandHelp`, alignment
3. cuisctl/src/runCli.ts — `Command` gains `args`/`usageArgs`/`summary`/`options` (replacing `accepts`), `VALUE_PLACEHOLDER`, `COMMANDS` reordered and filled in, flag check reads `options`, header comment updated
4. cuisctl/src/runCli.ts — `helpRequested`, `namedCommand`, help branch at the top of `runCli`, global and per-command help builders
5. cuisctl/src/runCli.ts — `usageHint(command?)` / `usage(message, command?)` and the call sites passing the named command
6. cuisctl/src/runCli.test.ts — help, help-wins, `--`, hint-pointer and help/accepted-flags agreement tests
7. cuisctl/src/cli.test.ts — entry-point help test through `dist/cli.js`
8. cuisctl/README.md — Help subsection, exit-code row, hint example
9. .claude/skills/cuisctl/SKILL.md — help as the exception to "always add `--json`"

## Testing and validation

Tests follow the existing Given/When/Then style in `runCli.test.ts`; contexts use
`platform: 'darwin'` unless stated, and a nonexistent `CUISCTL_HOME` under a `mkdtemp` parent
when "touches nothing" is asserted (pattern at `runCli.test.ts:247-266`). Run with
`cd cuisctl && npm run build && npm test` (the build is needed for `cli.test.ts`).

- `help.test.ts` — layout: rows aligned to `max label + 3`, `Options:` omitted for empty
  options, trailing newline, no line over 80 characters (invariants 14, 17).
- Invariant 15 — `runCli(['--help'])` and `runCli(['-h'])` stdout equals the literal block of
  invariant 15, exit 0.
- Invariant 16 — the `Commands:` rows' first words equal `Object.keys` order via the literal
  of 15 (create … run); no line of global help starts with `  --` except `--json`.
- Invariants 17, 18, 20 — for each of the seven commands, `runCli([cmd, '--help'])`: exact
  first line from invariant 18, the summary line equals its global-help line, `Options:` present
  only for start/stop/destroy/run, `Global options:` block equals the global help's. Exact
  expected text for `start` and `run` (covers placeholders and descriptions with defaults).
- Invariant 14 — for global help and all seven command helps: every line ≤ 80 characters and,
  within a screen, every row's description starts at the same column.
- Invariants 1, 2 — `-h` and `--help` give identical output; positions before/between/after
  (`['--help','start']`, `['start','--help','demo']`, `['start','demo','-h']`), repeated
  (`['-h','start','--help']`) all give `start`'s help once; `['--help=yes']` and `['-hx']` are
  `unknown option` usage errors (exit 2).
- Invariant 3 — `run demo -- --help` does not show help: with an injected `runOptions`/fake
  instance it is reached as code; at minimum assert stdout is not help and the result is not
  exit 0 help (on `platform: 'linux'` it is `unsupported_platform`, proving help was not taken).
  `status -- -h` → `invalid_name`, exit 1.
- Invariant 4 — `run demo --file --help` shows `run`'s help.
- Invariants 5, 6 — `['--json', '-h']` → global help; `['start','stop','--help']` → `start`'s help.
- Invariant 7 — `nosuch --help` and `nosuch --bogus --help` → exit 2, `error: unknown command:
  nosuch`, general hint; with `--json` a JSON error document with `kind: 'usage'`.
- Invariant 8 — existing test at `runCli.test.ts:45` keeps passing; add exact hint assertion.
- Invariant 9 — exit 0 and the command's help for: `start --bogus --help`,
  `run demo --save --detach --help`, `start --help` (no name), `create Bad_Name --help`,
  `status a b c --help`, `stop nope --help` with an empty home, and `start demo --help` on
  `platform: 'linux'`.
- Invariant 10 — `run demo --stdin --file /nonexistent --help` with a `readStdin` spy that
  throws and a nonexistent home: help shown, spy never called, home still `ENOENT`, `onProgress`
  never called. Lock: in the existing "lock is held" setup style, `start demo --help` and
  `stop demo --help` return in < 2 s with the instance lock held by another process and leave
  `snapshotDir(home)` unchanged.
- Invariant 11 — global and `start` help are identical across `platform: 'darwin'` / `'linux'`,
  `env: {}` / a `CUISCTL_HOME` with an instance (`makeLifecycleHome`).
- Invariants 12, 13 — every help case above: stdout ends with `\n`, `onProgress` uncalled; each
  help invocation with `--json` added is byte-identical to the one without.
- Invariant 21 — for each command, parse the labels of its `Options:` section; for each listed
  flag, invoke `[cmd, 'Bad_Name', flag, value?]` (value `x` for `--file`, `5` for `--timeout`)
  against a nonexistent home with a fake `readStdin`: the result is never `unknown option`.
  For every flag in the full list (`--headless --bridge --save --yes --file --timeout --gui
  --detach --stdin`) not listed, the result is exactly `unknown option: <flag>`. The global
  help's command words are each accepted (`<cmd> --help` exits 0). Agreement is also structural
  (one `options` record).
- Invariants 22, 23 — exact `hint:` lines: `[]` and `['frobnicate','demo']` → general pointer
  with the order create|status|start|stop|reset|destroy|run; `['start']` (missing name),
  `['status','a','b']` (too many), `['create','demo','--save']` (flag check) and
  `['start','--bogus','demo']` (parse-time) → `run 'cuisctl <cmd> --help' for details`.
- Invariant 24 — the same cases with `--json`: `error.hint` equals the text `hint:` value;
  `kind`, `message` and exit codes unchanged (the existing `toContain`-based hint tests at
  `runCli.test.ts:222-266` keep passing).
- Invariant 25 — `['run','demo']` (no code source) and `['run','demo','1','--timeout','0']`:
  usage error with no `hint:` line / no `error.hint`.
- Entry point (`cli.test.ts`, using `runEntry`) — invariants 10, 12: `--help` and
  `run demo --stdin --help` with `stdin: 'open-pipe'` exit 0 promptly, stdout is the help,
  stderr is empty, `CUISCTL_HOME` directory not created.
- Invariants 26, 27 — review step: README Help subsection, exit-code row and hint example;
  skill Invocation bullet. Verify live with the `run-cuisctl` skill: `node cuisctl/dist/cli.js
  --help`, `start --help`, `nosuch --help`, `start --bogus demo`.

## Risks and mitigations

- `namedCommand` diverging from `parseArgs` positional assignment (e.g. `--file=x`, bare `-`,
  `--` as an option value). Mitigation: it is only used on the help path and for the hint
  pointer on parse failures; on successful parses the parsed `command` is used. Tests cover
  `--file x` before the command and `--file=x`.
- Existing tests that assert hint text with `toContain` are unaffected; any exact-hint assertion
  elsewhere would break — `grep` shows none (`runCli.test.ts:262` uses `toContain`).
- Reordering `COMMANDS` changes the usage hint for every usage error — intended (invariant 22).

## Follow-ups

- `.claude/skills/run-cuisctl/SKILL.md` could add `--help` rows to its error-paths table for
  live verification.
- If `run --load` (branch `cuisctl-load-packages`) lands first, its entry needs `options`
  descriptions on rebase; the type change makes that a compile error, not silent drift.
