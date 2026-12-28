/**
 * Wire protocol types for the Cuis MCP Bridge.
 *
 * This file mirrors `mcp-bridge/PROTOCOL.md`, the single source of truth for the wire
 * protocol between the bridge process (this Node/TypeScript process) and the Cuis-side
 * `McpBridgeServer` / `McpBridgeConnection`. Any change here must be made in lockstep with
 * that document.
 *
 * Pure type/constant declarations only — no runtime logic.
 */

/** The wire protocol version this bridge process is built against. */
export const PROTOCOL_VERSION = 5;

/** The ten error codes defined by the wire protocol, exact snake_case spelling. */
export type ErrorCode =
  | 'not_found'
  | 'invalid_request'
  | 'internal_error'
  | 'protocol_mismatch'
  | 'session_busy'
  | 'unreachable'
  | 'stale_revision'
  | 'text_too_large'
  | 'ui_busy'
  | 'no_ui';

/** Generic error envelope shared by every operation, including the handshake. */
export interface McpBridgeError {
  code: ErrorCode;
  message: string;
}

/** Generic success response envelope. */
export interface McpBridgeSuccess<T> {
  ok: true;
  result: T;
}

/** Generic error response envelope. */
export interface McpBridgeFailure {
  ok: false;
  error: McpBridgeError;
}

/** Generic response envelope: either a success carrying `result`, or a failure carrying `error`. */
export type McpBridgeResponse<T> = McpBridgeSuccess<T> | McpBridgeFailure;

/** `instance` or `class` side, used by `list_methods` and `get_method_source`. */
export type Side = 'instance' | 'class';

// --- Per-operation params/result shapes -----------------------------------------------

export interface ListCategoriesParams {}
export type ListCategoriesResult = string[];

export interface ListClassesParams {
  category: string;
}
export type ListClassesResult = string[];

export interface ListProtocolsParams {
  class: string;
}
export interface ListProtocolsResult {
  instance: string[];
  class: string[];
}

export interface ListMethodsParams {
  class: string;
  protocol: string;
  side: Side;
}
export type ListMethodsResult = string[];

export interface GetMethodSourceParams {
  class: string;
  selector: string;
  side: Side;
}
export type GetMethodSourceResult = string;

export interface GetClassDefinitionParams {
  class: string;
}
export interface GetClassDefinitionResult {
  superclass: string | null;
  instance_variable_names: string[];
  class_variable_names: string[];
  category: string;
}

export interface GetClassCommentParams {
  class: string;
}
export type GetClassCommentResult = string | null;

/** One row of a list_senders_of/list_implementors_of result: a method, identified the
 * same way get_method_source and list_methods already identify one. */
export interface MethodReferenceEntry {
  class: string;
  selector: string;
  side: Side;
}

export interface ListSendersOfParams {
  selector: string;
}
export type ListSendersOfResult = MethodReferenceEntry[];

export interface ListImplementorsOfParams {
  selector: string;
}
export type ListImplementorsOfResult = MethodReferenceEntry[];

export interface GetVmVersionParams {}
export type GetVmVersionResult = string;

export interface GetPlatformNameParams {}
export type GetPlatformNameResult = string;

export interface GetPlatformSubtypeParams {}
export type GetPlatformSubtypeResult = string;

export interface GetLoadedModulesParams {}
export interface GetLoadedModulesResult {
  builtin: string[];
  loaded: string[];
}

export interface ReadWorkspaceParams {}
/** Everything but `open` is null when the shared workspace is not open. */
export interface ReadWorkspaceResult {
  open: boolean;
  text: string | null;
  revision: string | null;
  selection: string | null;
}

export interface WriteWorkspaceParams {
  text: string;
  mode?: 'append' | 'replace';
  revision?: string;
}
export interface WriteWorkspaceResult {
  created: boolean;
  revision: string | null;
}

export interface GetUiStateParams {}

/**
 * A text copied from the screen: a pane's text or a selection, cut to fit the size limit.
 * `size` is the full text's length in UTF-8 bytes.
 */
