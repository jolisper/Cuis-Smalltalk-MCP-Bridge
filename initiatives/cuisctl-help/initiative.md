# cuisctl-help

## Problem

`cuisctl` cannot describe itself. `--help` and `-h` are not known options, so `cuisctl --help` fails as a `usage` error with exit code 2. The only built-in guidance is the one-line hint `usage: cuisctl <start|stop|…> [--json] [name]`, which names the commands but none of their flags.

To learn which flags a command takes, a person or an agent has to read the README or `src/runCli.ts`. As commands gain options, the gap between what the CLI accepts and what it can tell its user keeps growing.

## Goals

- Let a user discover every `cuisctl` command, and what each one is for, from the CLI itself.
- Let a user discover the flags a single command accepts, and what each one does, from the CLI itself.
- Make asking for help always succeed, whatever else is on the command line, except when the command named does not exist.
- Point users who hit a `usage` error toward help.
- Keep help and the flags the CLI actually accepts from drifting apart.
- Document help in the `cuisctl` README and the `cuisctl` skill.

## Non-goals

- A `cuisctl help <command>` subcommand.
- Help in JSON.
- Man pages and shell completion.
- Other changes to the existing `usage` error besides the help pointer.

## Scope

Small and limited to `cuisctl`: argument parsing and dispatch in `runCli.ts`, a short description for each command and flag in the command table, tests, the README and the `cuisctl` skill. Nothing in the MCP bridge or the Cuis image changes.

## Given requirements

- cuisctl --help / -h prints a list of commands, each with a one-line description, then the global options (--json, -h/--help), then a pointer to per-command help. Flags appear only in per-command help:

  ```
  usage: cuisctl <command> [options] [--json]

  Commands:
    create <name>     Create a stopped instance from the base image
    status [<name>]   Show the home and instance states
    start <name>      Start an instance
    stop <name>       Stop an instance
    reset <name>      Restore an instance to the base image
    destroy <name>    Delete an instance
    run <name> ...    Evaluate Smalltalk code in an instance

  Global options:
    --json            Print the result as JSON
    -h, --help        Show help

  Run 'cuisctl <command> --help' for its options.
  ```
- cuisctl <command> --help / -h prints that command's synopsis and the flags it accepts, each with a one-line description.
- Help prints as plain text on stdout and exits 0. --json is ignored when help is shown.
- Help always wins. If --help or -h is present, help is shown and cuisctl exits 0, even with unknown flags, extra arguments, a missing name or an unsupported platform. Help is detected in raw argv before parsing. Tokens after -- don't count, so run demo -- --help evaluates the code --help.
- Unknown command stays an error. cuisctl nosuch --help is a usage error (unknown command: nosuch, exit 2). This is the only case where help doesn't win.
- Usage hint points to help. The existing usage hint gets run 'cuisctl --help' for details appended, or cuisctl <command> --help when the command is known. The JSON hint changes too.
- Help never needs an instance name or the cuisctl home, and it touches nothing.
- The help text comes from the command table in runCli.ts, so the accepted flags and the help can't drift apart.
- Update the README and the cuisctl skill.
