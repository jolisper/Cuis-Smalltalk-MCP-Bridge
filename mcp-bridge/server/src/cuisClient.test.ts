import { describe, it, expect, afterEach } from 'vitest';
import * as net from 'node:net';
import { CuisClient, CuisResponseError, ProtocolMismatchError, UnreachableError } from './cuisClient.js';

describe('CuisClient', () => {
  let fakeServer: net.Server | undefined;
  let openConnections: net.Socket[] = [];

  afterEach(async () => {
    if (fakeServer) {
      openConnections.forEach((socket) => socket.destroy());
      openConnections = [];
      await new Promise<void>((resolve) => fakeServer!.close(() => resolve()));
      fakeServer = undefined;
    }
  });

  it('connects and completes the handshake against a server that replies with a matching protocol version', async () => {
    // Given a fake Cuis-side TCP server that accepts one connection, reads the
    // handshake request line, and replies with a successful handshake response
    const port = await new Promise<number>((resolve) => {
      fakeServer = net.createServer((socket) => {
        openConnections.push(socket);
        let buffer = '';
        socket.on('data', (chunk) => {
          buffer += chunk.toString('utf8');
          if (buffer.includes('\n')) {
            socket.write('{"ok": true, "result": {"protocol_version": 1}}\n');
          }
        });
      });
      fakeServer.listen(0, '127.0.0.1', () => {
        resolve((fakeServer!.address() as net.AddressInfo).port);
      });
    });

    const client = new CuisClient({ host: '127.0.0.1', port });

    // When connecting and handshaking with that server
    // Then it resolves successfully with no exception
    await expect(client.connect()).resolves.not.toThrow();
  });

  it('rejects with a ProtocolMismatchError carrying code and message when the server reports a protocol mismatch', async () => {
    // Given a fake Cuis-side TCP server that replies to the handshake with a
    // protocol_mismatch error envelope, per PROTOCOL.md's exact shape
    const port = await new Promise<number>((resolve) => {
      fakeServer = net.createServer((socket) => {
        openConnections.push(socket);
        let buffer = '';
        socket.on('data', (chunk) => {
          buffer += chunk.toString('utf8');
          if (buffer.includes('\n')) {
            socket.write(
              '{"ok": false, "error": {"code": "protocol_mismatch", "message": "protocol version mismatch: expected 1, got 2"}}\n',
            );
          }
        });
      });
      fakeServer.listen(0, '127.0.0.1', () => {
        resolve((fakeServer!.address() as net.AddressInfo).port);
      });
    });

    const client = new CuisClient({ host: '127.0.0.1', port });

    // When connecting and handshaking with that server
    let caught: unknown;
    try {
      await client.connect();
    } catch (err) {
      caught = err;
    }

    // Then it rejects with a ProtocolMismatchError carrying the code and message
    expect(caught).toBeInstanceOf(ProtocolMismatchError);
    expect(caught).toMatchObject({
      code: 'protocol_mismatch',
      message: 'protocol version mismatch: expected 1, got 2',
    });
  });

  it('rejects with an UnreachableError carrying code "unreachable" when nothing is listening on the port', async () => {
    // Given a port that is guaranteed to have nothing listening on it: bind an
    // ephemeral server to grab a free port, then close it immediately so the
    // port becomes genuinely refused rather than colliding with a hardcoded number
    const port = await new Promise<number>((resolve) => {
      const probeServer = net.createServer();
      probeServer.listen(0, '127.0.0.1', () => {
        const assignedPort = (probeServer.address() as net.AddressInfo).port;
        probeServer.close(() => resolve(assignedPort));
      });
    });

    const client = new CuisClient({ host: '127.0.0.1', port });

    // When connecting to a port with nothing listening on it
    let caught: unknown;
    try {
      await client.connect();
    } catch (err) {
      caught = err;
    }

    // Then it rejects with an UnreachableError carrying the "unreachable" code,
    // not the raw Node socket error
    expect(caught).toBeInstanceOf(UnreachableError);
    expect(caught).toMatchObject({
      code: 'unreachable',
    });
  });

  it('sends a request after a successful handshake and resolves with the parsed result', async () => {
    // Given a fake Cuis-side TCP server that replies successfully to the
    // handshake, then replies to a subsequent list_categories request
    const port = await new Promise<number>((resolve) => {
      fakeServer = net.createServer((socket) => {
        openConnections.push(socket);
        let buffer = '';
        let handshakeDone = false;
        socket.on('data', (chunk) => {
          buffer += chunk.toString('utf8');
          const newlineIndex = buffer.indexOf('\n');
          if (newlineIndex === -1) {
            return;
          }
          buffer = buffer.slice(newlineIndex + 1);
          if (!handshakeDone) {
            handshakeDone = true;
            socket.write('{"ok": true, "result": {"protocol_version": 1}}\n');
          } else {
            socket.write('{"ok": true, "result": ["MCP-Bridge"]}\n');
          }
        });
      });
      fakeServer.listen(0, '127.0.0.1', () => {
        resolve((fakeServer!.address() as net.AddressInfo).port);
      });
    });

    const client = new CuisClient({ host: '127.0.0.1', port });

    // When connecting and then sending a list_categories request
    await client.connect();
    const result = await client.sendRequest<string[]>('list_categories', {});

    // Then it resolves with the parsed result from the second response line
    expect(result).toEqual(['MCP-Bridge']);
  });

  it('keeps the connection open after an ordinary operation error response, so a later request on the same connection still succeeds', async () => {
    // Given a fake Cuis-side TCP server that replies successfully to the handshake,
    // then replies to the first request with an ordinary not_found error envelope,
    // then replies to a second request with a normal success envelope
    const port = await new Promise<number>((resolve) => {
      fakeServer = net.createServer((socket) => {
        openConnections.push(socket);
        let buffer = '';
        let requestCount = 0;
        socket.on('data', (chunk) => {
          buffer += chunk.toString('utf8');
          let newlineIndex: number;
          while ((newlineIndex = buffer.indexOf('\n')) !== -1) {
            buffer = buffer.slice(newlineIndex + 1);
            requestCount += 1;
            if (requestCount === 1) {
              socket.write('{"ok": true, "result": {"protocol_version": 1}}\n');
            } else if (requestCount === 2) {
              socket.write('{"ok": false, "error": {"code": "not_found", "message": "category not found: \'\'"}}\n');
            } else {
              socket.write('{"ok": true, "result": ["MCP-Bridge"]}\n');
            }
          }
        });
      });
      fakeServer.listen(0, '127.0.0.1', () => {
        resolve((fakeServer!.address() as net.AddressInfo).port);
      });
    });

    const client = new CuisClient({ host: '127.0.0.1', port });

    // When connecting, sending a request that gets an ordinary error response,
    // then sending a second request on what should still be the same connection
    await client.connect();
    let caught: unknown;
    try {
      await client.sendRequest('list_classes', { category: '' });
    } catch (err) {
      caught = err;
    }
    const result = await client.sendRequest<string[]>('list_categories', {});

    // Then the first call rejects with the ordinary CuisResponseError, and the
    // second call still succeeds on the same connection — the error response did
    // not silently end the socket the way a handshake failure legitimately does
    expect(caught).toBeInstanceOf(CuisResponseError);
    expect(caught).toMatchObject({ code: 'not_found' });
    expect(result).toEqual(['MCP-Bridge']);
  });

  it(
    'rejects sendRequest with an UnreachableError when the server completes the handshake but never responds to the request',
    async () => {
      // Given a fake Cuis-side TCP server that replies successfully to the
      // handshake but then never sends any further data for the follow-up request
      const port = await new Promise<number>((resolve) => {
        fakeServer = net.createServer((socket) => {
          openConnections.push(socket);
          let buffer = '';
          let handshakeDone = false;
          socket.on('data', (chunk) => {
            buffer += chunk.toString('utf8');
            const newlineIndex = buffer.indexOf('\n');
            if (newlineIndex === -1) {
              return;
            }
            buffer = buffer.slice(newlineIndex + 1);
            if (!handshakeDone) {
              handshakeDone = true;
              socket.write('{"ok": true, "result": {"protocol_version": 1}}\n');
            }
            // else: silently swallow the request, never respond
          });
        });
        fakeServer.listen(0, '127.0.0.1', () => {
          resolve((fakeServer!.address() as net.AddressInfo).port);
        });
      });

      const client = new CuisClient({ host: '127.0.0.1', port, requestTimeoutMs: 200 });

      // When connecting successfully, then sending a request that never gets a reply
      await client.connect();
      let caught: unknown;
      try {
        await client.sendRequest('list_categories', {});
      } catch (err) {
        caught = err;
      }

      // Then it rejects with an UnreachableError carrying the "unreachable" code,
      // bounded by the configured request timeout rather than hanging forever
      expect(caught).toBeInstanceOf(UnreachableError);
      expect(caught).toMatchObject({
        code: 'unreachable',
      });
    },
    2000,
  );

  it(
    'rejects connect with an UnreachableError when the server accepts the connection but never completes the handshake',
    async () => {
      // Given a fake Cuis-side TCP server that accepts the connection but never
      // writes any data back, so the handshake never completes
      const port = await new Promise<number>((resolve) => {
        fakeServer = net.createServer((socket) => {
          openConnections.push(socket);
          // never write anything back
        });
        fakeServer.listen(0, '127.0.0.1', () => {
          resolve((fakeServer!.address() as net.AddressInfo).port);
        });
      });

      const client = new CuisClient({ host: '127.0.0.1', port, connectTimeoutMs: 200 });

      // When connecting to a server that never replies to the handshake
      let caught: unknown;
      try {
        await client.connect();
      } catch (err) {
        caught = err;
      }

      // Then it rejects with an UnreachableError carrying the "unreachable" code,
      // bounded by the configured connect timeout rather than hanging forever
      expect(caught).toBeInstanceOf(UnreachableError);
      expect(caught).toMatchObject({
        code: 'unreachable',
      });
    },
    2000,
  );

  it(
    'transparently reconnects and retries when sendRequest finds the socket dead from a prior disconnect',
    async () => {
      // Given a fake Cuis-side TCP server that: on the first connection,
      // completes the handshake but then destroys the socket instead of
      // replying to the follow-up request (simulating a mid-session drop);
      // on the second connection (the client's reconnect attempt to the same
      // host/port), it completes the handshake AND replies normally to the
      // follow-up request
      let connectionCount = 0;
      const port = await new Promise<number>((resolve) => {
        fakeServer = net.createServer((socket) => {
          openConnections.push(socket);
          connectionCount += 1;
          const isFirstConnection = connectionCount === 1;
          let buffer = '';
          let handshakeDone = false;
          socket.on('data', (chunk) => {
            buffer += chunk.toString('utf8');
            const newlineIndex = buffer.indexOf('\n');
            if (newlineIndex === -1) {
              return;
            }
            buffer = buffer.slice(newlineIndex + 1);
            if (!handshakeDone) {
              handshakeDone = true;
              socket.write('{"ok": true, "result": {"protocol_version": 1}}\n');
            } else if (isFirstConnection) {
              socket.destroy();
            } else {
              socket.write('{"ok": true, "result": ["MCP-Bridge"]}\n');
            }
          });
        });
        fakeServer.listen(0, '127.0.0.1', () => {
          resolve((fakeServer!.address() as net.AddressInfo).port);
        });
      });

      const client = new CuisClient({ host: '127.0.0.1', port, requestTimeoutMs: 300 });

      // When connecting successfully, then sending a request against a socket
      // that the server has since killed
      await client.connect();
      const result = await client.sendRequest<string[]>('list_categories', {});

      // Then it transparently reconnects under the hood and resolves with the
      // result from the retried request on the second connection
      expect(result).toEqual(['MCP-Bridge']);
    },
    2000,
  );

  it(
    'serializes two concurrent sendRequest calls onto the socket so the server never has more than one unanswered request in flight, and each call resolves with its own non-swapped result',
    async () => {
      // Given a fake Cuis-side TCP server that completes the handshake, then for
      // each subsequent request line waits 50ms before replying (echoing back the
      // category it received), while recording whether it ever had more than one
      // unanswered request in flight at the same time
      let inFlightCount = 0;
      let sawOverlap = false;
      const port = await new Promise<number>((resolve) => {
        fakeServer = net.createServer((socket) => {
          openConnections.push(socket);
          let buffer = '';
          let handshakeDone = false;
          socket.on('data', (chunk) => {
            buffer += chunk.toString('utf8');
            let newlineIndex: number;
            while ((newlineIndex = buffer.indexOf('\n')) !== -1) {
              const line = buffer.slice(0, newlineIndex);
              buffer = buffer.slice(newlineIndex + 1);
              if (!handshakeDone) {
                handshakeDone = true;
                socket.write('{"ok": true, "result": {"protocol_version": 1}}\n');
                continue;
              }
              inFlightCount += 1;
              if (inFlightCount > 1) {
                sawOverlap = true;
              }
              const request = JSON.parse(line) as { params: { category: string } };
              const category = request.params.category;
              setTimeout(() => {
                inFlightCount -= 1;
                socket.write(`{"ok": true, "result": ["${category}"]}\n`);
              }, 50);
            }
          });
        });
        fakeServer.listen(0, '127.0.0.1', () => {
          resolve((fakeServer!.address() as net.AddressInfo).port);
        });
      });

      const client = new CuisClient({ host: '127.0.0.1', port });

      // When firing two sendRequest calls concurrently, without awaiting the
      // first before starting the second
      await client.connect();
      const p1 = client.sendRequest<string[]>('list_classes', { category: 'Alpha' });
      const p2 = client.sendRequest<string[]>('list_classes', { category: 'Beta' });
      const [result1, result2] = await Promise.all([p1, p2]);

      // Then each call resolves with its own matching result, and the server
      // never observed two unanswered requests in flight at once
      expect(result1).toEqual(['Alpha']);
      expect(result2).toEqual(['Beta']);
      expect(sawOverlap).toBe(false);
    },
    2000,
  );

  describe('against a scripted server', () => {
    type Reply = (socket: net.Socket, connection: number) => void;
    const SUCCESS = '{"ok": true, "result": "done"}\n';
    let requests: string[] = [];
    let handshakes: string[] = [];

    /** Completes every handshake and then gives each request line to `reply`. */
    async function startServer(reply: Reply): Promise<CuisClient> {
      requests = [];
      handshakes = [];
      const port = await new Promise<number>((resolve) => {
        fakeServer = net.createServer((socket) => {
          openConnections.push(socket);
          const connection = openConnections.length;
          let buffer = '';
          let handshakeDone = false;
          socket.setEncoding('utf8');
          socket.on('data', (chunk) => {
            buffer += chunk;
            let newlineIndex: number;
            while ((newlineIndex = buffer.indexOf('\n')) !== -1) {
              const line = buffer.slice(0, newlineIndex);
              buffer = buffer.slice(newlineIndex + 1);
              if (handshakeDone) {
                requests.push(line);
                reply(socket, connection);
              } else {
                handshakeDone = true;
                handshakes.push(line);
                socket.write('{"ok": true, "result": {"protocol_version": 5}}\n');
              }
            }
          });
        });
        fakeServer.listen(0, '127.0.0.1', () => {
          resolve((fakeServer!.address() as net.AddressInfo).port);
        });
      });
      return new CuisClient({ host: '127.0.0.1', port, requestTimeoutMs: 200 });
    }

    const write = (client: CuisClient): Promise<unknown> =>
      client.sendRequest('write_workspace', { text: 'a' }, { resend: false });

    it('sends protocol version 5 in the handshake', async () => {
      const client = await startServer(() => undefined);
      await client.connect();
      expect(JSON.parse(handshakes[0]!)).toEqual({
        op: 'handshake',
        params: { protocol_version: 5 },
      });
    });

    it('does not resend a write when the connection drops after sending it', async () => {
      const client = await startServer((socket) => socket.destroy());
      const error = await write(client).catch((err: unknown) => err);
      expect(error).toBeInstanceOf(UnreachableError);
      expect((error as Error).message).toBe(
        'Connection closed; the write may or may not have been applied',
      );
      await new Promise((resolve) => setTimeout(resolve, 100));
      expect(requests).toHaveLength(1);
      expect(handshakes).toHaveLength(1);
    });

    it('does not resend a write that gets no reply', async () => {
      const client = await startServer(() => undefined);
      const error = await write(client).catch((err: unknown) => err);
      expect(error).toBeInstanceOf(UnreachableError);
      expect((error as Error).message).toBe(
        'Request timed out; the write may or may not have been applied',
      );
      await new Promise((resolve) => setTimeout(resolve, 100));
      expect(requests).toHaveLength(1);
    });

    it('sends a write once on a new connection when the old one was already closed', async () => {
      const client = await startServer((socket) => socket.write(SUCCESS));
      await client.connect();
      openConnections[0]!.end();
      await new Promise((resolve) => setTimeout(resolve, 50));
      await expect(write(client)).resolves.toBe('done');
      expect(requests).toHaveLength(1);
      expect(handshakes).toHaveLength(2);
    });

    it('sends a write once on a new connection when the socket is no longer usable but its close event is still to come', async () => {
      const client = await startServer((socket) => socket.write(SUCCESS));
      await client.connect();
      (client as unknown as { socket: net.Socket }).socket.destroy();
      await expect(write(client)).resolves.toBe('done');
      expect(requests).toHaveLength(1);
      expect(handshakes).toHaveLength(2);
    });

    it('does not say that a write may have been applied when it was never sent', async () => {
      const client = await startServer(() => undefined);
      await new Promise<void>((resolve) => fakeServer!.close(() => resolve()));
      fakeServer = undefined;
      const error = await write(client).catch((err: unknown) => err);
      expect(error).toBeInstanceOf(UnreachableError);
      expect((error as Error).message).toContain('ECONNREFUSED');
      expect((error as Error).message).not.toContain('may or may not');
    });

    it('does not resend a read that gets no reply', async () => {
      const client = await startServer(() => undefined);
      await expect(client.sendRequest('list_categories', {})).rejects.toMatchObject({
        code: 'unreachable',
        message: 'Request timed out',
      });
      await new Promise((resolve) => setTimeout(resolve, 100));
      expect(requests).toHaveLength(1);
    });

    it('does not give a reply that arrives after a timeout to the next request', async () => {
      const client = await startServer((socket, connection) => {
        if (connection === 1) {
          setTimeout(() => socket.write('{"ok": true, "result": "late"}\n'), 250);
        } else {
          setTimeout(() => socket.write(SUCCESS), 100);
        }
      });
      await expect(client.sendRequest('list_categories', {})).rejects.toBeInstanceOf(
        UnreachableError,
      );
      await expect(client.sendRequest('list_categories', {})).resolves.toBe('done');
    });

    it('decodes a character split between two chunks', async () => {
      const reply = Buffer.from('{"ok": true, "result": "a😀b"}\n');
      const middle = reply.indexOf(Buffer.from('😀')) + 2;
      const client = await startServer((socket) => {
        socket.write(reply.subarray(0, middle));
        setTimeout(() => socket.write(reply.subarray(middle)), 30);
      });
      await expect(client.sendRequest('read_workspace', {})).resolves.toBe('a😀b');
    });

    it.each(['not json', 'null', '{"ok": false}'])(
      'answers unreachable and reconnects after the unparseable reply %s',
      async (line) => {
        const client = await startServer((socket, connection) =>
          socket.write(connection === 1 ? `${line}\n` : SUCCESS),
        );
        await expect(client.sendRequest('list_categories', {})).rejects.toMatchObject({
          code: 'unreachable',
          message: 'Unparseable reply from Cuis',
        });
        await expect(client.sendRequest('list_categories', {})).resolves.toBe('done');
        expect(handshakes).toHaveLength(2);
      },
    );
  });

  it('rejects with an UnreachableError when the handshake reply cannot be parsed', async () => {
    const port = await new Promise<number>((resolve) => {
      fakeServer = net.createServer((socket) => {
        openConnections.push(socket);
        socket.write('not json\n');
      });
      fakeServer.listen(0, '127.0.0.1', () => {
        resolve((fakeServer!.address() as net.AddressInfo).port);
      });
    });
    await expect(new CuisClient({ host: '127.0.0.1', port }).connect()).rejects.toMatchObject({
      code: 'unreachable',
      message: 'Unparseable reply from Cuis',
    });
  });
});
