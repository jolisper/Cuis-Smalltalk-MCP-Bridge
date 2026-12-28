# Brief: instance-binding

## Goal

Let several agent sessions work at the same time, each with its own Cuis image, chosen by the
user. Today only one image can have the bridge connected at a time: the server always connects to
`127.0.0.1:6789`, and `cuisctl start --bridge` always serves on 6789 and refuses a second instance
with `port_in_use`.

## Decided

- **One agent session, one image.** A session's bridge server is bound to at most one image.
- **The binding is final.** Once bound, a session cannot select another image. To work with a
  different image, start a new session.
- **The user chooses the image.** When the user asks to connect, the bridge lists the cuisctl
  instances and the agent asks the user which one; it never picks one on its own.
- **No automatic binding and no preselection.** Every session starts unbound, even when only one
  image is running. The server's configuration does not name an image.
- **cuisctl owns the instances.** cuisctl knows the instances' names and does the creating,
  starting and stopping. The image does not know its instance name.
- **Unix domain sockets, not TCP.** Each instance's bridge listens on a socket file in the
  instance's folder: `~/.cuisctl/instances/<name>/bridge.sock`. The name gives the path, so there
  are no ports to assign.

## Proposed behavior

### Image (Cuis-side package)

- **`McpBridgeServer startOnPath: aPath`** listens on a Unix socket at `aPath`. It makes sure the
  new network support is active (`NetNameResolver initializeOldNetworkFlag`), deletes a stale
  socket file at `aPath`, then resolves, binds and listens. `stop` deletes the socket file.
- **`McpBridgeServer startOn: aPort`** stays, for bridges started by hand on loopback TCP.
- Accepting connections and handling requests stay as they are; only how the listening socket is
  made changes.

### cuisctl

- **`cuisctl start <name> --bridge`** commands the image to `startOnPath:` the instance's
  `bridge.sock`. Ready means the bridge answers a handshake on that socket.
- **Name length is checked at create.** The socket path must fit in 103 bytes (the macOS limit for
  a socket path). `cuisctl create` fails with a clear error when `<home>/instances/<name>/bridge.sock`
  is longer; with `~/.cuisctl` under `/Users/jolisper`, names can be up to 56 characters.
- **The instance folder is owner-only** (`0700`), so only the user can reach the socket.
- **`port_in_use` goes away**, along with the port.
- **`cuisctl status`** shows each running instance's socket path when its bridge is on (also in
  `--json`).

### Bridge server

- **`list_images`**: lists the cuisctl instances, read from cuisctl's state: name, state
  (stopped, running), whether the bridge is on, and socket path. It works with no image bound.
  The agent calls it when the user asks to connect and shows the result to the user.
- **`select_image(name)`**: binds the session to that instance, if it is running with the bridge.
  Otherwise it fails with `image_stopped` or `bridge_off`, whose messages give the cuisctl
  commands of the matching workflow below. Calling it on a bound session fails with
  `already_bound`, naming the bound instance.
- **`select_image(path)`** and **`select_image(port)`**: bind the session to the bridge listening
  on that socket path or loopback TCP port. The agent uses them only when the user asks for a
  specific path or port; they cover bridges cuisctl does not manage (started by hand with
  `McpBridgeServer startOnPath:` or `startOn:`).
- **Unbound session**: every image tool fails with `no_image_selected`. Its message tells the
  agent to call `list_images` and ask the user which one to connect to.
- **Lost connection**: if the bound image stops or stops answering, image tools fail with
  `connection_lost`, naming the instance (or path), and the agent tells the user. The session
  stays bound; if the instance is started again, image tools work again.
- Host-side tools (`run_smalltalk`, `setup_vm_mirror`, `get_vm_source`) work unbound.

### Workflows

Connect to an existing image:

1. The user asks the agent to connect to an image.
2. The agent calls `list_images`, shows the user the instances and asks which one.
3. If the chosen instance is running with the bridge, the agent calls `select_image(<name>)`.
4. If it is stopped, the agent first runs `cuisctl start <name> --bridge` (GUI, cuisctl's
   default; `--headless` only if the user asks), then calls `select_image(<name>)`.
