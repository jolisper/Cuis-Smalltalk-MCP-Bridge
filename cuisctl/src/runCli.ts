/**
 * CLI logic, kept testable: runCli holds argv parsing, the platform gate and
 * command dispatch; cli.ts is the thin process wiring around it.
 * It reads stdin only through ctx.readStdin, and only for `run --stdin`; it
 * never rejects: every failure is a Result.
 *
 * Output contract: stdout carries exactly one document (text, or JSON with
 * `--json`); progress goes to stderr through ctx.onProgress. `--json` is
 * accepted anywhere on the command line, including on a parse failure.
 * The options terminator `--` ends option parsing, so a name starting with
 * `-` reaches name validation instead of being rejected as an unknown option.
 *
 * Flags: `--json` is global. Each COMMANDS entry's `options` record lists the
 * flags that command accepts, with their help descriptions; anything else is
 * an unknown option. The same record drives the flag check and the help, so
 * the two cannot disagree. `run` takes the code as a second positional
 * (`run <name> <code>`) unless --file or --stdin supplies it.
 * FLAG_OPTION is the single mapping from Flags keys to CLI option names.
 *
 * Help: `--help` / `-h` before the first `--` is detected on raw argv before
 * parsing and bypasses `execute`: it shows the global help, or the named
 * command's help, and touches nothing (no ctx field, no home, no stdin).
 *
 * `execute` checks in this order, and the first failure wins:
 *   1. parse: malformed argv or unknown option
 *   2. command: present and known
 *   3. platform gate: macOS-only commands fail elsewhere
 *   4. flag check: a flag the command does not accept is an unknown option
 *   5. argument validation: name present (unless optional), no extras
 *      (`run` takes one extra: the code)
 *   6. dispatch: the command's `run` does the work
 * The platform gate precedes validation so nothing runs on an unsupported
 * platform, not even name validation.
 *
 * Test seams: CUISCTL_HOME (read from ctx.env) overrides the home directory;
 * `platform`, `createOptions`, `startOptions`, `stopOptions`, `runOptions` and
 * `signal` are injected by tests (cli.ts supplies only `signal`, from
 * SIGINT/SIGTERM); `readStdin` is supplied by cli.ts and replaced by tests.
 * Only `run --stdin` reads stdin, through ctx.readStdin.
 */
import { parseArgs } from 'node:util';
import { runCreate, type CreateOptions } from './commands/create.js';
import { runStart, type StartOptions } from './commands/start.js';
import { runStop, type StopOptions } from './commands/stop.js';
import { runStatus } from './commands/status.js';
import { runReset } from './commands/reset.js';
import { runDestroy } from './commands/destroy.js';
import { runRun, type RunOptions } from './commands/run.js';
import { DEFAULT_TIMEOUT_SECONDS, MAX_TIMEOUT_SECONDS, resolveRunInput } from './commands/runInput.js';
import { errorResult } from './commands/errorResult.js';
import { CuisctlError } from './errors.js';
import { readFile } from 'node:fs/promises';
import { resolveHome } from './paths.js';
import { exitCode, renderJson, renderText, type Result } from './output.js';
import { commandHelp, globalHelp } from './help.js';

export interface CliContext {
  env: Record<string, string | undefined>;
  platform: NodeJS.Platform;
  onProgress: (message: string) => void;
  createOptions?: Partial<CreateOptions>;
  startOptions?: Partial<StartOptions>;
  stopOptions?: Partial<StopOptions>;
  runOptions?: Partial<RunOptions>;
  readStdin?: () => Promise<{ text: string; isTTY: boolean }>;
  signal?: AbortSignal;
}

interface Flags {
  headless: boolean;
  bridge: boolean;
  save: boolean;
  yes: boolean;
  gui: boolean;
  detach: boolean;
  stdin: boolean;
  file?: string;
  timeout?: string;
}

type BooleanFlag = Exclude<keyof Flags, 'file' | 'timeout'>;

