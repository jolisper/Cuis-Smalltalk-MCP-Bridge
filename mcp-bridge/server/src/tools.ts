import type { CuisClient } from './cuisClient.js';
import type { VmSourceOptions } from './vmSource/resolveCommit.js';
import { createRunSmalltalkTool, type RunSmalltalkOptions } from './runSmalltalk/tool.js';
import { createVmSourceTools } from './vmSource/tools.js';

/** MCP `CallToolResult`-shaped outcome of invoking a tool's handler. */
export interface ToolCallResult {
  content: { type: 'text'; text: string }[];
  isError?: boolean;
}

/** An MCP tool: its metadata plus a handler that invokes the corresponding Cuis operation. */
export interface ToolDefinition {
  name: string;
  description: string;
  inputSchema: Record<string, unknown>;
  handler: (
    args: Record<string, unknown>,
    extra?: { signal?: AbortSignal },
  ) => Promise<ToolCallResult>;
}

interface ToolMeta {
  name: string;
  description: string;
  inputSchema: Record<string, unknown>;
}

const TOOL_METADATA: ToolMeta[] = [
  {
    name: 'list_categories',
    description: 'List all class category names in the image, sorted alphabetically.',
    inputSchema: { type: 'object', properties: {} },
  },
  {
    name: 'list_classes',
    description: 'List all class names belonging to a given category, sorted alphabetically.',
    inputSchema: {
      type: 'object',
      properties: { category: { type: 'string' } },
      required: ['category'],
    },
  },
  {
    name: 'list_protocols',
    description:
      'List the instance-side and class-side protocol names of a class, sorted alphabetically.',
    inputSchema: {
      type: 'object',
      properties: { class: { type: 'string' } },
      required: ['class'],
    },
  },
  {
    name: 'list_methods',
    description:
      'List method selectors within a given class, protocol, and side, sorted alphabetically.',
    inputSchema: {
      type: 'object',
      properties: {
        class: { type: 'string' },
        protocol: { type: 'string' },
        side: { type: 'string', enum: ['instance', 'class'] },
      },
      required: ['class', 'protocol', 'side'],
    },
  },
  {
    name: 'get_method_source',
    description: "Get a method's full source text for a given class, selector, and side.",
    inputSchema: {
      type: 'object',
      properties: {
        class: { type: 'string' },
        selector: { type: 'string' },
        side: { type: 'string', enum: ['instance', 'class'] },
      },
      required: ['class', 'selector', 'side'],
    },
  },
  {
    name: 'get_class_definition',
    description:
      "Get a class's definition: superclass, instance/class variable names, and category.",
    inputSchema: {
      type: 'object',
      properties: { class: { type: 'string' } },
      required: ['class'],
    },
  },
  {
    name: 'get_class_comment',
    description: "Get a class's comment text, or null if it has none.",
    inputSchema: {
      type: 'object',
      properties: { class: { type: 'string' } },
      required: ['class'],
    },
  },
  {
    name: 'list_senders_of',
    description:
      'List methods that reference a given selector (senders), sorted by class then side then selector.',
    inputSchema: {
      type: 'object',
      properties: { selector: { type: 'string' } },
      required: ['selector'],
    },
  },
  {
    name: 'list_implementors_of',
    description:
      'List methods that implement a given selector, sorted by class then side then selector.',
    inputSchema: {
      type: 'object',
      properties: { selector: { type: 'string' } },
      required: ['selector'],
    },
  },
  {
    name: 'get_vm_version',
    description:
      'Get the Cuis VM version string (e.g. the VMMaker.oscog-eem.NNNN build stamp).',
    inputSchema: { type: 'object', properties: {} },
  },
  {
    name: 'get_platform_name',
    description: "Get the Cuis platform name, e.g. 'Mac OS'.",
    inputSchema: { type: 'object', properties: {} },
  },
  {
    name: 'get_platform_subtype',
    description: "Get the Cuis platform subtype, e.g. 'arm64'.",
    inputSchema: { type: 'object', properties: {} },
  },
  {
    name: 'get_loaded_modules',
    description:
      'List the VM modules (plugins) as { builtin, loaded } arrays of module names, with their (i)/(e) suffix, as the VM reports them.',
    inputSchema: { type: 'object', properties: {} },
  },
  {
    name: 'read_workspace',
    description:
      'Read the shared workspace, the "Agent Workspace" window in the running image that you and the user can both edit: { open, text, revision, selection }. Includes edits the user has not saved. `selection` is the text the user has selected, or null. Everything but `open` is null if the window is not open; reading never opens it.',
    inputSchema: { type: 'object', properties: {} },
  },
  {
    name: 'write_workspace',
    description:
      'Write Smalltalk code or any other text in the shared workspace, the "Agent Workspace" window in the running image, opening it if needed. The text is only shown: it is never run, and only the user can evaluate it. The default mode, "append", adds the text at the end and takes no revision. Mode "replace" replaces the whole text, including what the user typed: call read_workspace just before and pass the revision it answers, or omit it if the workspace is not open. If the text changed meanwhile, it fails with stale_revision and nothing is written. The whole text can take up to 64 KB. Answers { created, revision }; revision is null after appending to an open workspace.',
    inputSchema: {
      type: 'object',
      properties: {
        text: { type: 'string' },
        mode: { type: 'string', enum: ['append', 'replace'] },
        revision: { type: 'string' },
      },
      required: ['text'],
    },
  },
  {
    name: 'get_ui_state',
    description:
      'Read a snapshot of what the user sees in the running image: windows, focus, selections and pane texts, up to the visibility level the user sets in the image, by default `text`. Levels, lowest first: `off` (nothing), `layout` (windows front to back, their kind, the active window and the focused pane), `context` (what each tool points at: a browser\'s category, class, side, protocol and selector; a debugger\'s error and stack frames; an inspector\'s object class and selected field; the text panes with the text selected in each, focused or not; and `selection`, the focused pane\'s selection or, when nothing has the focus, the first one in the active window, with `selection_from` naming its window and pane) and `text` (the text of each pane, unsaved edits included). Every result has `level` and `levels`; fields of higher levels are absent. You cannot change the level: if a question needs more than the current level shows, ask the user, who sets it from the World menu entry "Agent visibility". No level shows the values of objects. Nothing is executed. A browser\'s or a frame\'s `class`, `side` and `selector` can be passed to get_method_source. The whole result takes at most 64 KB; longer texts are cut and marked `truncated`.',
    inputSchema: { type: 'object', properties: {} },
  },
];