5. If it is running without the bridge, the agent first saves and restarts it in the same mode:
   `cuisctl stop <name> --save`, then `cuisctl start <name> --bridge` (with `--headless` if it
   was running headless), then calls `select_image(<name>)`. If the save fails (`not_saved`), the
   agent stops there and tells the user; it does not start the image again.

Start a new image and connect to it:

1. The agent runs `cuisctl create <name>` and `cuisctl start <name> --bridge`.
2. The agent confirms with the user that this is the image to connect to.
3. The agent calls `select_image(<name>)`.

Connect to a specific socket or port:

1. The user asks the agent to connect to the bridge on a given socket path or port.
2. The agent calls `select_image(path: <path>)` or `select_image(port: <port>)`.

All three only work in an unbound session. Choosing the image is the user's decision; starting,
saving and restarting the chosen image is the agent's, with no further confirmation.

## Constraints

- macOS (and Unix) only, as cuisctl and `run_smalltalk` already are: Unix sockets come from the
  VM's Unix socket code (`platforms/unix/plugins/SocketPlugin/sqUnixSocket.c`); the Windows VM's
  socket code is different.
- The wire protocol over the socket is unchanged: `PROTOCOL_VERSION` stays the same.
- Affects `mcp-bridge/image/MCP-Bridge.pck.st` (`startOnPath:`, socket file cleanup),
  `cuisctl/` (socket path, name length check, folder mode, status, removing `port_in_use`),
  `mcp-bridge/server/` (`list_images`, `select_image`, `no_image_selected`, `already_bound`,
  `connection_lost`, connecting by path) and the cuisctl skill (the workflows above).
- The server stays independent from cuisctl's code: it reads only cuisctl's documented state
  files, not its modules.
- The server cannot verify that the agent asked the user. The rule is stated in the tools'
  descriptions, the `no_image_selected` message and the cuisctl skill.

### Spike findings (2026-12-28)

A transient headless Cuis listened on a Unix socket at cuisctl-style paths and a Node client
(`net.connect({ path })`) exchanged a line with it:

- 51 and 103 bytes worked; 104 bytes failed when resolving the address (a generic primitive
  failure, `getaddrinfo: ai_family not supported` on stderr).
- Binding failed until the new network support was active: with the old one, Cuis ignores the
  address family and makes an IPv4 socket. In a freshly loaded Network-Kernel the flag is not yet
  initialized and reads as old.
- The socket file stays on disk after the listener is closed.
- The file was created `srwxr-xr-x` in a `drwxr-xr-x` folder; whether macOS refuses other users'
  connections by these modes was not tested.
- `SocketAddressInformation>>listenWithBacklog:` is not usable for the local family (it requires
  the TCP protocol, which the VM does not report for it); the listener is made with
  `Socket newTCP:`, `bindTo:` and `listenWithBacklog:`.

## Out of scope

- One session talking to several images, or switching images mid-session.
- Subagents within one session using different images.
- Bridge tools to create, start or stop images (cuisctl does that).
- Discovering hand-started bridges; they are reached only by a path or port the user names.
- Remote images, and Windows.

## Success criteria

- Two instances started with `--bridge` run at the same time, each on its own socket.
- `list_images` shows every cuisctl instance, whether its bridge is on, and its socket path.
- In an unbound session, every image tool returns `no_image_selected`, even with one image
  running.
- After the user picks an image, `select_image` binds the session and image tools work.
- A bound session cannot select another image.
- Choosing a stopped instance starts it with the bridge and binds the session to it.
- Choosing an instance running without the bridge saves it, restarts it with the bridge in the
  same mode and binds the session to it; its unsaved changes survive.
- When the bound image stops, image tools return `connection_lost`; when it starts again, they
  work again in the same session.
- The agent can create and start a new instance with cuisctl and, after the user confirms, use it
  in the same session.
- `cuisctl create` refuses a name whose socket path would exceed 103 bytes.
- A stale socket file left by a crashed VM does not prevent the next `start --bridge`.
- A hand-started bridge is reachable with `select_image(path)` or `select_image(port)` when the
  user names its path or port.
