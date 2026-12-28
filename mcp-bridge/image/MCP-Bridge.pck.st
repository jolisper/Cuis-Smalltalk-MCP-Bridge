'From Cuis7.8 [latest update: #7959] on 3 September 2026 at 8:55:58 pm'!
'Description '!
!provides: 'MCP-Bridge' 1 4!
!requires: 'Cuis-Base' 60 5557 nil!
!requires: 'JSON' 1 29 nil!
!requires: 'Network-Kernel' 1 12 nil!
SystemOrganization addCategory: #'MCP-Bridge'!

!classDefinition: #McpBridgeServer category: #'MCP-Bridge'!
Object subclass: #McpBridgeServer
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'MCP-Bridge'!
!classDefinition: 'McpBridgeServer class' category: #'MCP-Bridge'!
McpBridgeServer class
	instanceVariableNames: 'connectionQueue activeSocket pollProcess inactivityTimeoutSeconds activeSocketLastActivityAt verbose treatAsVisibleUI'!

!classDefinition: #McpBridgeConnection category: #'MCP-Bridge'!
Object subclass: #McpBridgeConnection
	instanceVariableNames: 'socket process'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'MCP-Bridge'!
!classDefinition: 'McpBridgeConnection class' category: #'MCP-Bridge'!
McpBridgeConnection class
	instanceVariableNames: ''!

!classDefinition: #McpBridgeConnectionQueue category: #'MCP-Bridge'!
ConnectionQueue subclass: #McpBridgeConnectionQueue
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'MCP-Bridge'!

!classDefinition: #McpBridgeSharedWorkspace category: #'MCP-Bridge'!
Object subclass: #McpBridgeSharedWorkspace
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'MCP-Bridge'!
!classDefinition: 'McpBridgeSharedWorkspace class' category: #'MCP-Bridge'!
McpBridgeSharedWorkspace class
	instanceVariableNames: 'window revisionKey'!

!classDefinition: #McpBridgeUIState category: #'MCP-Bridge'!
Object subclass: #McpBridgeUIState
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'MCP-Bridge'!
!classDefinition: 'McpBridgeUIState class' category: #'MCP-Bridge'!
McpBridgeUIState class
	instanceVariableNames: 'chosenLevel windowIds frameIds lastId'!

!classDefinition: #McpBridgeUISnapshot category: #'MCP-Bridge'!
Object subclass: #McpBridgeUISnapshot
	instanceVariableNames: 'level world windows texts'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'MCP-Bridge'!
!classDefinition: 'McpBridgeUISnapshot class' category: #'MCP-Bridge'!
McpBridgeUISnapshot class
	instanceVariableNames: ''!

!McpBridgeServer commentStamp: 'jlp 3/Sep/2026 20:55:58' prior: 0!
I am a single-session, loopback-only, polling-based TCP server. I accept at most one active connection at a time, on 127.0.0.1 only; a second connection attempt while one is already active is rejected with a "session_busy" error and closed. An inactive active connection is freed after `inactivityTimeoutSeconds` of silence, so a subsequent connection attempt can take its place.

My class-side `pollLoop` process periodically checks the active connection's inactivity timeout and accepts (or rejects) incoming connections queued by my `McpBridgeConnectionQueue`. Send `startOn:` to start listening on a port, and `stop` to shut down.

Send `verbose: true` (before or after `startOn:`) to have connection/request activity — accepted and rejected connections, inactivity-driven cleanup, and each request's op and params — logged via `Transcript log:`. Off by default. Millisecond-precision timestamps and the logging Process' identity only appear on each entry if `Transcript logToFile:`/`logToStdout:` is also enabled (see `Transcript` class comment); without those, entries still show live in the Transcript window, just untimestamped.!

!McpBridgeConnection commentStamp: 'jlp 3/Sep/2026 23:55:00' prior: 0!
I own the request loop for one accepted socket. I read each request line, decode it with `Json`, and dispatch it by its `op` name to a handler method: `handshake`, VM/platform operations (`get_vm_version`, `get_platform_name`, `get_platform_subtype`, `get_loaded_modules`), plus reflection operations (`list_categories`, `list_classes`, `list_protocols`, `list_methods`, `get_method_source`, `get_class_definition`, `get_class_comment`, `list_implementors_of`, `list_senders_of`) that query the running image's class/method organization, the shared workspace operations (`read_workspace`, `write_workspace`), which `McpBridgeSharedWorkspace` carries out in the UI process, and `get_ui_state`, a snapshot of the user interface that `McpBridgeUISnapshot` takes there up to the level the user set in `McpBridgeUIState`. Each handler replies with a success or error envelope. I run my request loop in my own forked `Process`.!

!McpBridgeSharedWorkspace commentStamp: 'claude 26/Dec/2026 12:00:00' prior: 0!
I am the one "Agent Workspace" window through which the user and an AI assistant exchange code. I only read and write its text; only the user evaluates it. I know nothing about sockets or JSON.

My class side holds the window, so it outlives connections and is saved with the image. The window itself identifies the shared workspace, never its title. All my methods must run in the UI process.

A revision identifies the text at one moment. It is a hash with a key of the window, taken from the text as it was before syntax highlighting, which turns `_`, `:=` and `^` into arrow characters.

Operations answer through one of two blocks: `answerBlock`, with a dictionary, or `refusalBlock`, with an error code and a message, in which case nothing changed. A write calls `answerBlock` as soon as the text has changed and refreshes the window afterwards, because highlighting a large text takes seconds.!

!McpBridgeUIState commentStamp: 'claude 27/Dec/2026 12:00:00' prior: 0!
I hold what only the user decides: how much of the user interface the AI assistant may see, as one level of an ordered scale. Only the user changes it, from the World menu; no request does. I also give the windows and debugger frames a snapshot lists their identifiers.

My class side keeps the level, so it outlives connections and is saved with the image. I store the name of the level chosen, or nil if the user never chose one, which means the highest level I know. A later package adds levels by appending to `levels`.

Identifiers are kept in registries that do not keep their objects alive. They come from one counter started from the clock, so one is never given to another object while the image runs.!

!McpBridgeUISnapshot commentStamp: 'claude 27/Dec/2026 12:00:00' prior: 0!
I describe the user interface at one moment, up to a visibility level: its windows, the focus, what each tool points at and the text of its panes. I am made in the UI process for one request and answer through the same blocks as McpBridgeSharedWorkspace. I know nothing about sockets.

I only read. I send messages to windows, panes and tool models, as the UI does when it draws them, and read the variables of the tools instead of the accessors that would change them. I never send a message to an object a tool shows (an inspected object, a receiver, an argument, an exception): class names come from mirror primitives. No level includes a value of such an object.

The fields of a level higher than mine are absent from what I answer, not null.!

!McpBridgeConnection class methodsFor: 'instance creation' stamp: 'jlp 3/Sep/2026 20:55:58'!
on: aSocket
	^ self new setSocket: aSocket! !

!McpBridgeConnection class methodsFor: 'accessing' stamp: 'jlp 3/Sep/2026 20:55:58'!
protocolVersion
	^ 5! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 3/Sep/2026 20:55:58'!
setSocket: aSocket
	socket := aSocket! !

!McpBridgeConnection methodsFor: 'starting' stamp: 'jlp 3/Sep/2026 20:55:58'!
start
	process := [self requestLoop] newProcess.
	process priority: Processor highIOPriority.
	process name: 'McpBridgeConnection request loop'.
	process resume.! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
requestLoop
	| received |
	received := ''.
	[
		| data |
		data := [socket receiveDataTimeout: 5] on: Error do: [:ex |
			McpBridgeServer logConnectionEndedFor: socket dueTo: ex.
			^self].
		data isEmpty ifFalse: [
			McpBridgeServer noteActivityFor: socket.
			received := [self processLinesIn: received, data searchingFrom: received size + 1] on: Error do: [:ex |
				"Requests handle their own errors, so what failed here is sending a reply"
				McpBridgeServer logConnectionEndedFor: socket dueTo: ex.
				^self ] ].
		"An empty read means either a real timeout with no data (socket still open — keep
		waiting) or the peer closed (socket no longer connected) — only the latter should
		end the loop. Conflating the two used to silently kill this process on a mere
		timeout, orphaning the TCP connection with nothing left to service it."
		socket isConnected ifFalse: [
			McpBridgeServer log: 'connection ended: peer closed'.
			^self ]
	] repeat! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
processLinesIn: received searchingFrom: anIndex
	"Process every complete line in received, and answer the unfinished rest. The part before
	anIndex is already known to have no line end."
	| start end rest |
	start := 1.
	end := received indexOf: Character lf startingAt: anIndex.
	[ end > 0 and: [ socket isValid ] ] whileTrue: [
		"Keep the line end: the Json parser needs it to find where a // comment stops"
		self processLine: (received copyFrom: start to: end) asByteArray.
		start := end + 1.
		end := received indexOf: Character lf startingAt: start ].
	rest := received copyFrom: start to: received size.
	(rest size > self maxLineSize and: [ socket isValid ]) ifTrue: [
		self sendError: 'invalid_request' message: 'request line is longer than ', self maxLineSize printString, ' bytes'.
		socket closeAndDestroy: 1 ].
	^ rest! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
maxLineSize
	"In bytes. Leaves room for the largest accepted workspace text with every byte escaped."
	^ 1024 * 1024! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
processLine: lineBytes
	| request op selector |
	(self encodingProblemIn: lineBytes) ifNotNil: [ :problem |
		^self sendError: 'invalid_request' message: problem ].
	request := self parseRequest: (UnicodeString fromUtf8Bytes: (self joinSurrogatePairsIn: lineBytes)).
	request ifNil: [ ^self sendError: 'invalid_request' message: 'malformed JSON request' ].
	[
		op := request at: 'op' ifAbsent: [nil].
		self logRequest: request.
		selector := self operationHandlers at: op ifAbsent: [nil].
		selector
			ifNotNil: [ self perform: selector with: request ]
			ifNil: [ self sendError: 'invalid_request' message: 'unrecognized operation: ', op ]
	] on: Error do: [:ex |
		self sendError: 'internal_error' message: 'unexpected error handling request: ', ex messageText ]! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
