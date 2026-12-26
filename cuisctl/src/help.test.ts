import { describe, expect, it } from 'vitest';
import { commandHelp, globalHelp } from './help.js';

describe('help layout', () => {
  it('globalHelp lays out the commands and global options in one column at the longest label + 3', () => {
    // Given
    const commands = [
      { label: 'create <name>', description: 'Create it' },
      { label: 'status [<name>]', description: 'Show it' },
    ];

    // When
    const text = globalHelp(commands);

    // Then
    expect(text).toBe(
      [
        'usage: cuisctl <command> [options] [--json]',
        '',
        'Commands:',
        '  create <name>     Create it',
        '  status [<name>]   Show it',
        '',
        'Global options:',
        '  --json            Print the result as JSON',
        '  -h, --help        Show help',
        '',
        "Run 'cuisctl <command> --help' for its options.",
        '',
      ].join('\n'),
    );
  });

  it('commandHelp shows usage, summary, Options and Global options aligned over both sections', () => {
    // Given
    const options = [
      { label: '--save', description: 'Save it' },
      { label: '--timeout <seconds>', description: 'Limit it' },
    ];

    // When
    const text = commandHelp('cuisctl run <name> [options] [--json]', 'Run it', options);

    // Then
    expect(text).toBe(
      [
        'usage: cuisctl run <name> [options] [--json]',
        '',
        'Run it',
        '',
        'Options:',
        '  --save                Save it',
        '  --timeout <seconds>   Limit it',
        '',
        'Global options:',
        '  --json                Print the result as JSON',
        '  -h, --help            Show help',
        '',
      ].join('\n'),
    );
  });

  it('commandHelp omits the Options section when the command has no options of its own', () => {
    // When
    const text = commandHelp('cuisctl reset <name> [--json]', 'Reset it', []);

    // Then
    expect(text).toBe(
      [
        'usage: cuisctl reset <name> [--json]',
        '',
        'Reset it',
        '',
        'Global options:',
        '  --json       Print the result as JSON',
        '  -h, --help   Show help',
        '',
      ].join('\n'),
    );
  });
});
