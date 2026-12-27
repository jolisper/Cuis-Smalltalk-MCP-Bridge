/**
 * Help text layout: pure string functions of rows, mirroring output.ts.
 * Knows nothing of flags or dispatch; runCli.ts builds the rows from its command table.
 *
 * Each screen aligns all its rows (commands or options, plus the global options) in one
 * column: two spaces, the label padded to the longest label + 3, then the description.
 */

export interface HelpRow {
  label: string;
  description: string;
}

/** The options every command accepts, shown identically on every help screen. */
export const GLOBAL_OPTIONS: HelpRow[] = [
  { label: '--json', description: 'Print the result as JSON' },
  { label: '-h, --help', description: 'Show help' },
];

function section(title: string, rows: HelpRow[], width: number): string[] {
  return [title, ...rows.map((row) => `  ${row.label.padEnd(width)}${row.description}`), ''];
}

function columnWidth(rows: HelpRow[]): number {
  return Math.max(...rows.map((row) => row.label.length)) + 3;
}

/** The `cuisctl --help` screen. */
export function globalHelp(commands: HelpRow[]): string {
  const width = columnWidth([...commands, ...GLOBAL_OPTIONS]);
  return [
    'usage: cuisctl <command> [options] [--json]',
    '',
    ...section('Commands:', commands, width),
    ...section('Global options:', GLOBAL_OPTIONS, width),
    "Run 'cuisctl <command> --help' for its options.",
    '',
  ].join('\n');
}

/** The `cuisctl <command> --help` screen. */
export function commandHelp(usageLine: string, summary: string, options: HelpRow[]): string {
  const width = columnWidth([...options, ...GLOBAL_OPTIONS]);
  return [
    `usage: ${usageLine}`,
    '',
    summary,
    '',
    ...(options.length > 0 ? section('Options:', options, width) : []),
    ...section('Global options:', GLOBAL_OPTIONS, width),
  ].join('\n');
}