encodingProblemIn: lineBytes
	"Answer why the text in lineBytes could not be kept exactly, or nil if it can"
	(self isValidUtf8: lineBytes) ifFalse: [ ^'request is not valid UTF-8' ].
	(String findString: #[16rEF 16rBB 16rBF] in: lineBytes startingAt: 1) > 0 ifTrue: [ ^self byteOrderMarkMessage ].
	^ self escapeProblemIn: lineBytes! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
byteOrderMarkMessage
	"The string streams of Cuis skip this character, so it would be lost silently"
	^ 'request contains U+FEFF (byte order mark), which Cuis cannot keep'! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
isValidUtf8: bytes
	"Character class>>isValidUtf8: accepts surrogates, overlong sequences and values above
	16r10FFFF. A sequence is one of those depending only on its first two bytes."
	(Character isValidUtf8: bytes) ifFalse: [ ^false ].
	1 to: bytes size - 1 do: [ :i | | first second |
		first := bytes at: i.
		first >= 16rC0 ifTrue: [
			second := bytes at: i + 1.
			(first < 16rC2 or: [
				(first = 16rE0 and: [ second < 16rA0 ]) or: [
				(first = 16rED and: [ second >= 16rA0 ]) or: [
				(first = 16rF0 and: [ second < 16r90 ]) or: [
				(first = 16rF4 and: [ second >= 16r90 ]) or: [
				first > 16rF4 ]]]]]) ifTrue: [ ^false ] ] ].
	^ true! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
escapeProblemIn: lineBytes
	"Look for \u escapes that stand for a byte order mark or for half of a surrogate pair"
	| i high codePoint |
	high := false.	"whether the previous character was a high surrogate still waiting for its low one"
	i := lineBytes indexOf: $\ asciiValue.
	[ i > 0 and: [ i < lineBytes size ] ] whileTrue: [
		codePoint := self codePointOfEscapeAt: i in: lineBytes.
		codePoint = 16rFEFF ifTrue: [ ^self byteOrderMarkMessage ].
		(codePoint between: 16rDC00 and: 16rDFFF) = high ifFalse: [ ^self unpairedSurrogateMessage ].
		high := codePoint between: 16rD800 and: 16rDBFF.
		i := i + (codePoint = 0 ifTrue: [ 2 ] ifFalse: [ 6 ]).
		(high and: [ (lineBytes at: i ifAbsent: [ 0 ]) ~= $\ asciiValue ]) ifTrue: [ ^self unpairedSurrogateMessage ].
		i := lineBytes indexOf: $\ asciiValue startingAt: i ].
	^ nil! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
unpairedSurrogateMessage
	^ 'request contains an unpaired surrogate, which is not valid Unicode'! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
codePointOfEscapeAt: anIndex in: lineBytes
	"Answer the value of the \uXXXX escape at anIndex, or 0 if it is another escape"
	| value |
	((lineBytes at: anIndex + 1) = $u asciiValue and: [ anIndex + 5 <= lineBytes size ]) ifFalse: [ ^0 ].
	value := 0.
	anIndex + 2 to: anIndex + 5 do: [ :i | | digit |
		digit := (Character codePoint: (lineBytes at: i)) asUppercase digitValue.
		(digit between: 0 and: 15) ifFalse: [ ^0 ].
		value := value * 16 + digit ].
	^ value! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
joinSurrogatePairsIn: lineBytes
	"Answer lineBytes with each escaped surrogate pair replaced by the character it stands for,
	because Json turns every \u escape into a character of its own. Pairs are known to be complete."
	^ ByteArray streamContents: [ :joined | | start i |
		start := 1.
		i := lineBytes indexOf: $\ asciiValue.
		[ i > 0 and: [ i < lineBytes size ] ] whileTrue: [ | codePoint |
			codePoint := self codePointOfEscapeAt: i in: lineBytes.
			(codePoint between: 16rD800 and: 16rDBFF)
				ifTrue: [
					codePoint := codePoint - 16rD800 * 1024 + (self codePointOfEscapeAt: i + 6 in: lineBytes) - 16rDC00 + 16r10000.
					joined
						nextPutAll: (lineBytes copyFrom: start to: i - 1);
						nextPutAll: (Character utf8BytesOf: codePoint).
					start := i + 12.
					i := start ]
				ifFalse: [ i := i + 2 ].
			i := lineBytes indexOf: $\ asciiValue startingAt: i ].
		joined nextPutAll: (lineBytes copyFrom: start to: lineBytes size) ]! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
logRequest: request
	McpBridgeServer verbose ifTrue: [ McpBridgeServer log: (self descriptionForLogOf: request) ]! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
descriptionForLogOf: request
	"The text of the shared workspace is the user's, so it is never logged. Neither are the params of
	get_ui_state, which takes none."
	| op params text |
	op := request at: 'op' ifAbsent: [nil].
	op = 'get_ui_state' ifTrue: [ ^ 'request: ', op ].
	(#('read_workspace' 'write_workspace') includes: op) ifTrue: [
		text := self paramNamed: 'text' from: request.
		^ 'request: ', op, ((text isKindOf: CharacterSequence)
			ifTrue: [ ', text of ', text asUtf8Bytes size printString, ' bytes' ]
			ifFalse: [ '' ]) ].
	params := request at: 'params' ifAbsent: [nil].
	^ 'request: ', op printString, ' params: ', (params ifNil: ['nil'] ifNotNil: [Json render: params])! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 19/Sep/2026 19:35:00'!
operationHandlers
	^ Dictionary new
		at: 'handshake' put: #handleHandshake:;
		at: 'get_vm_version' put: #handleGetVmVersion:;
		at: 'get_platform_name' put: #handleGetPlatformName:;
		at: 'get_platform_subtype' put: #handleGetPlatformSubtype:;
		at: 'get_loaded_modules' put: #handleGetLoadedModules:;
		at: 'list_categories' put: #handleListCategories:;
		at: 'list_classes' put: #handleListClasses:;
		at: 'list_protocols' put: #handleListProtocols:;
		at: 'list_methods' put: #handleListMethods:;
		at: 'get_method_source' put: #handleGetMethodSource:;
		at: 'get_class_definition' put: #handleGetClassDefinition:;
		at: 'get_class_comment' put: #handleGetClassComment:;
		at: 'list_implementors_of' put: #handleListImplementorsOf:;
		at: 'list_senders_of' put: #handleListSendersOf:;
		at: 'read_workspace' put: #handleReadWorkspace:;
		at: 'write_workspace' put: #handleWriteWorkspace:;
		at: 'get_ui_state' put: #handleGetUiState:;
		yourself! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 3/Sep/2026 20:55:58'!
parseRequest: line
	^ [Json readFrom: (ReadStream on: line)]
		on: Error
		do: [:ex | ex return: nil]! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 3/Sep/2026 20:55:58'!
handleHandshake: request
	| receivedVersion |
	receivedVersion := self paramNamed: 'protocol_version' from: request.
	receivedVersion = self class protocolVersion
		ifTrue: [
			self sendSuccess: (OrderedDictionary new
				at: 'protocol_version' put: self class protocolVersion;
				yourself)]
		ifFalse: [
			self sendError: 'protocol_mismatch' message: 'protocol version mismatch: expected ', self class protocolVersion printString, ', got ', receivedVersion printString.
			socket destroy]! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 3/Sep/2026 20:55:58'!
handleGetVmVersion: request
	self sendSuccess: Smalltalk vmVersion! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 3/Sep/2026 20:55:58'!
handleGetPlatformName: request
	self sendSuccess: Smalltalk platformName! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 3/Sep/2026 20:55:58'!
handleGetPlatformSubtype: request
	self sendSuccess: Smalltalk platformSubtype! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 19/Sep/2026 20:00:00'!
handleGetLoadedModules: request
	self sendSuccess: (OrderedDictionary new
		at: 'builtin' put: (Smalltalk listBuiltinModules collect: [:each | each asString]) asArray;
		at: 'loaded' put: (Smalltalk listLoadedModules collect: [:each | each asString]) asArray;
		yourself)! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 3/Sep/2026 20:55:58'!
handleListCategories: request
	self sendSuccess: (self sortedStringArrayFrom: SystemOrganization categories)! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 3/Sep/2026 21:00:00'!
handleListClasses: request
	| category |
	category := self paramNamed: 'category' from: request.
	(SystemOrganization categories includes: category asSymbol)
		ifFalse: [ ^self sendError: 'not_found' message: 'category not found: ''', category, '''' ].
	self sendSuccess: (self sortedStringArrayFrom: (SystemOrganization listAtCategoryNamed: category))! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 4/Sep/2026 12:00:00'!
handleListProtocols: request
	| aClass |
	aClass := self resolveClassFromRequest: request.
	aClass ifNil: [^self].
	self sendSuccess: (OrderedDictionary new
		at: 'instance' put: (self sortedStringArrayFrom: aClass organization categories);
		at: 'class' put: (self sortedStringArrayFrom: aClass class organization categories);
		yourself)! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 4/Sep/2026 18:30:00'!
handleListMethods: request
	| protocol side aClass target |
	protocol := self paramNamed: 'protocol' from: request.
	aClass := self resolveClassFromRequest: request.
	aClass ifNil: [^self].
	side := self resolveSide: (self paramNamed: 'side' from: request).
	side ifNil: [^self].
	target := self target: aClass forSide: side.
	(target organization categories includes: protocol asSymbol)
		ifFalse: [ ^self sendError: 'not_found' message: 'protocol not found: ''', protocol, '''' ].
	self sendSuccess: (self sortedStringArrayFrom: (target organization listAtCategoryNamed: protocol asSymbol))! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 4/Sep/2026 22:00:00'!
handleGetMethodSource: request
	| selector side aClass target method |
	selector := self paramNamed: 'selector' from: request.
	aClass := self resolveClassFromRequest: request.
	aClass ifNil: [^self].
	side := self resolveSide: (self paramNamed: 'side' from: request).
	side ifNil: [^self].
	target := self target: aClass forSide: side.
	method := target compiledMethodAt: selector asSymbol ifAbsent: [nil].
	method ifNil: [^self sendError: 'not_found' message: 'method not found: ', target name, '>>', selector].
	self sendSuccess: method sourceCode! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 4/Sep/2026 23:00:00'!
handleGetClassDefinition: request
	| aClass superclassName |
	aClass := self resolveClassFromRequest: request.
	aClass ifNil: [^self].
	superclassName := aClass superclass ifNotNil: [:aSuperclass | aSuperclass name asString].
	self sendSuccess: (OrderedDictionary new
		at: 'superclass' put: superclassName;
		at: 'instance_variable_names' put: (aClass instVarNames collect: [:each | each asString]) asArray;
		at: 'class_variable_names' put: (aClass classVarNames collect: [:each | each asString]) asArray;
		at: 'category' put: aClass category asString;
		yourself)! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 4/Sep/2026 23:50:00'!
handleGetClassComment: request
	| aClass |
	aClass := self resolveClassFromRequest: request.
	aClass ifNil: [^self].
	self sendSuccess: (aClass hasComment ifTrue: [aClass comment] ifFalse: [nil])! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 19/Sep/2026 19:35:00'!
handleListImplementorsOf: request
	| selector |
	selector := self selectorParamFrom: request.
	selector ifNil: [^self].
	self sendSuccess: (self methodReferenceArrayFrom: (Smalltalk allImplementorsOf: selector asSymbol))! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 19/Sep/2026 21:30:00'!
handleListSendersOf: request
	| selector |
	selector := self selectorParamFrom: request.
	selector ifNil: [^self].
	self sendSuccess: (self methodReferenceArrayFrom: (Smalltalk allCallsOn: selector asSymbol))! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
handleReadWorkspace: request
	self serveInUI: [ :answer :refuse |
		McpBridgeSharedWorkspace readAnswering: answer refusing: refuse ]! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
handleWriteWorkspace: request
	| params text mode revision |
	params := request at: 'params' ifAbsent: [nil].
	(params isKindOf: Dictionary) ifFalse: [ params := Dictionary new ].
	text := params at: 'text' ifAbsent: [nil].
	mode := params at: 'mode' ifAbsent: ['append'].
	revision := params at: 'revision' ifAbsent: [nil].
	(self problemWithWriteOf: text mode: mode revision: revision hasRevision: (params includesKey: 'revision')) ifNotNil: [ :problem |
		^self sendError: 'invalid_request' message: problem ].
	self serveInUI: [ :answer :refuse |
		mode = 'append'
			ifTrue: [ McpBridgeSharedWorkspace append: text answering: answer refusing: refuse ]
			ifFalse: [ McpBridgeSharedWorkspace replaceWith: text revision: revision answering: answer refusing: refuse ]]! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 27/Dec/2026 12:00:00'!
handleGetUiState: request
	"Its params are ignored: none changes the level, which only the user sets in the image. When
	sharing is off, answer at once, without the UI. The snapshot reads the level again, as the user
	may have changed it while the request was waiting."
	McpBridgeUIState level = 'off' ifTrue: [ ^ self sendSuccess: McpBridgeUISnapshot offResult ].
	self serveInUI: [ :answer :refuse |
		McpBridgeUISnapshot takeAnswering: answer refusing: refuse ]! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
problemWithWriteOf: text mode: mode revision: revision hasRevision: hasRevision
	"Answer why the params of a write are not valid, or nil if they are"
	(text isKindOf: CharacterSequence) ifFalse: [ ^'missing or invalid text param' ].
	(mode = 'append' or: [ mode = 'replace' ]) ifFalse: [ ^'invalid mode param: it must be "append" or "replace"' ].
	(hasRevision and: [ (revision isKindOf: CharacterSequence) not ])
		ifTrue: [ ^'invalid revision param: it must be a string' ].
	mode = 'replace' ifTrue: [ ^nil ].
	hasRevision ifTrue: [ ^'revision is only accepted with mode "replace", since append does not check it' ].
	text isEmpty ifTrue: [ ^'text is empty, so there is nothing to append' ].
	^ nil! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
serveInUI: aTwoArgBlock
	"Run aTwoArgBlock in the UI process, between user interactions, and send the reply it gives to
	one of its arguments: a block for a result and a block for an error code and message. The rest
	of aTwoArgBlock, after giving the reply, runs once the reply can be sent.
	Whoever claims the request first, the UI or this process after waiting for too long, decides
	whether it runs. So a request reported as busy never runs later."
	| mutex pending claim replied reply |
	self hasVisibleUI ifFalse: [
		^self sendError: 'no_ui' message: 'this image has no visible user interface' ].
	mutex := Semaphore forMutualExclusion.
	pending := true.
	claim := [ mutex critical: [ | claimed | claimed := pending. pending := false. claimed ]].
	replied := Semaphore new.
	reply := [ self sendError: 'internal_error' message: 'the operation was interrupted' ].
	[
		UISupervisor whenUIinSafeState: [
			claim value ifTrue: [
				[ self runInUI: aTwoArgBlock replyingWith: [ :aBlock | reply := aBlock. replied signal ]]
					ensure: [ replied signal ]]].
		(replied waitTimeoutSeconds: self uiTimeoutSeconds) ifTrue: [
			claim value ifTrue: [
				^self sendError: 'ui_busy' message: 'the Cuis user interface did not respond within ', self uiTimeoutSeconds printString, ' seconds; nothing was done' ].
			"It is already running, so it will reply"
			replied wait ]
	] ensure: claim.
	reply value! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
runInUI: aTwoArgBlock replyingWith: replyBlock
	"An error must not open a debugger, nor turn into a failure a change that was already made"
	| hasReplied |
	hasReplied := false.
	[
		aTwoArgBlock
			value: [ :result |
				hasReplied := true.
				replyBlock value: [ self sendSuccess: result ]]
			value: [ :code :message |
				hasReplied := true.
				replyBlock value: [ self sendError: code message: message ]]
	] on: Error do: [ :ex |
		hasReplied
			ifTrue: [ McpBridgeServer log: 'error after replying: ', ex class name, ' - ', ex messageText ]
			ifFalse: [ replyBlock value: [
				self sendError: 'internal_error' message: 'unexpected error handling request: ', ex messageText ]]]! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
uiTimeoutSeconds
	"Less than the 5 seconds the client waits for a reply"
	^ 3! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
hasVisibleUI
	"Smalltalk isHeadless does not know about -headless, with which there is a world nobody sees"
	McpBridgeServer treatAsVisibleUI ifTrue: [ ^true ].
	(UISupervisor ui isNil or: [ Smalltalk isHeadless ]) ifTrue: [ ^false ].
	Smalltalk vmOptionsDo: [ :option :i | option = '-headless' ifTrue: [ ^false ]].
	^ true! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 19/Sep/2026 21:30:00'!
selectorParamFrom: request
	| selector |
	selector := self paramNamed: 'selector' from: request.
	(selector isKindOf: CharacterSequence)
		ifFalse: [
			self sendError: 'invalid_request' message: 'missing or invalid selector param'.
			^nil ].
	^selector! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 19/Sep/2026 21:30:00'!
methodReferenceArrayFrom: aMethodReferenceCollection
	| sorted |
	sorted := aMethodReferenceCollection
		asSortedCollection: [:a :b |
			a classSymbol asString = b classSymbol asString
				ifTrue: [
					a classIsMeta = b classIsMeta
						ifTrue: [ a methodSymbol asString <= b methodSymbol asString ]
						ifFalse: [ a classIsMeta not ] ]
				ifFalse: [ a classSymbol asString <= b classSymbol asString ]].
	^ (sorted collect: [:each |
		OrderedDictionary new
			at: 'class' put: each classSymbol asString;
			at: 'selector' put: each methodSymbol asString;
			at: 'side' put: (each classIsMeta ifTrue: ['class'] ifFalse: ['instance']);
			yourself]) asArray! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 4/Sep/2026 22:30:00'!
resolveClassNamed: aString
	^ Smalltalk at: aString asSymbol ifAbsent: [
		self sendError: 'not_found' message: 'class not found: ''', aString, ''''.
		nil]! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 4/Sep/2026 22:30:00'!
resolveClassFromRequest: request
	^ self resolveClassNamed: (self paramNamed: 'class' from: request)! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 4/Sep/2026 12:00:00'!
target: aClass forSide: side
	^ side = 'class' ifTrue: [aClass class] ifFalse: [aClass]! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 4/Sep/2026 12:00:00'!
resolveSide: aSide
	(aSide = 'instance' or: [aSide = 'class'])
		ifTrue: [^aSide].
	self sendError: 'not_found' message: 'side not found: ''', aSide, ''''.
	^nil! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 3/Sep/2026 20:55:58'!
paramNamed: aKey from: request
	| params |
	params := request at: 'params' ifAbsent: [nil].
	^ params ifNil: [nil] ifNotNil: [params at: aKey ifAbsent: [nil]]! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 3/Sep/2026 20:55:58'!
sortedStringArrayFrom: aCollection
	^ (aCollection asSortedCollection collect: [:each | each asString]) asArray! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 19/Sep/2026 21:30:00'!
sendSuccess: aResult
	| envelope |
	envelope := Json render: (OrderedDictionary new
		at: 'ok' put: true;
		at: 'result' put: aResult;
		yourself).
	self sendEnvelope: ((envelope copyWithout: Character lf) copyWithout: Character cr)! !

!McpBridgeConnection methodsFor: 'private' stamp: 'jlp 4/Sep/2026 17:30:00'!
sendError: aCode message: aMessage
	| envelope |
	envelope := Json render: (OrderedDictionary new
		at: 'ok' put: false;
		at: 'error' put: (OrderedDictionary new
			at: 'code' put: aCode;
			at: 'message' put: aMessage;
			yourself);
		yourself).
	self sendEnvelope: envelope! !

!McpBridgeConnection methodsFor: 'private' stamp: 'claude 26/Dec/2026 12:00:00'!
sendEnvelope: aString
	"Socket encodes by itself only some strings, not those with one byte per character"
	socket sendData: (aString , String lfString) asUtf8Bytes.
	McpBridgeServer noteActivityFor: socket! !

!McpBridgeConnectionQueue methodsFor: 'private' stamp: 'jlp 3/Sep/2026 20:55:58'!
createListeningSocketWithBacklog: aNumber
	| addressInfo sock |
	self portNumbers do: [:trialportNumber |
		addressInfo := SocketAddressInformation
			forHost: '127.0.0.1'
			service: trialportNumber asString
			flags: SocketAddressInformation passiveFlag
			addressFamily: SocketAddressInformation addressFamilyINET4
			socketType: SocketAddressInformation socketTypeStream
			protocol: SocketAddressInformation protocolTCP.
		sock := [addressInfo first listenWithBacklog: aNumber] ifError: [nil].
		sock ifNotNil: [
			portNumber := trialportNumber.
			^ sock]].
	^ nil! !

!McpBridgeConnectionQueue methodsFor: 'private' stamp: 'jlp 3/Sep/2026 20:55:58'!
listenLoop
	"Modified copy of ConnectionQueue>>listenLoop (Network-Kernel), needed only because the useOldNetwork branch below has no override hook: it binds the raw socket via #listenOn:backlogSize: with no interface argument, so here it is changed to #listenOn:backlogSize:interface: to force loopback-only binding. Keep this in sync with the original if that one changes."

	| newConnection |
	"We'll accept four simultanous connections at the same time"
	NetNameResolver useOldNetwork
		ifFalse: [ socket := self createListeningSocketWithBacklog: 4 ]
		ifTrue: [
			socket := Socket newTCP.
			socket listenOn: portNumber backlogSize: 4 interface: (NetNameResolver addressFromString: '127.0.0.1') ].
	"If the listener is not valid then the we cannot use the
	BSD style accept() mechanism."
	socket isValid ifFalse: [^self oldStyleListenLoop].
	[
		socket isValid ifFalse: [
			"socket has stopped listening for some reason"
			socket destroy.
			(Delay forMilliseconds: 10) wait.
			^self listenLoop ].
		newConnection := socket
			waitForAcceptFor: 10
			ifTimedOut: [ nil ].
		(newConnection notNil and: [newConnection isConnected]) ifTrue: [
			accessSema critical: [connections addLast: newConnection.].
			newConnection := nil.
			self changed].
		self pruneStaleConnections] repeat! !

!McpBridgeServer class methodsFor: 'accessing' stamp: 'jlp 3/Sep/2026 20:55:58'!
inactivityTimeoutSeconds
	^ inactivityTimeoutSeconds ifNil: [ 60 ]! !

!McpBridgeServer class methodsFor: 'accessing' stamp: 'jlp 3/Sep/2026 20:55:58'!
inactivityTimeoutSeconds: aNumberOfSeconds
	inactivityTimeoutSeconds := aNumberOfSeconds! !

!McpBridgeServer class methodsFor: 'accessing' stamp: 'jlp 4/Sep/2026 17:00:00'!
verbose
	^ verbose ifNil: [ false ]! !

!McpBridgeServer class methodsFor: 'accessing' stamp: 'jlp 4/Sep/2026 17:00:00'!
verbose: aBoolean
	verbose := aBoolean! !

!McpBridgeServer class methodsFor: 'accessing' stamp: 'claude 26/Dec/2026 12:00:00'!
treatAsVisibleUI
	"Whether to serve the shared workspace even when the user cannot see it. For headless tests."
	^ treatAsVisibleUI ifNil: [ false ]! !

!McpBridgeServer class methodsFor: 'accessing' stamp: 'claude 26/Dec/2026 12:00:00'!
treatAsVisibleUI: aBoolean
	treatAsVisibleUI := aBoolean! !

!McpBridgeServer class methodsFor: 'logging' stamp: 'jlp 4/Sep/2026 18:00:00'!
log: aString
	"Transcript log: is the preferred protocol (see Transcript class comment): thread-safe,
	and — when Transcript logToFile:/logToStdout: is enabled — timestamps each entry with
	millisecond precision and tags it with the logging Process, both useful here since
	pollLoop and each connection's requestLoop are separate Processes logging concurrently."
	self verbose ifTrue: [ Transcript log: '[MCP-Bridge] ', aString ]! !

!McpBridgeServer class methodsFor: 'starting' stamp: 'jlp 4/Sep/2026 17:00:00'!
startOn: aPort
	connectionQueue := McpBridgeConnectionQueue portNumber: aPort queueLength: 5.
	activeSocket := nil.
	activeSocketLastActivityAt := nil.
	pollProcess := [self pollLoop] newProcess.
	pollProcess priority: Processor highIOPriority.
	pollProcess name: 'McpBridgeServer poll'.
	pollProcess resume.
	self log: 'started on port ', aPort printString! !

!McpBridgeServer class methodsFor: 'starting' stamp: 'jlp 4/Sep/2026 17:00:00'!
stop
	pollProcess ifNotNil: [ pollProcess terminate ].
	pollProcess := nil.
	connectionQueue ifNotNil: [ connectionQueue destroy ].
	connectionQueue := nil.
	activeSocket := nil.
	activeSocketLastActivityAt := nil.
	self log: 'stopped'! !

!McpBridgeServer class methodsFor: 'private' stamp: 'jlp 3/Sep/2026 20:55:58'!
pollLoop
	[
		(Delay forMilliseconds: 50) wait.
		self checkInactivityTimeout.
		self acceptOrRejectIncomingConnection] repeat! !

!McpBridgeServer class methodsFor: 'private' stamp: 'jlp 4/Sep/2026 17:30:00'!
noteActivityFor: aSocket
	"Refresh the inactivity clock for aSocket, but only if it is still the current active
	connection — a stale/replaced connection finishing up a request after losing its
	active status must not reset the timer for whichever connection replaced it."
	(activeSocket == aSocket) ifTrue: [ activeSocketLastActivityAt := Time millisecondClockValue ]! !

!McpBridgeServer class methodsFor: 'private' stamp: 'jlp 4/Sep/2026 19:00:00'!
logConnectionEndedFor: aSocket dueTo: anException
	"Told by a connection's request loop that its receive failed. Only I know whether
	aSocket had already been superseded (e.g. freed by my own inactivity cleanup, or
	replaced by a newer connection) — if so this is an expected, unremarkable tail end of
	that, not a fresh problem, so it is logged quietly rather than as a receive error."
	(activeSocket == aSocket)
		ifTrue: [ self log: 'connection ended: receive error: ', anException class name, ' - ', anException messageText ]
		ifFalse: [ self log: 'connection closed (already superseded)' ]! !

!McpBridgeServer class methodsFor: 'private' stamp: 'jlp 4/Sep/2026 17:00:00'!
checkInactivityTimeout
	(activeSocket notNil and: [
		(Time millisecondClockValue - activeSocketLastActivityAt) / 1000.0 > self inactivityTimeoutSeconds])
		ifTrue: [
			self log: 'freed stale active connection after ', self inactivityTimeoutSeconds printString, 's of inactivity'.
			activeSocket destroy.
			activeSocket := nil.
			activeSocketLastActivityAt := nil ]! !

!McpBridgeServer class methodsFor: 'private' stamp: 'jlp 4/Sep/2026 17:00:00'!
acceptOrRejectIncomingConnection
	connectionQueue ifNotNil: [
		| newSocket |
		newSocket := connectionQueue getConnectionOrNil.
		newSocket ifNotNil: [
			(activeSocket notNil and: [activeSocket isConnected])
				ifTrue: [ self rejectAsSessionBusy: newSocket ]
				ifFalse: [
					activeSocket := newSocket.
					activeSocketLastActivityAt := Time millisecondClockValue.
					self log: 'accepted connection from ', newSocket remoteAddressString.
					(McpBridgeConnection on: newSocket) start ] ] ]! !

!McpBridgeServer class methodsFor: 'private' stamp: 'jlp 4/Sep/2026 17:00:00'!
rejectAsSessionBusy: aSocket
	self log: 'rejected connection from ', aSocket remoteAddressString, ' as session_busy'.
	[
		| envelope |
		envelope := Json render: (OrderedDictionary new
			at: 'ok' put: false;
			at: 'error' put: (OrderedDictionary new
				at: 'code' put: 'session_busy';
				at: 'message' put: 'a session is already active; only one connection is allowed at a time';
				yourself);
			yourself).
		aSocket sendData: envelope , String lfString.
		aSocket destroy.
	] on: Error do: [:ex | ex return: nil]! !

!McpBridgeSharedWorkspace class methodsFor: 'operations' stamp: 'claude 26/Dec/2026 12:00:00'!
readAnswering: answerBlock refusing: refusalBlock
	| source selection |
	self isOpen ifFalse: [
		^ answerBlock value: (self readResultOpen: false text: nil revision: nil selection: nil) ].
	source := self sourceBytesOf: window model actualContents.
	(self refuseIfTooLarge: source size with: refusalBlock) ifTrue: [ ^ self ].
	selection := self editor hasSelection ifTrue: [
		UnicodeString fromUtf8Bytes: (self sourceBytesOf: self editor selection) ].
	answerBlock value: (self
		readResultOpen: true
		text: (UnicodeString fromUtf8Bytes: source)
		revision: self revision
		selection: selection)! !

!McpBridgeSharedWorkspace class methodsFor: 'operations' stamp: 'claude 26/Dec/2026 12:00:00'!
append: aString answering: answerBlock refusing: refusalBlock
	| source addition wasOpen end |
	wasOpen := self isOpen.
	source := wasOpen ifTrue: [ self sourceBytesOf: window model actualContents ] ifFalse: [ #[] ].
	addition := aString withCuisLineEndings.
	(source isEmpty or: [ source last = Character lf codePoint ])
		ifFalse: [ addition := String lfString, addition ].
	(self refuseIfTooLarge: source size + (self sourceBytesOf: addition) size with: refusalBlock) ifTrue: [ ^ self ].
	end := wasOpen ifTrue: [ window model actualContents size ] ifFalse: [ 0 ].
	self writeFrom: end + 1 to: end with: addition answering: [ :created |
		answerBlock value: (self
			writeResultCreated: created
			"In a workspace that was open there may be user edits the caller has not seen"
			revision: (created ifTrue: [ self revision ])) ]! !

!McpBridgeSharedWorkspace class methodsFor: 'operations' stamp: 'claude 26/Dec/2026 12:00:00'!
replaceWith: aString revision: aRevisionOrNil answering: answerBlock refusing: refusalBlock
	| current replacement end |
	current := self isOpen ifTrue: [ self revision ].
	aRevisionOrNil = current ifFalse: [
		^ refusalBlock
			value: 'stale_revision'
			value: 'the shared workspace changed since that revision was read; call read_workspace again' ].
	replacement := aString withCuisLineEndings.
	(self refuseIfTooLarge: (self sourceBytesOf: replacement) size with: refusalBlock) ifTrue: [ ^ self ].
	end := current ifNil: [ 0 ] ifNotNil: [ window model actualContents size ].
	self writeFrom: 1 to: end with: replacement answering: [ :created |
		answerBlock value: (self writeResultCreated: created revision: self revision) ]! !

!McpBridgeSharedWorkspace class methodsFor: 'testing' stamp: 'claude 26/Dec/2026 12:00:00'!
isOpen
	"The user closes the window without telling me, so look at the window each time"
	(window notNil and: [ window isInWorld and: [ window model notNil ]]) ifTrue: [ ^ true ].
	window := nil.
	^ false! !

!McpBridgeSharedWorkspace class methodsFor: 'constants' stamp: 'claude 26/Dec/2026 12:00:00'!
maxTextSize
	"In bytes, of the text a read would return"
	^ 65536! !

!McpBridgeSharedWorkspace class methodsFor: 'private - text' stamp: 'claude 26/Dec/2026 12:00:00'!
sourceBytesOf: aStringOrText
	"Answer the UTF-8 bytes of the text as Workspace>>contentsForFileSaving answers it, which takes
	about one second for 64 KB, and with every line end as a newline."
	^ self sourceBytesOf: aStringOrText loneLeftArrowAs: ':=' asByteArray! !

!McpBridgeSharedWorkspace class methodsFor: 'private - text' stamp: 'claude 26/Dec/2026 12:00:00'!
sourceBytesOf: aStringOrText loneLeftArrowAs: loneArrowBytes
	"The styler turns := into a left arrow and a zero width space, and _ into a left arrow alone"
	| bytes i |
	bytes := aStringOrText asUtf8Bytes.
	i := 1.
	^ ByteArray streamContents: [ :source |
		[ i <= bytes size ] whileTrue: [ | byte |
			byte := bytes at: i.
			byte = 28
				ifTrue: [
					((bytes at: i + 1 ifAbsent: [ 0 ]) = 16rE2 and: [ (bytes at: i + 2) = 16r80 and: [ (bytes at: i + 3) = 16r8B ]])
						ifTrue: [ source nextPutAll: ':=' asByteArray. i := i + 3 ]
						ifFalse: [ source nextPutAll: loneArrowBytes ]]
				ifFalse: [
					byte = 13
						ifTrue: [
							source nextPut: 10.
							(bytes at: i + 1 ifAbsent: [ 0 ]) = 10 ifTrue: [ i := i + 1 ]]
						ifFalse: [ source nextPut: (byte = 30 ifTrue: [ 94 ] ifFalse: [ byte ]) ]].
			i := i + 1 ]]! !

!McpBridgeSharedWorkspace class methodsFor: 'private - text' stamp: 'claude 26/Dec/2026 12:00:00'!
revision
	"A polynomial hash modulo a prime, seven bytes at a time. Starting with the size tells apart
	texts that differ only in how the last group is filled."
	| bytes hash |
	bytes := self sourceBytesOf: window model actualContents loneLeftArrowAs: '_' asByteArray.
	hash := bytes size + 1 * revisionKey \\ self revisionModulus.
	1 to: bytes size by: 7 do: [ :start | | group |
		group := 0.
		start to: (start + 6 min: bytes size) do: [ :i | group := (group bitShift: 8) + (bytes at: i) ].
		hash := hash + group * revisionKey \\ self revisionModulus ].
	^ hash printStringBase: 36! !

!McpBridgeSharedWorkspace class methodsFor: 'private - text' stamp: 'claude 26/Dec/2026 12:00:00'!
revisionModulus
	^ `(2 raisedTo: 127) - 1`! !

!McpBridgeSharedWorkspace class methodsFor: 'private - text' stamp: 'claude 26/Dec/2026 12:00:00'!
newRevisionKey
	"The clock makes it differ from the keys of earlier windows, even if the image was not saved since"
	^ (Time primUtcMicrosecondClock bitShift: 62) + (Random new nextBits: 62)! !

!McpBridgeSharedWorkspace class methodsFor: 'private - results' stamp: 'claude 26/Dec/2026 12:00:00'!
readResultOpen: aBoolean text: aTextOrNil revision: aRevisionOrNil selection: aSelectionOrNil
	^ OrderedDictionary new
		at: 'open' put: aBoolean;
		at: 'text' put: aTextOrNil;
		at: 'revision' put: aRevisionOrNil;
		at: 'selection' put: aSelectionOrNil;
		yourself! !

!McpBridgeSharedWorkspace class methodsFor: 'private - results' stamp: 'claude 26/Dec/2026 12:00:00'!
writeResultCreated: aBoolean revision: aRevisionOrNil
	^ OrderedDictionary new
		at: 'created' put: aBoolean;
		at: 'revision' put: aRevisionOrNil;
		yourself! !

!McpBridgeSharedWorkspace class methodsFor: 'private - results' stamp: 'claude 26/Dec/2026 12:00:00'!
refuseIfTooLarge: aSize with: refusalBlock
	"Answer whether it was refused"
	aSize > self maxTextSize ifFalse: [ ^ false ].
	refusalBlock
		value: 'text_too_large'
		value: 'text is ', aSize printString, ' bytes; the limit is ', self maxTextSize printString, ' bytes'.
	^ true! !

!McpBridgeSharedWorkspace class methodsFor: 'private - window' stamp: 'claude 26/Dec/2026 12:00:00'!
writeFrom: start to: stop with: aString answering: createdBlock
	"Every check was already made. Open the window if needed."
	| created mark point offset |
	created := self isOpen not.
	[
		created ifTrue: [ self open ].
		mark := self editor markIndex.
		point := self editor pointIndex.
		offset := self pane scrollerOffset.
		self changeTextFrom: start to: stop with: aString.
		created ifTrue: [ window model flushUndoRedoCommands ]
	] ifCurtailed: [ created ifTrue: [ self discardWindow ]].
	createdBlock value: created.
	self refreshAfterReplacingFrom: start to: stop size: aString size mark: mark point: point offset: offset! !

!McpBridgeSharedWorkspace class methodsFor: 'private - window' stamp: 'claude 26/Dec/2026 12:00:00'!
open
	| hand focus |
	hand := UISupervisor ui activeHand.
	focus := hand keyboardFocus.
	window := Workspace new openLabel: 'Agent Workspace'.
	revisionKey := self newRevisionKey.
	hand newKeyboardFocus: focus! !

!McpBridgeSharedWorkspace class methodsFor: 'private - window' stamp: 'claude 26/Dec/2026 12:00:00'!
discardWindow
	self isOpen ifTrue: [
		window disregardUnacceptedEdits.
		window delete ].
	window := nil! !

!McpBridgeSharedWorkspace class methodsFor: 'private - window' stamp: 'claude 26/Dec/2026 12:00:00'!
changeTextFrom: start to: stop with: aString
	"As one undo step, never merged with what the user typed just before or types just after"
	self editor morph aboutToEdit.
	window model
		startNewUndoRedoCommand;
		logUndoAndReplaceFrom: start to: stop with: aString;
		startNewUndoRedoCommand! !

!McpBridgeSharedWorkspace class methodsFor: 'private - window' stamp: 'claude 26/Dec/2026 12:00:00'!
refreshAfterReplacingFrom: start to: stop size: newSize mark: mark point: point offset: offset
	"Do what TextEditor>>replaceSelectionWith: does, but keep selection and scroll position"
	| textMorph textSize |
	textMorph := self editor morph.
	textSize := window model actualContents size.
	textMorph textComposition
		recomposeFrom: start
		to: start + newSize - 1
		delta: newSize - (stop + 1 - start).
	self editor markIndex: (mark min: textSize + 1) pointIndex: (point min: textSize + 1).
	"Not userHasEdited: with the empty undo history of a new window it would neither highlight the
	text nor mark it as unsaved"
	textMorph hasUnacceptedEdits: true.
	textMorph updateFromTextComposition.
	self pane scrollBy: self pane scrollerOffset - offset.
	textMorph possiblyChanged! !

!McpBridgeSharedWorkspace class methodsFor: 'private - window' stamp: 'claude 26/Dec/2026 12:00:00'!
pane
	^ window layoutMorph submorphs detect: [ :each | each is: #ScrollPane ]! !

!McpBridgeSharedWorkspace class methodsFor: 'private - window' stamp: 'claude 26/Dec/2026 12:00:00'!
editor
	^ self pane innerTextMorph editor! !

!McpBridgeUIState class methodsFor: 'levels' stamp: 'claude 27/Dec/2026 12:00:00'!
levels
	"Lowest first. Each level includes those before it."
	^ #('off' 'layout' 'context' 'text')! !

!McpBridgeUIState class methodsFor: 'levels' stamp: 'claude 27/Dec/2026 12:00:00'!
level
	"The level in effect: the one the user chose, or else the highest"
	(chosenLevel notNil and: [ self levels includes: chosenLevel ]) ifTrue: [ ^ chosenLevel ].
	^ self levels last! !

!McpBridgeUIState class methodsFor: 'levels' stamp: 'claude 27/Dec/2026 12:00:00'!
level: aLevel includes: aName
	^ (self levels indexOf: aLevel) >= (self levels indexOf: aName)! !

!McpBridgeUIState class methodsFor: 'levels' stamp: 'claude 27/Dec/2026 12:00:00'!
chosenLevel
	^ chosenLevel! !

!McpBridgeUIState class methodsFor: 'levels' stamp: 'claude 27/Dec/2026 12:00:00'!
chooseLevel: aName
	"Only the user does this, from the World menu"
	chosenLevel := aName! !

!McpBridgeUIState class methodsFor: 'levels' stamp: 'claude 27/Dec/2026 12:00:00'!
descriptionOf: aLevel
	aLevel = 'off' ifTrue: [ ^ 'off: the assistant sees nothing of the user interface' ].
	aLevel = 'layout' ifTrue: [ ^ 'layout: adds the windows, their order and the focus' ].
	aLevel = 'context' ifTrue: [ ^ 'context: adds what each tool shows (class, method, error, stack) and the selection' ].
	aLevel = 'text' ifTrue: [ ^ 'text: adds the text of every pane, unsaved edits included' ].
	^ aLevel! !

!McpBridgeUIState class methodsFor: 'menu' stamp: 'claude 27/Dec/2026 12:00:00'!
worldMenuOptions
	^ {{
		#itemGroup -> 20.
		#itemOrder -> 40.
		#label -> ('Agent visibility: ', self level).
		#object -> McpBridgeUIState.
		#selector -> #offerLevelMenu.
		#icon -> #displayIcon.
		#balloonText -> 'Choose how much of the user interface the AI assistant can see'.
	} asDictionary}! !

!McpBridgeUIState class methodsFor: 'menu' stamp: 'claude 27/Dec/2026 12:00:00'!
offerLevelMenu
	self levelMenu popUpInWorld! !

!McpBridgeUIState class methodsFor: 'menu' stamp: 'claude 27/Dec/2026 12:00:00'!
levelMenu
	| menu |
	menu := MenuMorph entitled: 'Agent visibility'.
	self levels do: [ :each |
		menu
			add: (each = self level ifTrue: [ '<on>' ] ifFalse: [ '<off>' ]), (self descriptionOf: each)
			target: self
			action: #chooseLevel:
			argument: each ].
	^ menu! !

!McpBridgeUIState class methodsFor: 'ids' stamp: 'claude 27/Dec/2026 12:00:00'!
windowIdFor: aWindow
	windowIds ifNil: [ windowIds := EphemeronIdentityDictionary new ].
	^ self idFor: aWindow in: windowIds prefix: 'w'! !

!McpBridgeUIState class methodsFor: 'ids' stamp: 'claude 27/Dec/2026 12:00:00'!
frameIdFor: aContext
	frameIds ifNil: [ frameIds := EphemeronIdentityDictionary new ].
	^ self idFor: aContext in: frameIds prefix: 'f'! !

!McpBridgeUIState class methodsFor: 'ids' stamp: 'claude 27/Dec/2026 12:00:00'!
idFor: anObject in: aRegistry prefix: aString
	^ aRegistry at: anObject ifAbsentPut: [ aString, self nextId printString ]! !

!McpBridgeUIState class methodsFor: 'ids' stamp: 'claude 27/Dec/2026 12:00:00'!
nextId
	"Starting from the clock keeps ids apart from those given before the counter was lost"
	lastId := (lastId ifNil: [ Time primUtcMicrosecondClock ]) + 1.
	^ lastId! !

!McpBridgeUISnapshot class methodsFor: 'taking' stamp: 'claude 27/Dec/2026 12:00:00'!
takeAnswering: answerBlock refusing: refusalBlock
	"In the UI process, at the level in effect now"
	^ self takeAt: McpBridgeUIState level in: UISupervisor ui answering: answerBlock refusing: refusalBlock! !

!McpBridgeUISnapshot class methodsFor: 'taking' stamp: 'claude 27/Dec/2026 12:00:00'!
takeAt: aLevel in: aWorld answering: answerBlock refusing: refusalBlock
	aLevel = 'off' ifTrue: [ ^ answerBlock value: self offResult ].
	^ (self new setLevel: aLevel world: aWorld) answerTo: answerBlock refusing: refusalBlock! !

!McpBridgeUISnapshot class methodsFor: 'taking' stamp: 'claude 27/Dec/2026 12:00:00'!
offResult
	^ OrderedDictionary new
		at: 'level' put: 'off';
		at: 'levels' put: McpBridgeUIState levels asArray;
		at: 'message' put: 'The user has turned UI sharing off. ''layout'' is the lowest level that shows windows. Only the user can change the level, from the World menu of the image (Agent visibility).';
		yourself! !

!McpBridgeUISnapshot methodsFor: 'initialization' stamp: 'claude 27/Dec/2026 12:00:00'!
setLevel: aLevel world: aWorld
	level := aLevel.
	world := aWorld.
	windows := SystemWindow windowsIn: aWorld satisfying: [ :each | true ].
	texts := OrderedCollection new! !

!McpBridgeUISnapshot methodsFor: 'answering' stamp: 'claude 27/Dec/2026 12:00:00'!
answerTo: answerBlock refusing: refusalBlock
	| result |
	result := self result.
	(self fit: result refusing: refusalBlock) ifTrue: [ answerBlock value: result ]! !

!McpBridgeUISnapshot methodsFor: 'answering' stamp: 'claude 27/Dec/2026 12:00:00'!
result
	| result |
	result := OrderedDictionary new
		at: 'level' put: level;
		at: 'levels' put: McpBridgeUIState levels asArray;
		at: 'windows' put: (windows collect: [ :each | self entryFor: each ]) asArray;
		at: 'active_window' put: self activeWindowId;
		at: 'focus' put: self focus;
		yourself.
	(self includes: 'context') ifTrue: [ | source |
		source := self selectionSource.
		result
			at: 'selection' put: (source ifNotNil: [ self selectionIn: source third ]);
			at: 'selection_from' put: (source ifNotNil: [
				OrderedDictionary new
					at: 'window' put: (McpBridgeUIState windowIdFor: source first);
					at: 'pane' put: source second;
					yourself ]);
			at: 'truncated' put: false ].
	^ result! !

!McpBridgeUISnapshot methodsFor: 'answering' stamp: 'claude 27/Dec/2026 12:00:00'!
includes: aLevel
	^ McpBridgeUIState level: level includes: aLevel! !

!McpBridgeUISnapshot methodsFor: 'windows' stamp: 'claude 27/Dec/2026 12:00:00'!
entryFor: aWindow
	| entry kind |
	kind := self kindOf: aWindow.
	entry := OrderedDictionary new
		at: 'id' put: (McpBridgeUIState windowIdFor: aWindow);
		at: 'title' put: (aWindow label ifNil: [ '' ]) asString;
		at: 'kind' put: kind;
		at: 'window_class' put: (self nameOf: (self classOf: aWindow));
		at: 'collapsed' put: aWindow visible not;
		yourself.
	kind = 'Debugger' ifTrue: [ entry at: 'notifier' put: (self isNotifier: aWindow) ].
	kind = 'Workspace' ifTrue: [ entry at: 'agent_workspace' put: (McpBridgeSharedWorkspace isSharedWindow: aWindow) ].
	(self includes: 'context') ifTrue: [ self addDetailsOf: aWindow kind: kind to: entry ].
	^ entry! !

!McpBridgeUISnapshot methodsFor: 'windows' stamp: 'claude 27/Dec/2026 12:00:00'!
addDetailsOf: aWindow kind: kind to: entry
	"The fields above layout, all or none"
	| details textCount |
	details := OrderedDictionary new.
	textCount := texts size.
	[
		kind = 'Browser' ifTrue: [ self addBrowserContextOf: aWindow to: details ].
		kind = 'Debugger' ifTrue: [ self addDebuggerContextOf: aWindow to: details ].
		kind = 'Inspector' ifTrue: [ self addInspectorContextOf: aWindow to: details ].
		details at: 'panes' put: (self paneEntriesOf: aWindow kind: kind)
	] on: Error do: [ :ex |
		texts removeLast: texts size - textCount.
		^ entry at: 'unreadable' put: true ].
	details associationsDo: [ :each | entry add: each ]! !

!McpBridgeUISnapshot methodsFor: 'context' stamp: 'claude 27/Dec/2026 12:00:00'!
addBrowserContextOf: aWindow to: details
	| model reference class |
	model := aWindow model.
	(model isKindOf: MethodSet)
		ifTrue: [
			reference := model instVarNamed: 'selectedMessage'.
			details
				at: 'category' put: nil;
				at: 'class' put: (reference ifNotNil: [ reference classSymbol asString ]);
				at: 'side' put: (reference ifNotNil: [ self sideNamed: reference classIsMeta ]);
				at: 'protocol' put: nil;
				at: 'selector' put: (reference ifNotNil: [ reference methodSymbol asString ]) ]
		ifFalse: [
			class := model instVarNamed: 'selectedClassName'.
			details
				at: 'category' put: (self stringOrNil: (model instVarNamed: 'selectedSystemCategory'));
				at: 'class' put: (self stringOrNil: class);
				at: 'side' put: (class ifNotNil: [ self sideNamed: (model instVarNamed: 'metaClassIndicated') == true ]);
				at: 'protocol' put: (self stringOrNil: (model instVarNamed: 'selectedMessageCategory'));
				at: 'selector' put: (self stringOrNil: (model instVarNamed: 'selectedMessage')) ].
	details at: 'unaccepted_edits' put: (self hasUnacceptedEdits: (aWindow instVarNamed: 'codePane'))! !

!McpBridgeUISnapshot methodsFor: 'context' stamp: 'claude 27/Dec/2026 12:00:00'!
addDebuggerContextOf: aWindow to: details
	"The stack as the debugger lists it, from its variables: its print strings would message the receivers"
	| debugger stack listed index |
	debugger := aWindow model.
	stack := (debugger instVarNamed: 'contextStack') ifNil: [ #() ].
	listed := stack first: (stack size min: self maxFrames).
	index := debugger instVarNamed: 'contextStackIndex'.
	details
		at: 'error' put: (self errorShownBy: aWindow);
		at: 'frames' put: (listed asArray withIndexCollect: [ :each :i | self frame: each index: i ]);
		at: 'more_frames' put: (stack size > listed size or: [ listed notEmpty and: [ listed last sender notNil ]]);
		at: 'selected_frame' put: ((index isNil or: [ index = 0 ]) ifFalse: [ index ]);
		at: 'unaccepted_edits' put: ((self isNotifier: aWindow) not and: [
			self hasUnacceptedEdits: (aWindow instVarNamed: 'codePane') ])! !

!McpBridgeUISnapshot methodsFor: 'context' stamp: 'claude 27/Dec/2026 12:00:00'!
maxFrames
	^ 100! !

!McpBridgeUISnapshot methodsFor: 'context' stamp: 'claude 27/Dec/2026 12:00:00'!
errorShownBy: aWindow
	"The debugger shows why it opened in its title. Debugger>>openFullAt: gives it the generic one."
	| label |
	label := aWindow label.
	(label isNil or: [ label = 'Debugger' ]) ifTrue: [ ^ nil ].
	^ label asString! !

!McpBridgeUISnapshot methodsFor: 'context' stamp: 'claude 27/Dec/2026 12:00:00'!
frame: aContext index: anInteger
	"As ContextPart>>methodClass and ContextPart>>selector find them"
	| method class selector |
	method := aContext method.
	class := method methodClass ifNil: [ self classOf: aContext receiver ].
	selector := (method selector ifNil: [ method defaultSelector ]) asString.
	^ OrderedDictionary new
		at: 'index' put: anInteger;
		at: 'id' put: (McpBridgeUIState frameIdFor: aContext);
		at: 'method' put: (self nameOf: class), '>>', selector;
		at: 'class' put: (self plainNameOf: class);
		at: 'side' put: (self sideNamed: (self isMeta: class));
		at: 'selector' put: selector;
		at: 'receiver_class' put: (self nameOf: (self classOf: aContext receiver));
		at: 'block' put: aContext closure notNil;
		yourself! !

!McpBridgeUISnapshot methodsFor: 'context' stamp: 'claude 27/Dec/2026 12:00:00'!
addInspectorContextOf: aWindow to: details
	details
		at: 'object_class' put: (self nameOf: (self classOf: (aWindow model instVarNamed: 'object')));
		at: 'selected_field' put: (self selectedItemOf: ((self panesOf: aWindow) at: 'fields' ifAbsent: [ nil ]))! !

!McpBridgeUISnapshot methodsFor: 'context' stamp: 'claude 27/Dec/2026 12:00:00'!
selectedItemOf: aList
	"As the list shows it, without asking its model again"
	| row items |
	aList ifNil: [ ^ nil ].
	row := aList scroller selectedRow.
	items := aList instVarNamed: 'list'.
	(row isNil or: [ items isNil or: [ (row between: 1 and: items size) not ]]) ifTrue: [ ^ nil ].
	^ (items at: row) asString! !

!McpBridgeUISnapshot methodsFor: 'context' stamp: 'claude 27/Dec/2026 12:00:00'!
hasUnacceptedEdits: aTextModelMorph
	aTextModelMorph ifNil: [ ^ false ].
	^ (aTextModelMorph scroller instVarNamed: 'hasUnacceptedEdits') == true! !

!McpBridgeUISnapshot methodsFor: 'context' stamp: 'claude 27/Dec/2026 12:00:00'!
sideNamed: isMeta
	^ isMeta ifTrue: [ 'class' ] ifFalse: [ 'instance' ]! !

!McpBridgeUISnapshot methodsFor: 'context' stamp: 'claude 27/Dec/2026 12:00:00'!
stringOrNil: aStringOrSymbol
	^ aStringOrSymbol ifNotNil: [ aStringOrSymbol asString ]! !

!McpBridgeUISnapshot methodsFor: 'context' stamp: 'claude 27/Dec/2026 12:00:00'!
selectionSource
	"Where the top-level selection comes from, as { window. pane name. pane }, or nil. With a focus in a
	listed window, its focused text pane. Without one, the first pane of the active window that has a
	selection: with focusFollowsMouse the hand drops the focus when the pointer leaves the pane, and
	its editor keeps the selection."
	| focused window |
	^ [
		focused := world activeHand ifNotNil: [ :hand | hand instVarNamed: 'keyboardFocus' ].
		window := focused ifNotNil: [ focused owningWindow ].
		(windows identityIncludes: window)
			ifTrue: [ self selectionSourceFocusedOn: focused in: window ]
			ifFalse: [ self selectionSourceIn: SystemWindow topWindow ]
	] on: Error do: [ :ex | ex return: nil ]! !

!McpBridgeUISnapshot methodsFor: 'context' stamp: 'claude 27/Dec/2026 12:00:00'!
selectionSourceFocusedOn: aMorph in: aWindow
	"The focused pane, unless it shows a value"
	| pane name |
	(aMorph isKindOf: InnerTextMorph) ifFalse: [ ^ nil ].
	pane := self paneHolding: aMorph in: aWindow.
	(self hasSelection: pane) ifFalse: [ ^ nil ].
	name := (self panesOf: aWindow) keyAtIdentityValue: pane ifAbsent: [ nil ].
	(self valuePaneNames includes: name) ifTrue: [ ^ nil ].
	^ { aWindow. name. pane }! !

!McpBridgeUISnapshot methodsFor: 'context' stamp: 'claude 27/Dec/2026 12:00:00'!
selectionSourceIn: aWindow
	"The first of its text panes, in the order they are listed, that has a selection"
	(windows identityIncludes: aWindow) ifFalse: [ ^ nil ].
	(self textPanesNamedIn: aWindow kind: (self kindOf: aWindow)) do: [ :each |
		(self hasSelection: each value) ifTrue: [ ^ { aWindow. each key. each value } ]].
	^ nil! !

!McpBridgeUISnapshot methodsFor: 'context' stamp: 'claude 27/Dec/2026 12:00:00'!
hasSelection: aPane
	"From the editor the pane has: InnerTextMorph>>editor would install one"
	| editor |
	(aPane isKindOf: TextModelMorph) ifFalse: [ ^ false ].
	editor := aPane scroller instVarNamed: 'editor'.
	^ editor notNil and: [ editor hasSelection ]! !

!McpBridgeUISnapshot methodsFor: 'context' stamp: 'claude 27/Dec/2026 12:00:00'!
selectionIn: aPane
	"The text selected in a text pane, whether or not it has the focus, or nil. A bare cursor is no selection."
	| editor |
	(self hasSelection: aPane) ifFalse: [ ^ nil ].
	editor := aPane scroller instVarNamed: 'editor'.
	^ self textFrom: ((self contentsOf: aPane) copyFrom: editor startIndex to: editor stopIndex - 1) keepingEnd: false! !

!McpBridgeUISnapshot methodsFor: 'context' stamp: 'claude 27/Dec/2026 12:00:00'!
valuePaneNames
	"Panes that show the value of an object, never read"
	^ #('value' 'receiver_value' 'context_value')! !

!McpBridgeUISnapshot methodsFor: 'texts' stamp: 'claude 27/Dec/2026 12:00:00'!
contentsOf: aTextModelMorph
	"The text it shows. PluggableTextModel>>actualContents would fetch it again when nil."
	^ (aTextModelMorph model instVarNamed: 'actualContents') ifNil: [ '' ]! !

!McpBridgeUISnapshot methodsFor: 'texts' stamp: 'claude 27/Dec/2026 12:00:00'!
textFrom: aStringOrText keepingEnd: aBoolean
	^ self text: OrderedDictionary new from: aStringOrText keepingEnd: aBoolean! !

!McpBridgeUISnapshot methodsFor: 'texts' stamp: 'claude 27/Dec/2026 12:00:00'!
text: aDictionary from: aStringOrText keepingEnd: aBoolean
	"Add the text fields to aDictionary. The text itself is filled in once its length is known."
	| bytes |
	bytes := McpBridgeSharedWorkspace sourceBytesOf: aStringOrText.
	aDictionary
		at: 'text' put: '';
		at: 'truncated' put: false;
		at: 'size' put: bytes size.
	texts add: { aDictionary. bytes. aBoolean. nil }.
	^ aDictionary! !

!McpBridgeUISnapshot methodsFor: 'texts' stamp: 'claude 27/Dec/2026 12:00:00'!
paneEntriesOf: aWindow kind: kind
	"Each text pane with its selection, and its text from level text"
	^ (self textPanesNamedIn: aWindow kind: kind) collect: [ :each | | entry |
		entry := OrderedDictionary new
			at: 'pane' put: each key;
			at: 'selection' put: (self selectionIn: each value);
			yourself.
		(self includes: 'text') ifTrue: [
			kind = 'Transcript'
				ifTrue: [ self text: entry from: Transcript contents keepingEnd: true ]
				ifFalse: [ self text: entry from: (self contentsOf: each value) keepingEnd: false ]].
		entry ]! !

!McpBridgeUISnapshot methodsFor: 'texts' stamp: 'claude 27/Dec/2026 12:00:00'!
textPanesNamedIn: aWindow kind: kind
	"Only panes the user types in or reads code from, as name -> pane: never one that shows a value"
	| names |
	names := kind = 'Other' ifTrue: [ nil ] ifFalse: [ #('code' 'text') ].
	^ (self panesOf: aWindow) associations select: [ :each | names isNil or: [ names includes: each key ]]! !

!McpBridgeUISnapshot methodsFor: 'size' stamp: 'claude 27/Dec/2026 12:00:00'!
maxSize
	"In bytes, of the compact JSON the bridge answers"
	^ 65536! !

!McpBridgeUISnapshot methodsFor: 'size' stamp: 'claude 27/Dec/2026 12:00:00'!
fit: result refusing: refusalBlock
	"Cut the texts to the longest common length that keeps result within the limit, and answer
	true, or refuse and answer false if it is too large without them"
	| base length |
	base := self jsonSizeOf: result.
	base > self maxSize ifTrue: [
		refusalBlock
			value: 'text_too_large'
			value: 'the snapshot is ', base printString, ' bytes with every text cut to empty; the limit is ', self maxSize printString, ' bytes'.
		^ false ].
	length := self commonLengthOver: base.
	texts do: [ :each | self cut: each to: length ].
	(result includesKey: 'truncated') ifTrue: [
		result at: 'truncated' put: (texts anySatisfy: [ :each | each first at: 'truncated' ]) ].
	^ true! !

!McpBridgeUISnapshot methodsFor: 'size' stamp: 'claude 27/Dec/2026 12:00:00'!
commonLengthOver: base
	"The largest length in bytes to which every longer text can be cut for the snapshot to fit,
	base being its size with every text empty"
	| low high |
	high := (texts inject: 0 into: [ :max :each | max max: each second size ]) min: self maxSize + 1.
	(self sizeWithTextsCutTo: high over: base) <= self maxSize ifTrue: [ ^ high ].
	low := 0.
	[ high - low > 1 ] whileTrue: [ | middle |
		middle := low + high // 2.
		(self sizeWithTextsCutTo: middle over: base) <= self maxSize
			ifTrue: [ low := middle ]
			ifFalse: [ high := middle ]].
	^ low! !

!McpBridgeUISnapshot methodsFor: 'size' stamp: 'claude 27/Dec/2026 12:00:00'!
sizeWithTextsCutTo: aLength over: base
	"A cut text says true instead of false, one byte less, and so does the snapshot"
	| size anyCut |
	size := base.
	anyCut := false.
	texts do: [ :each | | kept |
		kept := self keptSizeOf: each second cutTo: aLength keepingEnd: each third.
		size := size + ((self escapedSizesOf: each) at: kept + 1).
		kept < each second size ifTrue: [
			anyCut := true.
			size := size - 1 ]].
	anyCut ifTrue: [ size := size - 1 ].
	^ size! !

!McpBridgeUISnapshot methodsFor: 'size' stamp: 'claude 27/Dec/2026 12:00:00'!
keptSizeOf: bytes cutTo: aLength keepingEnd: keepEnd
	"How many bytes are kept, at most aLength, without splitting a character"
	| kept |
	bytes size <= aLength ifTrue: [ ^ bytes size ].
	kept := aLength.
	keepEnd
		ifTrue: [ [ kept > 0 and: [ self isContinuation: (bytes at: bytes size - kept + 1) ]] whileTrue: [ kept := kept - 1 ]]
		ifFalse: [ [ kept > 0 and: [ self isContinuation: (bytes at: kept + 1) ]] whileTrue: [ kept := kept - 1 ]].
	^ kept! !

!McpBridgeUISnapshot methodsFor: 'size' stamp: 'claude 27/Dec/2026 12:00:00'!
isContinuation: aByte
	^ (aByte bitAnd: 16rC0) = 16r80! !

!McpBridgeUISnapshot methodsFor: 'size' stamp: 'claude 27/Dec/2026 12:00:00'!
escapedSizesOf: aTextRecord
	"Element k + 1 is the escaped size of k kept bytes, from the beginning or from the end. A
	longer text never fits whole, so only as many as the limit are measured."
	| bytes sizes count |
	(aTextRecord at: 4) ifNotNil: [ :known | ^ known ].
	bytes := aTextRecord second.
	count := bytes size min: self maxSize + 1.
	sizes := WordArray new: count + 1.
	aTextRecord third
		ifTrue: [ 1 to: count do: [ :k | sizes at: k + 1 put: (sizes at: k) + (self escapedSizeOfByteAt: bytes size - k + 1 in: bytes) ]]
		ifFalse: [ 1 to: count do: [ :k | sizes at: k + 1 put: (sizes at: k) + (self escapedSizeOfByteAt: k in: bytes) ]].
	aTextRecord at: 4 put: sizes.
	^ sizes! !

!McpBridgeUISnapshot methodsFor: 'size' stamp: 'claude 27/Dec/2026 12:00:00'!
cut: aTextRecord to: aLength
	| bytes kept |
	bytes := aTextRecord second.
	kept := self keptSizeOf: bytes cutTo: aLength keepingEnd: aTextRecord third.
	kept < bytes size ifTrue: [
		bytes := aTextRecord third
			ifTrue: [ bytes copyFrom: bytes size - kept + 1 to: bytes size ]
			ifFalse: [ bytes copyFrom: 1 to: kept ].
		aTextRecord first at: 'truncated' put: true ].
	aTextRecord first at: 'text' put: (UnicodeString fromUtf8Bytes: bytes)! !

!McpBridgeUISnapshot methodsFor: 'size' stamp: 'claude 27/Dec/2026 12:00:00'!
jsonSizeOf: anObject
	"The size in bytes of anObject as JSON.stringify writes it, after the bridge decoded it from UTF-8"
	| size |
	anObject isNil ifTrue: [ ^ 4 ].
	anObject == true ifTrue: [ ^ 4 ].
	anObject == false ifTrue: [ ^ 5 ].
	anObject isInteger ifTrue: [ ^ anObject printString size ].
	(anObject isKindOf: CharacterSequence) ifTrue: [ ^ 2 + (self escapedSizeOfBytes: anObject asUtf8Bytes) ].
	size := 2 + (anObject size - 1 max: 0).
	(anObject isKindOf: Dictionary)
		ifTrue: [ anObject keysAndValuesDo: [ :key :value | size := size + (self jsonSizeOf: key asString) + 1 + (self jsonSizeOf: value) ]]
		ifFalse: [ anObject do: [ :each | size := size + (self jsonSizeOf: each) ]].
	^ size! !

!McpBridgeUISnapshot methodsFor: 'size' stamp: 'claude 27/Dec/2026 12:00:00'!
escapedSizeOfBytes: bytes
	| size |
	size := 0.
	1 to: bytes size do: [ :i | size := size + (self escapedSizeOfByteAt: i in: bytes) ].
	^ size! !

!McpBridgeUISnapshot methodsFor: 'size' stamp: 'claude 27/Dec/2026 12:00:00'!
escapedSizeOfByteAt: anIndex in: bytes
	"JSON.stringify writes a quote, a backslash and five control characters with two characters, and
	the other control characters with six"
	| byte |
	byte := bytes at: anIndex.
	byte >= 16r80 ifTrue: [ ^ (self isInSurrogate: anIndex in: bytes) ifTrue: [ 3 ] ifFalse: [ 1 ]].
	byte >= 32 ifTrue: [ ^ (byte = 34 or: [ byte = 92 ]) ifTrue: [ 2 ] ifFalse: [ 1 ]].
	^ (#(8 9 10 12 13) includes: byte) ifTrue: [ 2 ] ifFalse: [ 6 ]! !

!McpBridgeUISnapshot methodsFor: 'size' stamp: 'claude 27/Dec/2026 12:00:00'!
isInSurrogate: anIndex in: bytes
	"Cuis encodes a lone surrogate as ED A0..BF xx, which is not UTF-8: the bridge reads each of
	its three bytes as U+FFFD, of three bytes"
	| lead |
	lead := anIndex.
	[ lead > 1 and: [ anIndex - lead < 2 and: [ self isContinuation: (bytes at: lead) ]]] whileTrue: [ lead := lead - 1 ].
	^ (bytes at: lead) = 16rED and: [ lead < bytes size and: [ (bytes at: lead + 1) >= 16rA0 ]]! !

!McpBridgeUISnapshot methodsFor: 'windows' stamp: 'claude 27/Dec/2026 12:00:00'!
kindOf: aWindow
	| class |
	class := self classOf: aWindow.
	((class includesBehavior: BrowserWindow) and: [ (class includesBehavior: CodeFileBrowserWindow) not ])
		ifTrue: [ ^ 'Browser' ].
	(class includesBehavior: MethodSetWindow) ifTrue: [ ^ 'Browser' ].
	((class includesBehavior: DebuggerWindow) or: [ class includesBehavior: PreDebugWindow ])
		ifTrue: [ ^ 'Debugger' ].
	(class includesBehavior: InspectorWindow) ifTrue: [ ^ 'Inspector' ].
	(class includesBehavior: WorkspaceWindow) ifTrue: [ ^ 'Workspace' ].
	(class includesBehavior: TranscriptWindow) ifTrue: [ ^ 'Transcript' ].
	^ 'Other'! !

!McpBridgeUISnapshot methodsFor: 'windows' stamp: 'claude 27/Dec/2026 12:00:00'!
isNotifier: aWindow
	"A notifier expands the stack of its debugger when it opens, so only its class tells it apart"
	^ (self classOf: aWindow) includesBehavior: PreDebugWindow! !

!McpBridgeUISnapshot methodsFor: 'windows' stamp: 'claude 27/Dec/2026 12:00:00'!
activeWindowId
	| top |
	top := SystemWindow topWindow.
	(windows identityIncludes: top) ifFalse: [ ^ nil ].
	^ McpBridgeUIState windowIdFor: top! !

!McpBridgeUISnapshot methodsFor: 'focus' stamp: 'claude 27/Dec/2026 12:00:00'!
focus
	"HandMorph>>keyboardFocus would forget a focus that left the world"
	| focused window |
	focused := world activeHand ifNotNil: [ :hand | hand instVarNamed: 'keyboardFocus' ].
	focused ifNil: [ ^ nil ].
	window := focused owningWindow.
	(windows identityIncludes: window) ifFalse: [ ^ nil ].
	^ OrderedDictionary new
		at: 'window' put: (McpBridgeUIState windowIdFor: window);
		at: 'pane' put: (self nameOfPaneHolding: focused in: window);
		yourself! !

!McpBridgeUISnapshot methodsFor: 'focus' stamp: 'claude 27/Dec/2026 12:00:00'!
nameOfPaneHolding: aMorph in: aWindow
	| kind pane |
	kind := self kindOf: aWindow.
	(kind = 'Workspace' or: [ kind = 'Transcript' ]) ifTrue: [ ^ 'text' ].
	pane := self paneHolding: aMorph in: aWindow.
	pane ifNil: [ ^ nil ].
	^ (self panesOf: aWindow) keyAtIdentityValue: pane ifAbsent: [ nil ]! !

!McpBridgeUISnapshot methodsFor: 'focus' stamp: 'claude 27/Dec/2026 12:00:00'!
paneHolding: aMorph in: aWindow
	| each |
	each := aMorph.
	[ each notNil and: [ each ~~ aWindow ]] whileTrue: [
		(self isPane: each) ifTrue: [ ^ each ].
		each := each owner ].
	^ nil! !

!McpBridgeUISnapshot methodsFor: 'panes' stamp: 'claude 27/Dec/2026 12:00:00'!
isPane: aMorph
	^ (self isList: aMorph) or: [ aMorph isKindOf: TextModelMorph ]! !

!McpBridgeUISnapshot methodsFor: 'panes' stamp: 'claude 27/Dec/2026 12:00:00'!
isList: aMorph
	^ (aMorph isKindOf: PluggableListMorph) or: [ aMorph isKindOf: HierarchicalListMorph ]! !

!McpBridgeUISnapshot methodsFor: 'panes' stamp: 'claude 27/Dec/2026 12:00:00'!
panesOf: aWindow
	"The named panes of aWindow, in the order of their names, as an OrderedDictionary from name to pane"
	| kind |
	kind := self kindOf: aWindow.
	kind = 'Browser' ifTrue: [ ^ self browserPanesOf: aWindow ].
	kind = 'Debugger' ifTrue: [ ^ self debuggerPanesOf: aWindow ].
	kind = 'Inspector' ifTrue: [ ^ self inspectorPanesOf: aWindow ].
	(kind = 'Workspace' or: [ kind = 'Transcript' ]) ifTrue: [
		^ OrderedDictionary new at: 'text' put: (self textPanesOf: aWindow) first; yourself ].
	^ self otherPanesOf: aWindow! !

!McpBridgeUISnapshot methodsFor: 'panes' stamp: 'claude 27/Dec/2026 12:00:00'!
browserPanesOf: aWindow
	| panes lists |
	panes := OrderedDictionary new.
	lists := self listsOf: aWindow.
	{
		'categories' -> #(#systemCategoryRoots #systemCategoryList #systemCategorySingleton).
		'classes' -> #(#classItems #classList #hierarchicalClassList).
		'protocols' -> #(#messageCategoryList).
		'methods' -> #(#messageList)
	} do: [ :each |
		lists
			detect: [ :list | each value includes: (list instVarNamed: 'getListSelector') ]
			ifFound: [ :list | panes at: each key put: list ]
			ifNone: [] ].
	(aWindow instVarNamed: 'codePane') ifNotNil: [ :pane | panes at: 'code' put: pane ].
	^ panes! !

!McpBridgeUISnapshot methodsFor: 'panes' stamp: 'claude 27/Dec/2026 12:00:00'!
debuggerPanesOf: aWindow
	| panes |
	panes := OrderedDictionary new.
	(self isNotifier: aWindow) ifTrue: [
		(self listsOf: aWindow) do: [ :each | panes at: 'stack' put: each ].
		^ panes ].
	#(#stackList 'stack' #codePane 'code' #receiverInspector 'receiver_fields' #receiverInspectorText 'receiver_value'
		#contextVariableInspector 'context_fields' #contextVariableInspectorText 'context_value') pairsDo: [ :variable :name |
			(aWindow instVarNamed: variable) ifNotNil: [ :pane | panes at: name put: pane ]].
	^ panes! !

!McpBridgeUISnapshot methodsFor: 'panes' stamp: 'claude 27/Dec/2026 12:00:00'!
inspectorPanesOf: aWindow
	| panes textPanes |
	panes := OrderedDictionary new.
	(self listsOf: aWindow) do: [ :each | panes at: 'fields' put: each ].
	textPanes := self textPanesOf: aWindow.
	textPanes
		detect: [ :each | self isValuePane: each ]
		ifFound: [ :each | panes at: 'value' put: each ]
		ifNone: [].
	textPanes
		detect: [ :each | (self isValuePane: each) not ]
		ifFound: [ :each | panes at: 'code' put: each ]
		ifNone: [].
	^ panes! !

!McpBridgeUISnapshot methodsFor: 'panes' stamp: 'claude 27/Dec/2026 12:00:00'!
isValuePane: aTextModelMorph
	"An inspector shows the value of the selected field in the pane that gets #acceptedContents"
	| model |
	model := aTextModelMorph model.
	^ (model isKindOf: PluggableTextModel) and: [ (model instVarNamed: 'textGetter') = #acceptedContents ]! !

!McpBridgeUISnapshot methodsFor: 'panes' stamp: 'claude 27/Dec/2026 12:00:00'!
otherPanesOf: aWindow
	| panes |
	panes := OrderedDictionary new.
	(self inReadingOrder: (self textPanesOf: aWindow)) withIndexDo: [ :each :i |
		panes at: (i = 1 ifTrue: [ 'text' ] ifFalse: [ 'text', i printString ]) put: each ].
	^ panes! !

!McpBridgeUISnapshot methodsFor: 'panes' stamp: 'claude 27/Dec/2026 12:00:00'!
listsOf: aWindow
	^ (self allMorphsOf: aWindow) select: [ :each | self isList: each ]! !

!McpBridgeUISnapshot methodsFor: 'panes' stamp: 'claude 27/Dec/2026 12:00:00'!
textPanesOf: aWindow
	"A Transcript window draws the Transcript in a morph of its own"
	^ (self allMorphsOf: aWindow) select: [ :each | (each isKindOf: TextModelMorph) or: [ each isKindOf: TranscriptMorph ]]! !

!McpBridgeUISnapshot methodsFor: 'panes' stamp: 'claude 27/Dec/2026 12:00:00'!
inReadingOrder: someMorphs
	"Top to bottom, then left to right. Layouts place the submorphs added first, which come last, first."
	| keyed |
	keyed := someMorphs reverse withIndexCollect: [ :each :i | { each. each externalizeToWorld: 0 @ 0. i } ].
	^ (keyed asSortedCollection: [ :a :b |
		(a second y < b second y) or: [
			a second y = b second y and: [
				(a second x < b second x) or: [ a second x = b second x and: [ a third <= b third ]]]]])
		asArray collect: [ :each | each first ]! !

!McpBridgeUISnapshot methodsFor: 'classes' stamp: 'claude 27/Dec/2026 12:00:00'!
classOf: anObject
	"Whatever anObject overrides"
	^ thisContext objectClass: anObject! !

!McpBridgeUISnapshot methodsFor: 'classes' stamp: 'claude 27/Dec/2026 12:00:00'!
isMeta: aBehavior
	^ (self classOf: aBehavior) == Metaclass! !

!McpBridgeUISnapshot methodsFor: 'classes' stamp: 'claude 27/Dec/2026 12:00:00'!
plainNameOf: aBehavior
	"The name of the class, also for its metaclass, whatever the class overrides"
	| class |
	class := (self isMeta: aBehavior)
		ifTrue: [ thisContext object: aBehavior perform: #soleInstance withArguments: #() inClass: Metaclass ]
		ifFalse: [ aBehavior ].
	^ (thisContext object: class perform: #name withArguments: #() inClass: Class) asString! !

!McpBridgeUISnapshot methodsFor: 'classes' stamp: 'claude 27/Dec/2026 12:00:00'!
nameOf: aBehavior
	^ (self isMeta: aBehavior)
		ifTrue: [ (self plainNameOf: aBehavior), ' class' ]
		ifFalse: [ self plainNameOf: aBehavior ]! !

!McpBridgeSharedWorkspace class methodsFor: 'testing' stamp: 'claude 27/Dec/2026 12:00:00'!
isSharedWindow: aWindow
	^ self isOpen and: [ window == aWindow ]! !

!McpBridgeUISnapshot methodsFor: 'panes' stamp: 'claude 27/Dec/2026 12:00:00'!
allMorphsOf: aMorph
	| all |
	all := OrderedCollection new.
	aMorph allMorphsDo: [ :each | all add: each ].
	^ all! !