/** A command's table entry: its help, the flags it accepts, whether it works off macOS, and its work. */
interface Command {
  /** Arguments shown in the global help's command column, e.g. '<name>', '[<name>]', '<name> ...'. */
  args: string;
  /** Arguments in the command's own usage line, when they differ from `args`. */
  usageArgs?: string;
  /** One-line description, shared by the global and the command help. */
  summary: string;
  /**
   * The non-global flags the command accepts (`--json` is global), in help order, each with
   * its help description. Drives both the flag check and the `Options:` help section.
   */
  options: Partial<Record<keyof Flags, string>>;
  /** Works on any platform; commands without this need macOS. */
  platformFree?: true;
  /** Receives the validated instance name (if any) and the parsed flags. */
  run: (
    name: string | undefined,
    ctx: CliContext,
    flags: Flags,
    extras: string[],
  ) => Promise<Result>;
  /** The name is optional (default: required). */
  nameOptional?: true;
  /** How many positionals beyond the name the command takes (default 0). */
  maxArgs?: number;
}

/** Declarative command table; key order is the order shown in the help and the usage hint. */
const COMMANDS: Record<string, Command> = {
  create: {
    args: '<name>',
    summary: 'Create a stopped instance from the base image',
    options: {},
    run: async (name, ctx) =>
      runCreate({
        home: homeFrom(ctx),
        name: name as string,
        onProgress: ctx.onProgress,
        ...ctx.createOptions,
      }),
  },
  status: {
    args: '[<name>]',
    summary: 'Show the home and instance states',
    options: {},
    platformFree: true,
    nameOptional: true,
    run: async (name, ctx) =>
      runStatus({ home: homeFrom(ctx), ...(name !== undefined ? { name } : {}) }),
  },
  start: {
    args: '<name>',
    summary: 'Start an instance',
    options: {
      headless: 'Start with no window (default: a window)',
      bridge: 'Also serve the MCP bridge on port 6789',
    },
    run: async (name, ctx, flags) =>
      runStart({
        home: homeFrom(ctx),
        name: name as string,
        headless: flags.headless,
        bridge: flags.bridge,
        onProgress: ctx.onProgress,
        ...ctx.startOptions,
      }),
  },
  stop: {
    args: '<name>',
    summary: 'Stop an instance',
    options: { save: 'Save the image before stopping (default: not saved)' },
    run: async (name, ctx, flags) =>
      runStop({ home: homeFrom(ctx), name: name as string, save: flags.save, ...ctx.stopOptions }),
  },
  reset: {
    args: '<name>',
    summary: 'Restore an instance to the base image',
    options: {},
    run: async (name, ctx) => runReset({ home: homeFrom(ctx), name: name as string }),
  },
  destroy: {
    args: '<name>',
    summary: 'Delete an instance',
    options: { yes: 'Confirm the deletion, including the user files' },
    run: async (name, ctx, flags) =>
      runDestroy({ home: homeFrom(ctx), name: name as string, yes: flags.yes }),
  },
  run: {
    args: '<name> ...',
    usageArgs: '<name> (<code> | --file <path> | --stdin)',
    summary: 'Evaluate Smalltalk code in an instance',
    options: {
      file: 'Read the code from a file',
      stdin: 'Read the code from piped standard input',
      headless: 'Run with no window (the default)',
      gui: 'Open the window',
      save: 'Keep the changes of a passed run (default: discarded)',
      detach: 'Leave the VM running after the run',
      timeout: `Time limit for the code, 1 to ${MAX_TIMEOUT_SECONDS} seconds (default: ${DEFAULT_TIMEOUT_SECONDS})`,
    },
    maxArgs: 1,
    run: handleRun,
  },
};

/** The `run` command: resolves code and timeout from the inputs, then runs the code in the instance. */
async function handleRun(
  name: string | undefined,
  ctx: CliContext,
  flags: Flags,
  extras: string[],
): Promise<Result> {
  try {
    const { code, timeoutSeconds } = await resolveRunInput(
      {
        ...(extras[0] === undefined ? {} : { code: extras[0] }),
        stdin: flags.stdin,
        headless: flags.headless,
        gui: flags.gui,
        save: flags.save,
        detach: flags.detach,
        ...(flags.file === undefined ? {} : { file: flags.file }),
        ...(flags.timeout === undefined ? {} : { timeout: flags.timeout }),
      },
      {
        readStdin:
          ctx.readStdin ??
          (async () => {
            throw new CuisctlError('usage', 'stdin is not available');
          }),
        readFile: (path) => readFile(path, 'utf8'),
      },
    );
    return await runRun({
      home: homeFrom(ctx),
      name: name as string,
      code,
      timeoutSeconds,
      headless: !flags.gui,
      save: flags.save,
      detach: flags.detach,
      onProgress: ctx.onProgress,
      ...(ctx.signal === undefined ? {} : { signal: ctx.signal }),
      ...ctx.runOptions,
    });
  } catch (error) {
    return errorResult(error);
  }
}

