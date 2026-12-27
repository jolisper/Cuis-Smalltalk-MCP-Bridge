'From Cuis7.8 [latest update: #7959] on 3 September 2026 at 8:55:58 pm'!
'Description '!
!provides: 'MCP-Bridge' 1 3!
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

!McpBridgeServer commentStamp: 'jlp 3/Sep/2026 20:55:58' prior: 0!
I am a single-session, loopback-only, polling-based TCP server. I accept at most one active connection at a time, on 127.0.0.1 only; a second connection attempt while one is already active is rejected with a "session_busy" error and closed. An inactive active connection is freed after `inactivityTimeoutSeconds` of silence, so a subsequent connection attempt can take its place.

My class-side `pollLoop` process periodically checks the active connection's inactivity timeout and accepts (or rejects) incoming connections queued by my `McpBridgeConnectionQueue`. Send `startOn:` to start listening on a port, and `stop` to shut down.

Send `verbose: true` (before or after `startOn:`) to have connection/request activity — accepted and rejected connections, inactivity-driven cleanup, and each request's op and params — logged via `Transcript log:`. Off by default. Millisecond-precision timestamps and the logging Process' identity only appear on each entry if `Transcript logToFile:`/`logToStdout:` is also enabled (see `Transcript` class comment); without those, entries still show live in the Transcript window, just untimestamped.!

!McpBridgeConnection commentStamp: 'jlp 3/Sep/2026 23:55:00' prior: 0!
I own the request loop for one accepted socket. I read each request line, decode it with `Json`, and dispatch it by its `op` name to a handler method: `handshake`, VM/platform operations (`get_vm_version`, `get_platform_name`, `get_platform_subtype`, `get_loaded_modules`), plus reflection operations (`list_categories`, `list_classes`, `list_protocols`, `list_methods`, `get_method_source`, `get_class_definition`, `get_class_comment`, `list_implementors_of`, `list_senders_of`) that query the running image's class/method organization, and the shared workspace operations (`read_workspace`, `write_workspace`), which `McpBridgeSharedWorkspace` carries out in the UI process. Each handler replies with a success or error envelope. I run my request loop in my own forked `Process`.!

!McpBridgeSharedWorkspace commentStamp: 'claude 26/Dec/2026 12:00:00' prior: 0!
I am the one "Agent Workspace" window through which the user and an AI assistant exchange code. I only read and write its text; only the user evaluates it. I know nothing about sockets or JSON.

My class side holds the window, so it outlives connections and is saved with the image. The window itself identifies the shared workspace, never its title. All my methods must run in the UI process.

A revision identifies the text at one moment. It is a hash with a key of the window, taken from the text as it was before syntax highlighting, which turns `_`, `:=` and `^` into arrow characters.

Operations answer through one of two blocks: `answerBlock`, with a dictionary, or `refusalBlock`, with an error code and a message, in which case nothing changed. A write calls `answerBlock` as soon as the text has changed and refreshes the window afterwards, because highlighting a large text takes seconds.!

!McpBridgeConnection class methodsFor: 'instance creation' stamp: 'jlp 3/Sep/2026 20:55:58'!
on: aSocket
	^ self new setSocket: aSocket! !

!McpBridgeConnection class methodsFor: 'accessing' stamp: 'jlp 3/Sep/2026 20:55:58'!
protocolVersion
	^ 4! !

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
	"The text of the shared workspace is the user's, so it is never logged"
	| op params text |
	op := request at: 'op' ifAbsent: [nil].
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
