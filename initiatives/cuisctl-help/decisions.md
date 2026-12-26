# Automatic decisions: cuisctl-help

Choices the pipeline made without asking. To change one, cite its line and ask.

## spec-initiative
- Order in which help lists the commands → lifecycle order shown in the given global help (create, status, start, stop, reset, destroy, run), by reordering the command table, so the usage hint's command list follows the same order (default)
- Base branch → `origin/main` as the skill prescribes, so `run --load` (still unmerged on `cuisctl-load-packages`) is not in this branch's command table or help (default)

## spec-functional
- How the command is identified when help is requested (and for the hint pointer) → the first positional as in a normal invocation, skipping values of `--file`/`--timeout`; positionals after `--` still count (prior)
- Which tokens request help → only the exact tokens `--help` and `-h`; `--help=x`, `-hx` stay unknown options (default)
- Help token in an option-value position (`run demo --file --help`) → still a help request (prior)
- `cuisctl` with no arguments → unchanged `missing command` usage error, not help (prior)
- `--json` on the `unknown command` error of a help request → applies, JSON error document (prior)
- Help request with an unknown command plus other errors → `unknown command` wins (default)
- Help output streams → stdout only, nothing on stderr (prior)
- Per-command help layout → usage line, description, `Options:` (omitted when none), `Global options:` (default)
- Per-command synopses → those of the README, with `[options]` for commands with flags and `(<code> | --file <path> | --stdin)` for `run` (prior)
- Flag order in per-command help → one fixed order per command, left to the technical spec (default)
- Flag descriptions → per command, stating the default when the flag changes one (default)
- Help line width → at most 80 characters, descriptions in one aligned column (default)
- Format of the hint pointer → appended to the usage hint as `; run 'cuisctl [<command> ]--help' for details` (default)
- Which errors get the per-command pointer → usage errors carrying the usage hint whose command line names an existing command, including parse-time unknown options; `missing command` and `unknown command` get the general one (default)
- `run` input usage errors (no hint today) → still no hint (prior)
- Skill change → help is the one exception to "always add `--json`" (default)

## spec-technical
- Where help text is laid out → new pure `cuisctl/src/help.ts`, following the `output.ts` split; `runCli.ts` keeps the table and argv scanning (prior)
- How flags and their descriptions are stored → `accepts` array replaced by an ordered `options: Partial<Record<keyof Flags, string>>` per command, driving both the flag check and `Options:` (prior)
- Flag order in per-command help → start: headless, bridge; run: file, stdin, headless, gui, save, detach, timeout (functional-spec invariant 20 order) (prior)
- Exact flag descriptions → as listed in the technical spec table, e.g. `run --save` "Keep the changes of a passed run (default: discarded)" (default)
- `run --timeout` default/limit in help → interpolated from newly exported `DEFAULT_TIMEOUT_SECONDS` / `MAX_TIMEOUT_SECONDS` in `runInput.ts` (default)
- Help column alignment → per screen, longest label + 3 spaces, over all sections of that screen (reproduces the given global help at column 20) (prior)
- Usage line derivation → `cuisctl <cmd> <usageArgs ?? args>[ [options]] [--json]`, `[options]` added when the command has flags (prior)
- Value-taking option followed by `--` when finding the named command → `--` is not consumed as the value (default)
- `--json` detection for the help-path `unknown command` error → `argv.includes('--json')`, the existing parse-failure rule (prior)

## spec-implement-lite
- Uncommitted initiative files at start → proceed (auto mode) (default)
- Phase 3 (table refactor) classified as Scaffold, verified by the existing suite staying green; the hint-order change it causes is tested in phase 5 (default)
- How `execute` gets the named command for parse-failure hints → `execute` receives `argv` and calls `known(namedCommand(argv))` (default)
- Bare `-` when finding the named command → a positional, as parseArgs treats it (default)
- Tests for documentation invariants 26 and 27 → none; reviewed instead, as the technical spec's review step says (default)
- Commit split → one feature commit (code + tests), one docs commit (README + skill), one for the initiative files (default)