export interface UiText {
  text: string;
  truncated: boolean;
  size: number;
}

/**
 * A text pane of a window, named as `focus.pane` names it. From `context` it has its own
 * `selection`, with or without the focus; from `text`, also its text.
 */
export interface UiPane extends Partial<UiText> {
  pane: string;
  selection: UiText | null;
}

/** One debugger frame; `class`, `side` and `selector` are what get_method_source takes. */
export interface UiFrame {
  index: number;
  id: string;
  method: string;
  class: string;
  side: Side;
  selector: string;
  receiver_class: string;
  block: boolean;
}

/**
 * One window. Fields of a level above the snapshot's are absent, not null. `kind` is a string
 * so that kinds added later still parse; a consumer treats an unknown kind as "Other".
 */
export interface UiWindow {
  // layout
  id: string;
  title: string;
  kind: 'Browser' | 'Debugger' | 'Inspector' | 'Workspace' | 'Transcript' | 'Other' | string;
  window_class: string;
  collapsed: boolean;
  notifier?: boolean;
  agent_workspace?: boolean;
  unreadable?: true;
  // context: Browser
  category?: string | null;
  class?: string | null;
  side?: Side | null;
  protocol?: string | null;
  selector?: string | null;
  unaccepted_edits?: boolean;
  // context: Debugger
  error?: string | null;
  frames?: UiFrame[];
  more_frames?: boolean;
  selected_frame?: number | null;
  // context: Inspector
  object_class?: string;
  selected_field?: string | null;
  // context: every kind (text fields from `text`)
  panes?: UiPane[];
}

/** The result at `off`: only the level, the levels and why nothing is shown. */
export interface UiStateOff {
  level: 'off';
  levels: string[];
  message: string;
}

/** The result above `off`; `level` is a string so that levels added later still parse. */
export interface UiStateSnapshot {
  level: string;
  levels: string[];
  windows: UiWindow[];
  active_window: string | null;
  focus: { window: string; pane: string | null } | null;
  /** The focused pane's selection; with no focus, the first in the active window's panes. */
  selection?: UiText | null;
  /** Where `selection` comes from, or null when it is null. */
  selection_from?: { window: string; pane: string | null } | null;
  truncated?: boolean;
}

export type GetUiStateResult = UiStateOff | UiStateSnapshot;

// --- Generic request envelope and per-operation discriminated union --------------------

/** Generic request envelope: any operation name paired with a params object. */
export interface McpBridgeRequest {
  op: string;
  params: Record<string, unknown>;
}

/** Discriminated union of the 16 operations' requests. */
export type McpBridgeOperationRequest =
  | { op: 'list_categories'; params: ListCategoriesParams }
  | { op: 'list_classes'; params: ListClassesParams }
  | { op: 'list_protocols'; params: ListProtocolsParams }
  | { op: 'list_methods'; params: ListMethodsParams }
  | { op: 'get_method_source'; params: GetMethodSourceParams }
  | { op: 'get_class_definition'; params: GetClassDefinitionParams }
  | { op: 'get_class_comment'; params: GetClassCommentParams }
  | { op: 'list_senders_of'; params: ListSendersOfParams }
  | { op: 'list_implementors_of'; params: ListImplementorsOfParams }
  | { op: 'get_vm_version'; params: GetVmVersionParams }
  | { op: 'get_platform_name'; params: GetPlatformNameParams }
  | { op: 'get_platform_subtype'; params: GetPlatformSubtypeParams }
  | { op: 'get_loaded_modules'; params: GetLoadedModulesParams }
  | { op: 'read_workspace'; params: ReadWorkspaceParams }
  | { op: 'write_workspace'; params: WriteWorkspaceParams }
  | { op: 'get_ui_state'; params: GetUiStateParams };

// --- Handshake --------------------------------------------------------------------------

export interface HandshakeParams {
  protocol_version: number;
}

export interface HandshakeRequest {
  op: 'handshake';
  params: HandshakeParams;
}

export interface HandshakeResult {
  protocol_version: number;
}

export type HandshakeResponse = McpBridgeResponse<HandshakeResult>;
