import { mkdtempSync, readdirSync, rmSync } from 'node:fs';
import * as net from 'node:net';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { describe, it, expect, afterEach, vi } from 'vitest';
import { createTools } from './tools.js';
import { CuisClient } from './cuisClient.js';
import { coreInterp, plugin } from './vmSource/testSupport/fixtures.js';
import { createHarness, type Harness } from './vmSource/testSupport/harness.js';

describe('createTools', () => {
  it('returns a list_categories tool whose handler resolves with the categories as MCP text content', async () => {
    // Given a fake CuisClient whose sendRequest resolves with a canned list of categories
    const fakeClient = {
      sendRequest: async () => ['Kernel-Objects', 'Collections'],
    } as unknown as CuisClient;

    // When creating the tools and invoking the list_categories tool's handler
    const tools = createTools(fakeClient);
    const listCategoriesTool = tools.find((tool) => tool.name === 'list_categories');
    const result = await listCategoriesTool!.handler({});

    // Then it returns a CallToolResult-shaped object containing the categories as text
    expect(result).toEqual({
      content: [{ type: 'text', text: JSON.stringify(['Kernel-Objects', 'Collections']) }],
    });
  });

  it('returns a list_senders_of tool whose handler resolves with the senders as MCP text content', async () => {
    // Given a fake CuisClient whose sendRequest resolves with a canned list of method references
    const senders = [
      { class: 'Foo', selector: 'bar', side: 'instance' },
      { class: 'Foo', selector: 'baz', side: 'class' },
    ];
    const fakeClient = {
      sendRequest: async () => senders,
    } as unknown as CuisClient;

    // When creating the tools and invoking the list_senders_of tool's handler
    const tools = createTools(fakeClient);
    const listSendersOfTool = tools.find((tool) => tool.name === 'list_senders_of');
    const result = await listSendersOfTool!.handler({ selector: 'bar' });

    // Then it returns a CallToolResult-shaped object containing the senders as text
    expect(result).toEqual({
      content: [{ type: 'text', text: JSON.stringify(senders) }],
    });
  });

  it('returns a list_implementors_of tool whose handler resolves with the implementors as MCP text content', async () => {
    // Given a fake CuisClient whose sendRequest resolves with a canned list of method references
    const implementors = [
      { class: 'Foo', selector: 'bar', side: 'instance' },
      { class: 'Qux', selector: 'bar', side: 'class' },
    ];
    const fakeClient = {
      sendRequest: async () => implementors,
    } as unknown as CuisClient;

    // When creating the tools and invoking the list_implementors_of tool's handler
    const tools = createTools(fakeClient);
    const listImplementorsOfTool = tools.find((tool) => tool.name === 'list_implementors_of');
    const result = await listImplementorsOfTool!.handler({ selector: 'bar' });

    // Then it returns a CallToolResult-shaped object containing the implementors as text
    expect(result).toEqual({
      content: [{ type: 'text', text: JSON.stringify(implementors) }],
    });
  });

  it('returns a get_vm_version tool whose handler forwards an empty args object and resolves with the version as MCP text content', async () => {
    // Given a fake CuisClient whose sendRequest records calls and resolves with a canned VM version
    const calls: Array<[string, unknown]> = [];
    const fakeClient = {
      sendRequest: async (method: string, args: unknown) => {
        calls.push([method, args]);
        return 'VMMaker.oscog-eem.3738 (placeholder)';
      },
    } as unknown as CuisClient;

    // When creating the tools and invoking the get_vm_version tool's handler with {}
    const tools = createTools(fakeClient);
    const getVmVersionTool = tools.find((tool) => tool.name === 'get_vm_version');
    const result = await getVmVersionTool!.handler({});

    // Then sendRequest was called exactly once with ('get_vm_version', {}) and the version is returned as JSON text
    expect(calls).toEqual([['get_vm_version', {}]]);
    expect(result).toEqual({
      content: [{ type: 'text', text: JSON.stringify('VMMaker.oscog-eem.3738 (placeholder)') }],
    });
  });

  it('returns a get_platform_name tool whose handler forwards an empty args object and resolves with the platform name as MCP text content', async () => {
    // Given a fake CuisClient whose sendRequest records calls and resolves with a canned platform name
    const calls: Array<[string, unknown]> = [];
    const fakeClient = {
      sendRequest: async (method: string, args: unknown) => {
        calls.push([method, args]);
        return 'Mac OS';
      },
    } as unknown as CuisClient;

    // When creating the tools and invoking the get_platform_name tool's handler with {}
    const tools = createTools(fakeClient);
    const getPlatformNameTool = tools.find((tool) => tool.name === 'get_platform_name');
    const result = await getPlatformNameTool!.handler({});

    // Then sendRequest was called exactly once with ('get_platform_name', {}) and the name is returned as JSON text
    expect(calls).toEqual([['get_platform_name', {}]]);
    expect(result).toEqual({
      content: [{ type: 'text', text: JSON.stringify('Mac OS') }],
    });
  });

  it('returns a get_platform_subtype tool whose handler forwards an empty args object and resolves with the platform subtype as MCP text content', async () => {
    // Given a fake CuisClient whose sendRequest records calls and resolves with a canned platform subtype
    const calls: Array<[string, unknown]> = [];
    const fakeClient = {
      sendRequest: async (method: string, args: unknown) => {
        calls.push([method, args]);
        return 'arm64';
      },
    } as unknown as CuisClient;

    // When creating the tools and invoking the get_platform_subtype tool's handler with {}
    const tools = createTools(fakeClient);
    const getPlatformSubtypeTool = tools.find((tool) => tool.name === 'get_platform_subtype');
    const result = await getPlatformSubtypeTool!.handler({});

    // Then sendRequest was called exactly once with ('get_platform_subtype', {}) and the subtype is returned as JSON text
    expect(calls).toEqual([['get_platform_subtype', {}]]);
    expect(result).toEqual({
      content: [{ type: 'text', text: JSON.stringify('arm64') }],
    });
  });

  it('returns a get_loaded_modules tool whose handler forwards an empty args object and resolves with the builtin and loaded module lists as MCP text content', async () => {
    // Given a fake CuisClient whose sendRequest records calls and resolves with canned module lists
    const calls: Array<[string, unknown]> = [];
    const modules = { builtin: ['ModuleA (i)'], loaded: ['ModuleB (e)'] };
    const fakeClient = {
      sendRequest: async (method: string, args: unknown) => {
        calls.push([method, args]);
        return modules;
      },
    } as unknown as CuisClient;

    // When creating the tools and invoking the get_loaded_modules tool's handler with {}
    const tools = createTools(fakeClient);
    const getLoadedModulesTool = tools.find((tool) => tool.name === 'get_loaded_modules');
    const result = await getLoadedModulesTool!.handler({});

    // Then sendRequest was called exactly once with ('get_loaded_modules', {}) and the modules are returned as JSON text
    expect(calls).toEqual([['get_loaded_modules', {}]]);
    expect(result).toEqual({
      content: [{ type: 'text', text: JSON.stringify(modules) }],
    });
  });

  it('returns an MCP error result when sendRequest rejects with a coded error, instead of throwing', async () => {
    // Given a fake CuisClient whose sendRequest rejects with a structured not_found error
    const fakeClient = {
      sendRequest: async () => {
        const error = new Error('Class Foo not found') as Error & { code: string };
        error.code = 'not_found';
        throw error;
      },
    } as unknown as CuisClient;

    // When creating the tools and invoking the list_classes tool's handler
    const tools = createTools(fakeClient);
    const listClassesTool = tools.find((tool) => tool.name === 'list_classes');
    const result = await listClassesTool!.handler({ category: 'Nonexistent' });

    // Then it returns an MCP error result carrying the code and message, not a thrown rejection
    expect(result).toEqual({
      content: [{ type: 'text', text: 'not_found: Class Foo not found' }],
      isError: true,
    });
  });

  it('returns an MCP error result starting with protocol_mismatch: when get_vm_version rejects with a protocol_mismatch error', async () => {
    // Given a fake CuisClient whose sendRequest rejects with a structured protocol_mismatch error
    const fakeClient = {
      sendRequest: async () => {
        const error = new Error('bridge protocol version differs') as Error & { code: string };
        error.code = 'protocol_mismatch';
        throw error;
      },
    } as unknown as CuisClient;

    // When creating the tools and invoking the get_vm_version tool's handler with {}
    const tools = createTools(fakeClient);
    const getVmVersionTool = tools.find((tool) => tool.name === 'get_vm_version');
    const result = await getVmVersionTool!.handler({});

    // Then it returns an MCP error result whose text starts with the code
    expect(result.isError).toBe(true);
    expect(result.content[0].text.startsWith('protocol_mismatch:')).toBe(true);
  });

  it('returns an MCP error result starting with unreachable: when get_vm_version rejects with an unreachable error', async () => {
    // Given a fake CuisClient whose sendRequest rejects with a structured unreachable error
    const fakeClient = {
      sendRequest: async () => {
        const error = new Error('cannot reach Cuis image') as Error & { code: string };
        error.code = 'unreachable';
        throw error;
      },
    } as unknown as CuisClient;

    // When creating the tools and invoking the get_vm_version tool's handler with {}
    const tools = createTools(fakeClient);
    const getVmVersionTool = tools.find((tool) => tool.name === 'get_vm_version');
    const result = await getVmVersionTool!.handler({});

    // Then it returns an MCP error result whose text starts with the code
    expect(result.isError).toBe(true);
    expect(result.content[0].text.startsWith('unreachable:')).toBe(true);
  });

  describe('shared workspace tools', () => {
    const LIMIT = 65536;

    function workspaceTools(sendRequest = vi.fn(async (): Promise<unknown> => 'done')) {
      const tools = createTools({ sendRequest } as unknown as CuisClient);
      const named = (name: string) => tools.find((tool) => tool.name === name)!;
      return { sendRequest, read: named('read_workspace'), write: named('write_workspace') };
    }

    it('read_workspace forwards the request and answers the result', async () => {
      const state = { open: true, text: 'x := 3', revision: 'r1', selection: null };
      const { read, sendRequest } = workspaceTools(vi.fn(async (): Promise<unknown> => state));
      expect(await read.handler({})).toEqual({
        content: [{ type: 'text', text: JSON.stringify(state) }],
      });
      expect(sendRequest).toHaveBeenCalledWith('read_workspace', {}, { resend: true });
      expect(read.inputSchema).toEqual({ type: 'object', properties: {} });
    });

    it('write_workspace forwards its arguments unchanged and is never resent', async () => {
      const { write, sendRequest } = workspaceTools();
      const args = { text: 'a\r\nb', mode: 'replace', revision: 'r1' };
      await write.handler(args);
      expect(sendRequest).toHaveBeenCalledWith('write_workspace', args, { resend: false });
      expect(write.inputSchema).toEqual({
        type: 'object',
        properties: {
          text: { type: 'string' },
          mode: { type: 'string', enum: ['append', 'replace'] },
          revision: { type: 'string' },
        },
        required: ['text'],
      });
    });

    it('leaves the validation of the arguments to Cuis', async () => {
      const { write, sendRequest } = workspaceTools();
      await write.handler({ text: 3 });
      await write.handler({});
      expect(sendRequest).toHaveBeenCalledTimes(2);
    });

    it.each([
      ['one byte characters', 'a'.repeat(LIMIT + 1), LIMIT + 1],
      ['characters of several bytes', 'a' + '😀'.repeat(LIMIT / 4), LIMIT + 1],
    ])('refuses a text over the limit without sending it: %s', async (_, text, size) => {
      const { write, sendRequest } = workspaceTools();
      expect(await write.handler({ text })).toEqual({
        content: [
          { type: 'text', text: `text_too_large: text is ${size} bytes; the limit is 65536 bytes` },
        ],
        isError: true,
      });
      expect(sendRequest).not.toHaveBeenCalled();
    });

    it.each([
      ['ASCII', 'a'.repeat(LIMIT)],
      ['CRLF that become newlines', '\r\n'.repeat(LIMIT)],
    ])('sends a text that takes exactly the limit: %s', async (_, text) => {
      const { write, sendRequest } = workspaceTools();
      await write.handler({ text });
      expect(sendRequest).toHaveBeenCalledTimes(1);
    });

    it.each(['stale_revision', 'text_too_large', 'ui_busy', 'no_ui', 'protocol_mismatch'])(
      'answers %s from Cuis as an MCP error',
      async (code) => {
        const { read, write } = workspaceTools(
          vi.fn(async (): Promise<unknown> => {
            throw Object.assign(new Error('the reason'), { code });
          }),
        );
        const expected = { content: [{ type: 'text', text: `${code}: the reason` }], isError: true };
        expect(await read.handler({})).toEqual(expected);
        expect(await write.handler({ text: 'a' })).toEqual(expected);
      },
    );

    it('the descriptions say that text is not run and that replacing needs a fresh revision', () => {
      const { write } = workspaceTools();
      expect(write.description).toContain('never run');
      expect(write.description).toContain('only the user can evaluate it');
      expect(write.description).toContain('read_workspace just before');
    });
  });

  describe('get_ui_state tool', () => {
    let server: net.Server | undefined;
    const sockets: net.Socket[] = [];

    afterEach(async () => {
      sockets.splice(0).forEach((socket) => socket.destroy());
      if (server) {
        await new Promise<void>((resolve) => server!.close(() => resolve()));
        server = undefined;
      }
    });

    function uiStateTool(sendRequest = vi.fn(async (): Promise<unknown> => ({ level: 'off' }))) {
      const tools = createTools({ sendRequest } as unknown as CuisClient);
      return { sendRequest, tool: tools.find((tool) => tool.name === 'get_ui_state')! };
    }

    /** A Cuis side that answers the handshake with `handshake` and each request with `reply`. */
    async function cuisSide(
      handshake: string,
      reply: (socket: net.Socket, request: number) => void,
    ): Promise<{ tool: ReturnType<typeof uiStateTool>['tool']; requests: string[] }> {
      const requests: string[] = [];
      const port = await new Promise<number>((resolve) => {
        server = net.createServer((socket) => {
          sockets.push(socket);
          let buffer = '';
          let handshakeDone = false;
          socket.setEncoding('utf8');
          socket.on('data', (chunk) => {
            buffer += chunk;
            let newline: number;
            while ((newline = buffer.indexOf('\n')) !== -1) {
              const line = buffer.slice(0, newline);
              buffer = buffer.slice(newline + 1);
              if (handshakeDone) {
                requests.push(line);
                reply(socket, requests.length);
              } else {
                handshakeDone = true;
                socket.write(handshake);
              }
            }
          });
        });
        server.listen(0, '127.0.0.1', () => resolve((server!.address() as net.AddressInfo).port));
      });
      const client = new CuisClient({ host: '127.0.0.1', port, requestTimeoutMs: 1000 });
      return { tool: createTools(client).find((tool) => tool.name === 'get_ui_state')!, requests };
    }

    const HANDSHAKE = '{"ok": true, "result": {"protocol_version": 5}}\n';

    it('forwards get_ui_state with no input, resends it like any read, and answers the result', async () => {
      const state = { level: 'layout', levels: ['off', 'layout', 'context', 'text'], windows: [] };
      const { tool, sendRequest } = uiStateTool(vi.fn(async (): Promise<unknown> => state));
      expect(await tool.handler({})).toEqual({ content: [{ type: 'text', text: JSON.stringify(state) }] });
      expect(sendRequest).toHaveBeenCalledWith('get_ui_state', {}, { resend: true });
      expect(tool.inputSchema).toEqual({ type: 'object', properties: {} });
    });

    it.each(['ui_busy', 'no_ui', 'text_too_large', 'protocol_mismatch', 'unreachable'])(
      'answers %s as an MCP error',
      async (code) => {
        const { tool } = uiStateTool(
          vi.fn(async (): Promise<unknown> => {
            throw Object.assign(new Error('the reason'), { code });
          }),
        );
        expect(await tool.handler({})).toEqual({
          content: [{ type: 'text', text: `${code}: the reason` }],
          isError: true,
        });
      },
    );

    it('returns a result of exactly 65,536 bytes as Cuis sent it, adding nothing', async () => {
      const result = { level: 'text', levels: [], windows: [], text: '' };
      const room = 65536 - Buffer.byteLength(JSON.stringify(result));
      result.text = 'é'.repeat(Math.floor(room / 2)) + 'a'.repeat(room % 2);
      expect(Buffer.byteLength(JSON.stringify(result))).toBe(65536);
      const { tool } = await cuisSide(HANDSHAKE, (socket) =>
        socket.write(JSON.stringify({ ok: true, result }) + '\n'),
      );
      const answer = await tool.handler({});
      expect(answer.isError).toBeFalsy();
      expect(answer.content[0].text).toBe(JSON.stringify(result));
      expect(Buffer.byteLength(answer.content[0].text)).toBe(65536);
    });

    it('is sent again on a new connection after the connection drops', async () => {
      const { tool, requests } = await cuisSide(HANDSHAKE, (socket, request) => {
        if (request === 1) {
          socket.destroy();
        } else {
          socket.write('{"ok": true, "result": {"level": "off"}}\n');
        }
      });
      expect(await tool.handler({})).toEqual({ content: [{ type: 'text', text: '{"level":"off"}' }] });
      expect(requests.map((line) => JSON.parse(line).op)).toEqual(['get_ui_state', 'get_ui_state']);
    });

    it('fails with protocol_mismatch against an image package of another version', async () => {
      const { tool, requests } = await cuisSide(
        '{"ok": false, "error": {"code": "protocol_mismatch", "message": "protocol version mismatch: expected 4, got 5"}}\n',
        () => undefined,
      );
      const answer = await tool.handler({});
      expect(answer.isError).toBe(true);
      expect(answer.content[0].text).toBe('protocol_mismatch: protocol version mismatch: expected 4, got 5');
      expect(requests).toEqual([]);
    });

    it('the description says what is read, that only the user sets the level, and that nothing is run', () => {
      const { tool } = uiStateTool();
      for (const statement of [
        'windows, focus, selections and pane texts',
        'up to the visibility level the user sets',
        'by default `text`',
        'You cannot change the level',
        'ask the user',
        'World menu',
        'No level shows the values of objects',
        'Nothing is executed',
        'get_method_source',
        'focused or not',
        'when nothing has the focus, the first one in the active window',
        '`selection_from`',
      ]) {
        expect(tool.description).toContain(statement);
      }
    });
  });

  describe('with vm source options', () => {
    let h: Harness;

    afterEach(async () => {
      await h?.cleanup();
    });

    it('appends setup_vm_mirror after the forwarded tools and it starts without touching the Cuis connection', async () => {
      // Given a gated harness and a fake CuisClient that records calls and is unreachable
      h = await createHarness({ gated: true });
      const calls: Array<[string, unknown]> = [];
      const fakeClient = {
        sendRequest: async (method: string, args: unknown) => {
          calls.push([method, args]);
          const error = new Error('cannot reach Cuis image') as Error & { code: string };
          error.code = 'unreachable';
          throw error;
        },
      } as unknown as CuisClient;

      // When creating the tools with vm source options and invoking setup_vm_mirror with {}
      const tools = createTools(fakeClient, { home: h.home, upstreamUrl: h.upstreamUrl, git: h.git });
      const names = tools.map((t) => t.name);
      const setupTool = tools.find((tool) => tool.name === 'setup_vm_mirror');
      const result = await setupTool?.handler({});

      // Then the tool list ends with setup_vm_mirror, get_vm_source, then run_smalltalk, it reports started, and the Cuis connection was never used
      expect(names).toEqual([
        'list_categories',
        'list_classes',
        'list_protocols',
        'list_methods',
        'get_method_source',
        'get_class_definition',
        'get_class_comment',
        'list_senders_of',
        'list_implementors_of',
        'get_vm_version',
        'get_platform_name',
        'get_platform_subtype',
        'get_loaded_modules',
        'read_workspace',
        'write_workspace',
        'get_ui_state',
        'setup_vm_mirror',
        'get_vm_source',
        'run_smalltalk',
      ]);
      expect(result).toEqual({ content: [{ type: 'text', text: '{"status":"started"}' }] });
      expect(calls).toEqual([]);
    });

    it('get_vm_source succeeds as the first and only call while the Cuis connection is unreachable, never touching it', async () => {
      // Given a fake CuisClient whose sendRequest rejects with an unreachable error
      const fakeClient = {
        sendRequest: vi.fn(async () => {
          const error = new Error('cannot reach Cuis image') as Error & { code: string };
          error.code = 'unreachable';
          throw error;
        }),
      };
      // And a mirror with one commit holding cointerp.c 3794 and a SocketPlugin exporting the primitive
      h = await createHarness();
      await h.pushUpstream(
        {
          'src/spur64.cog/cointerp.c': coreInterp({ version: '3794' }),
          'src/plugins/SocketPlugin/SocketPlugin.c': plugin({
            module: 'SocketPlugin',
            functions: [
              {
                name: 'primitiveSocketReceiveDataAvailable',
                generatedFrom: 'SocketPlugin>>#primitiveSocketReceiveDataAvailable:',
                body: ['\tsqInt dataIsAvailable;', '', '\treturn interpreterProxy->methodReturnBool(dataIsAvailable);'],
              },
            ],
            exports: [{ name: 'primitiveSocketReceiveDataAvailable' }],
          }),
        },
        'VMMaker.oscog-eem.3794',
      );
      await h.cloneMirror();
      const tools = createTools(fakeClient as unknown as CuisClient, {
        home: h.home,
        upstreamUrl: h.upstreamUrl,
        git: h.git,
      });

      // When the first and only call is get_vm_source with the SocketPlugin args
      const result = await tools.find((tool) => tool.name === 'get_vm_source')!.handler({
        vmVersion: 'Open Smalltalk Cog[Spur] VM [CoInterpreterPrimitives VMMaker.oscog-eem.3794] 7.20260327.1636',
        lookupKey: 'primitiveSocketReceiveDataAvailable',
        module: 'SocketPlugin',
      });

      // Then it returns the SocketPlugin source without ever using the Cuis connection
      expect(result.isError).toBeFalsy();
      const text = result.content[0].text;
      expect(JSON.parse(text).metadata.path).toBe('src/plugins/SocketPlugin/SocketPlugin.c');
      expect(fakeClient.sendRequest).not.toHaveBeenCalled();
      expect(text).not.toContain('session_busy');
      expect(text).not.toContain('unreachable');
    });
  });

  describe('run_smalltalk independence from the live image and startup', () => {
    const temps: string[] = [];
    const tempHome = () => {
      const dir = mkdtempSync(join(tmpdir(), 'tools-inv-'));
      temps.push(dir);
      return dir;
    };

    afterEach(() => {
      vi.restoreAllMocks();
      vi.resetModules();
      for (const dir of temps.splice(0)) rmSync(dir, { recursive: true, force: true });
    });

    it('run_smalltalk gives the same passed result with an unusable or a working live-image client, never touching the client (invariant 20)', async () => {
      // Given a client whose every method throws, and a working client, each with a ready run_smalltalk
      const home = tempHome();
      const touched = vi.fn(() => {
        throw new Error('live image must not be used');
      });
      const brokenClient = { connect: touched, sendRequest: touched } as unknown as CuisClient;
      const workingSend = vi.fn(async () => 'x');
      const workingClient = { connect: vi.fn(), sendRequest: workingSend } as unknown as CuisClient;
      const runSmalltalk = {
        status: vi.fn().mockResolvedValue({ state: 'ready' }),
        run: vi.fn(async () => ({ outcome: 'passed', exitCode: 0, output: 'DONE exitCode=0' })),
        platform: 'darwin' as const,
        home,
      };
      const call = async (client: CuisClient) => {
        const tool = createTools(client, {}, runSmalltalk as never).find((t) => t.name === 'run_smalltalk');
        const result = await tool!.handler({ code: '1' });
        return { result, body: JSON.parse(result.content[0].text) };
      };

      // When calling run_smalltalk through each
      const broken = await call(brokenClient);
      const working = await call(workingClient);

      // Then both are the same passed outcome, and neither client was ever used
      expect(broken.result.isError).toBeFalsy();
      expect(broken.body.status).toBe('passed');
      expect(working.body.status).toBe(broken.body.status);
      expect(touched).not.toHaveBeenCalled();
      expect(workingSend).not.toHaveBeenCalled();
      expect((workingClient as unknown as { connect: ReturnType<typeof vi.fn> }).connect).not.toHaveBeenCalled();
    });

    it('building the tool list and importing the run_smalltalk and cuisHome modules do no network access, Cuis work or filesystem writes (invariant 29)', async () => {
      // Given a throwing fetch spy, spy status/prepare/run, a client with spy methods and an empty temp home
      const home = tempHome();
      const fetchSpy = vi.fn(() => {
        throw new Error('no network at startup');
      });
      vi.stubGlobal('fetch', fetchSpy);
      const status = vi.fn();
      const prepare = vi.fn();
      const run = vi.fn();
      const client = { connect: vi.fn(), sendRequest: vi.fn() };
      const cwdBefore = process.cwd();

      // When constructing the tool list
      const tools = createTools(client as unknown as CuisClient, {}, { status, prepare, run, home } as never);

      // Then no dependency, fetch or client method was used and the home is still empty
      expect(tools.map((t) => t.name)).toContain('run_smalltalk');
      expect(status).not.toHaveBeenCalled();
      expect(prepare).not.toHaveBeenCalled();
      expect(run).not.toHaveBeenCalled();
      expect(fetchSpy).not.toHaveBeenCalled();
      expect(client.connect).not.toHaveBeenCalled();
      expect(client.sendRequest).not.toHaveBeenCalled();
      expect(readdirSync(home)).toEqual([]);

      // When freshly importing the run_smalltalk and cuisHome modules
      vi.resetModules();
      await import('./runSmalltalk/tool.js');
      await import('./cuisHome/cuisHome.js');
      await import('./cuisHome/run.js');
      await import('./cuisHome/pin.js');
      await import('./cuisHome/runner.js');
      await import('./cuisHome/processLock.js');

      // Then still no network access, cwd change or files
      expect(fetchSpy).not.toHaveBeenCalled();
      expect(process.cwd()).toBe(cwdBefore);
      expect(readdirSync(home)).toEqual([]);
      vi.unstubAllGlobals();
    });
  });
});