const OPTIONS = {
  json: { type: 'boolean' },
  headless: { type: 'boolean' },
  bridge: { type: 'boolean' },
  save: { type: 'boolean' },
  yes: { type: 'boolean' },
  file: { type: 'string' },
  timeout: { type: 'string' },
  gui: { type: 'boolean' },
  detach: { type: 'boolean' },
  stdin: { type: 'boolean' },
} as const;

/** The one place mapping each Flags key to its CLI option name (kebab-case). */
const FLAG_OPTION = {
  headless: 'headless',
  bridge: 'bridge',
  save: 'save',
  yes: 'yes',
  gui: 'gui',
  detach: 'detach',
  stdin: 'stdin',
  file: 'file',
  timeout: 'timeout',
} as const satisfies Record<keyof Flags, keyof typeof OPTIONS>;

/** The help placeholder for each value-taking flag's value. */
const VALUE_PLACEHOLDER = {
  file: '<path>',
  timeout: '<seconds>',
} as const satisfies Record<Exclude<keyof Flags, BooleanFlag>, string>;

interface ParsedCli {
  command?: string;
  args: string[];
  json: boolean;
  flags: Flags;
}

/** Pure argv parsing: the command (first positional), its arguments and flags, or an error message. */
function parseCli(argv: string[]): ParsedCli | { error: string } {
  try {
    const { positionals, values } = parseArgs({
      args: argv,
      allowPositionals: true,
      strict: true,
      options: OPTIONS,
    });
    const [command, ...args] = positionals;
    const on = (flag: BooleanFlag): boolean => values[FLAG_OPTION[flag]] === true;
    const file = values[FLAG_OPTION.file];
    const timeout = values[FLAG_OPTION.timeout];
    return {
      ...(command !== undefined ? { command } : {}),
      args,
      json: values.json === true,
      flags: {
        headless: on('headless'),
        bridge: on('bridge'),
        save: on('save'),
        yes: on('yes'),
        gui: on('gui'),
        detach: on('detach'),
        stdin: on('stdin'),
        ...(file !== undefined ? { file } : {}),
        ...(timeout !== undefined ? { timeout } : {}),
      },
    };
  } catch (error) {
    const option = error instanceof Error ? /'(-[^']*)'/.exec(error.message)?.[1] : undefined;
    return { error: option !== undefined ? `unknown option: ${option}` : 'invalid arguments' };
  }
}

export async function runCli(
  argv: string[],
  ctx: CliContext,
): Promise<{ stdout: string; exitCode: number }> {
  if (helpRequested(argv)) {
    const command = namedCommand(argv);
    if (command === undefined) return { stdout: renderGlobalHelp(), exitCode: 0 };
    if (Object.hasOwn(COMMANDS, command)) return { stdout: renderCommandHelp(command), exitCode: 0 };
    return finish(usage(`unknown command: ${command}`), argv.includes('--json'));
  }
  const parsed = parseCli(argv);
  const json = 'error' in parsed ? argv.includes('--json') : parsed.json;
  return finish(await execute(parsed, argv, ctx), json);
}

/** Whether argv asks for help: the exact token `--help` or `-h` before the first `--`. */
function helpRequested(argv: string[]): boolean {
  const end = argv.indexOf('--');
  return (end === -1 ? argv : argv.slice(0, end)).some((token) => token === '--help' || token === '-h');
}

/** The `cuisctl --help` text, built from the command table. */
function renderGlobalHelp(): string {
  return globalHelp(
    Object.entries(COMMANDS).map(([name, entry]) => ({
      label: `${name} ${entry.args}`,
      description: entry.summary,
    })),
  );
}