/** The most a workspace may take, in UTF-8 bytes with `\n` line ends; Cuis has the same limit. */
const MAX_WORKSPACE_BYTES = 65536;

/**
 * Checks here only what Cuis could not answer: a request far over the limit would exceed the
 * longest line it accepts. Cuis checks everything else.
 */
function refuseIfTooLarge(text: unknown): ToolCallResult | undefined {
  if (typeof text !== 'string') {
    return undefined;
  }
  const size = Buffer.byteLength(text.replace(/\r\n?/g, '\n'), 'utf8');
  if (size <= MAX_WORKSPACE_BYTES) {
    return undefined;
  }
  const message = `text is ${size} bytes; the limit is ${MAX_WORKSPACE_BYTES} bytes`;
  return { content: [{ type: 'text', text: `text_too_large: ${message}` }], isError: true };
}

/** True if `err` is an `Error` carrying a `code` property, as thrown by `CuisClient`. */
function hasErrorCode(err: unknown): err is Error & { code: string } {
  return err instanceof Error && 'code' in err;
}

/**
 * Builds the MCP tool definitions: the 16 Cuis-forwarded tools, each wired to
 * `client` via a shared handler that forwards `args` as `sendRequest` params and
 * maps any rejection to an MCP error result instead of throwing (`write_workspace` is
 * never sent twice, and not sent at all if its text is too large), followed by the
 * host-side VM-source tools and the host-side `run_smalltalk` tool. `vmSource` overrides
 * the VM-source options (tests use a temp home); `runSmalltalk` overrides the run_smalltalk
 * options (Cuis home, injectable dependencies).
 */
export function createTools(
  client: CuisClient,
  vmSource: Partial<VmSourceOptions> = {},
  runSmalltalk: Partial<RunSmalltalkOptions> = {},
): ToolDefinition[] {
  const forwarded = TOOL_METADATA.map((meta) => ({
    ...meta,
    handler: async (args: Record<string, unknown>): Promise<ToolCallResult> => {
      const isWrite = meta.name === 'write_workspace';
      const refusal = isWrite ? refuseIfTooLarge(args.text) : undefined;
      if (refusal) {
        return refusal;
      }
      try {
        const result = await client.sendRequest(meta.name, args, { resend: !isWrite });
        return { content: [{ type: 'text', text: JSON.stringify(result) }] };
      } catch (err) {
        if (hasErrorCode(err)) {
          return {
            content: [{ type: 'text', text: `${err.code}: ${err.message}` }],
            isError: true,
          };
        }
        const message = err instanceof Error ? err.message : 'Unknown error';
        return { content: [{ type: 'text', text: message }], isError: true };
      }
    },
  }));
  return [...forwarded, ...createVmSourceTools(vmSource), createRunSmalltalkTool(runSmalltalk)];
}
