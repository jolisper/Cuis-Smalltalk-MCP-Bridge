# cuisctl-help — functional spec

## Summary

`cuisctl` describes itself. `cuisctl --help` lists its commands; `cuisctl <command> --help`
shows one command's synopsis and flags. A `usage` error points to help. The consumer is a CLI
user or an agent driving `cuisctl`.

Terms: the **named command** is the first positional argument of the command line, found as in
a normal invocation: an option and the value of a value-taking option (`--file <path>`,
`--timeout <seconds>`) are not positionals; any other option is taken to have no value.
**Help is requested** when the exact token `--help` or `-h` appears before the first `--`
(or anywhere, when there is no `--`).

## Behavior

### Requesting help

1. Only the exact tokens `--help` and `-h` request help. `--help=yes`, `-hx` and similar tokens
   are ordinary unknown options (`usage` error), as today.
2. `--help` and `-h` behave identically and may appear anywhere before `--`: before, between or
   after the command and its arguments. Several of them show help once.
3. Tokens after `--` never request help: `cuisctl run demo -- --help` evaluates the code
   `--help`, and `cuisctl status -- -h` validates `-h` as an instance name (`invalid_name`).
4. A help token is still a help request where it would otherwise be an option's value:
   `cuisctl run demo --file --help` shows `run`'s help.
5. When help is requested and there is no named command, the global help is shown.
6. When help is requested and the named command exists, that command's help is shown. Only the
   named command counts: `cuisctl start stop --help` shows `start`'s help.
7. When help is requested and the named command does not exist, the result is a `usage` error
   `unknown command: <command>`, exit 2, with the usage hint of invariant 22. This holds whatever
   else is on the command line (`cuisctl nosuch --bogus --help` is `unknown command: nosuch`).
   It is the only case where a help request does not show help. `--json` applies to this error
   as to any other error.
8. `cuisctl` with no arguments is unchanged: a `usage` error `missing command` (exit 2), not help.

### Help always wins

9. When help is shown, `cuisctl` exits 0, even with unknown options, conflicting options (for
   example `run demo --save --detach --help`), a missing or invalid instance name, too many
   arguments, a non-existent instance, or a macOS-only command on another platform.
10. Help touches nothing: it needs no instance name and no `cuisctl` home, creates or prepares
    nothing, downloads nothing, takes no lock (so it works while another command holds one),
    starts or signals no process, reads no `--file` and never reads standard input (even with
    `--stdin`).
11. Help output depends only on the command line: it is the same on every platform (macOS-only
    commands are listed everywhere), with or without a home, a `CUISCTL_HOME`, or instances.

### Output format

12. Help is plain text on stdout, ending with a newline. Nothing is written to stderr.
13. `--json` is ignored when help is shown: the output is byte-for-byte the same with or
    without it.
14. In every help screen, option and command names are left-aligned in one column and their
    descriptions start in a second, common column. Each description is one line. No line is
    longer than 80 characters.

### Global help

15. `cuisctl --help` prints exactly:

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

16. Every command `cuisctl` accepts is listed, in the order above, and nothing else. No
    command-specific flag appears in the global help.

### Per-command help

17. `cuisctl <command> --help` prints, in this order: a `usage:` line with the command's
    synopsis; a blank line; the command's one-line description (the same as in the global help);
    an `Options:` section listing the command's own flags; a `Global options:` section identical
    to the global help's. Sections are separated by one blank line. A command with no flags of
    its own (`create`, `status`, `reset`) has no `Options:` section.
18. Synopses:

    ```
    usage: cuisctl create <name> [--json]
    usage: cuisctl status [<name>] [--json]
    usage: cuisctl start <name> [options] [--json]
    usage: cuisctl stop <name> [options] [--json]
    usage: cuisctl reset <name> [--json]
    usage: cuisctl destroy <name> [options] [--json]
    usage: cuisctl run <name> (<code> | --file <path> | --stdin) [options] [--json]
    ```

19. A value-taking flag is shown with its placeholder (`--file <path>`, `--timeout <seconds>`).
    Flags are listed in one fixed order per command, the same on every invocation.
20. Each flag's description is specific to its command and states the default when the flag
    changes one. At least:
    - `start --headless`: start with no window (default: a window); `start --bridge`: also
      serve the MCP bridge on port 6789.
    - `stop --save`: save the image before stopping (default: not saved).
    - `destroy --yes`: confirm the deletion, including the user files.
    - `run --file <path>` / `--stdin`: read the code from a file / from piped standard input;
      `run --headless`: no window (the default); `run --gui`: open the window;
      `run --save`: keep the changes of a passed run; `run --detach`: leave the VM running;
      `run --timeout <seconds>`: limit for the code, 1 to 300, default 60.

### Help matches what the CLI accepts

21. For every command, the flags listed in its help are exactly the flags it accepts: each
    listed flag is accepted by that command (never an `unknown option` error), and each flag
    the command rejects as an `unknown option` is not listed. The commands in the global help are
    exactly the commands `cuisctl` accepts. Adding, removing or renaming a command or flag
    changes the help with it.

### Usage hint points to help

22. The usage hint carried by `usage` errors becomes
    `usage: cuisctl <create|status|start|stop|reset|destroy|run> [--json] [name]; run 'cuisctl --help' for details`.
    The command list follows the global help's order.
23. When the command line names an existing command, the pointer names it instead:
    `...; run 'cuisctl <command> --help' for details`. This covers `missing instance name`,
    `too many arguments` and `unknown option` errors, including an unknown option detected
    before the command is known (`cuisctl start --bogus demo` points to `cuisctl start --help`).
    `missing command` and `unknown command` use the general pointer.
24. The `--json` error document carries the same text in `error.hint`. Text mode prints it on
    the `hint:` line. Messages, kinds and exit codes of `usage` errors are unchanged.
25. `usage` errors that carry no hint today (the `run` input errors, such as no code source or a
    bad `--timeout`) still carry none.

### Documentation

26. The `cuisctl` README documents `--help` / `-h` and `<command> --help`, the help-wins rule
    and its one exception, that help exits 0 and ignores `--json`, the `--` rule, and the help
    pointer in the usage hint; its exit code table counts help as 0.
27. The `cuisctl` skill tells the agent to use `cuisctl --help` or `cuisctl <command> --help`
    to discover commands and flags, without `--json` (help is text only), as the one exception
    to "always add `--json`".