/** Options that take a value (written `--opt value`, the value is the next token). */
const VALUE_OPTIONS = new Set(
  Object.entries(OPTIONS)
    .filter(([, option]) => option.type === 'string')
    .map(([name]) => `--${name}`),
);

/**
 * The named command: the first positional of argv, found as parseArgs would on a valid
 * command line, but on any argv. Options are skipped, a value-taking option also skips
 * its value (unless that is `--`), and after `--` every token is positional.
 */
function namedCommand(argv: string[]): string | undefined {
  for (let i = 0; i < argv.length; i++) {
    const token = argv[i];
    if (token === '--') return argv[i + 1];
    if (token === '-' || !token.startsWith('-')) return token;
    if (VALUE_OPTIONS.has(token) && argv[i + 1] !== '--') i++;
  }
  return undefined;
}

/** The `cuisctl <command> --help` text, built from the command's table entry. */
function renderCommandHelp(command: string): string {
  const entry = COMMANDS[command];
  const flags = Object.keys(entry.options) as (keyof Flags)[];
  const options = flags.map((flag) => ({
    label:
      `--${FLAG_OPTION[flag]}` +
      (Object.hasOwn(VALUE_PLACEHOLDER, flag) ? ` ${VALUE_PLACEHOLDER[flag as keyof typeof VALUE_PLACEHOLDER]}` : ''),
    description: entry.options[flag] as string,
  }));
  const usageLine = `cuisctl ${command} ${entry.usageArgs ?? entry.args}${flags.length > 0 ? ' [options]' : ''} [--json]`;
  return commandHelp(usageLine, entry.summary, options);
}

/** Computes the Result for a parsed command line: a parse error, a usage error or a handler's outcome. */
async function execute(
  parsed: ParsedCli | { error: string },
  argv: string[],
  ctx: CliContext,
): Promise<Result> {
  if ('error' in parsed) return usage(parsed.error, known(namedCommand(argv)));
  const { command, args, flags } = parsed;
  if (command === undefined) return usage('missing command');
  const entry = Object.hasOwn(COMMANDS, command) ? COMMANDS[command] : undefined;
  if (entry === undefined) return usage(`unknown command: ${command}`);
  if (ctx.platform !== 'darwin' && entry.platformFree !== true) {
    return {
      ok: false,
      error: {
        kind: 'unsupported_platform',
        message: `cuisctl needs macOS (this is ${ctx.platform})`,
      },
    };
  }
  const rejected = (Object.keys(flags) as (keyof Flags)[]).find(
    (flag) =>
      flags[flag] !== undefined && flags[flag] !== false && !Object.hasOwn(entry.options, flag),
  );
  if (rejected !== undefined) return usage(`unknown option: --${FLAG_OPTION[rejected]}`, command);
  const [name, ...extras] = args;
  if (name === undefined && entry.nameOptional !== true) return usage('missing instance name', command);
  if (extras.length > (entry.maxArgs ?? 0)) return usage('too many arguments', command);
  return entry.run(name, ctx, flags, extras);
}

/** The cuisctl home directory: CUISCTL_HOME from the context env, else the default. */
function homeFrom(ctx: CliContext): string {
  return ctx.env.CUISCTL_HOME ?? resolveHome();
}

/** Renders a Result into the CLI's stdout text and process exit code. */
function finish(result: Result, json: boolean): { stdout: string; exitCode: number } {
  return { stdout: json ? renderJson(result) : renderText(result), exitCode: exitCode(result) };
}

/** `command` when it is a known command, else undefined. */
function known(command: string | undefined): string | undefined {
  return command !== undefined && Object.hasOwn(COMMANDS, command) ? command : undefined;
}

/** The usage hint, pointing to the help of `command` when given, else to the global help. */
function usageHint(command?: string): string {
  const help = command === undefined ? 'cuisctl --help' : `cuisctl ${command} --help`;
  return `usage: cuisctl <${Object.keys(COMMANDS).join('|')}> [--json] [name]; run '${help}' for details`;
}

/** A failed Result of kind 'usage' carrying the standard usage hint. */
function usage(message: string, command?: string): Result {
  return { ok: false, error: { kind: 'usage', message, hint: usageHint(command) } };
}
