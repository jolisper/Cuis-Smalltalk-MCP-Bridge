'From Cuis7.8 [latest update: #7959] on 3 September 2026 at 8:55:58 pm'!
'Description '!
!provides: 'Tests-MCP-Bridge' 1 1!
!requires: 'Cuis-Base' 60 5557 nil!
!requires: 'MCP-Bridge' 1 3 nil!
SystemOrganization addCategory: #'Tests-MCP-Bridge'!


!classDefinition: #McpBridgeTests category: #'Tests-MCP-Bridge'!
TestCase subclass: #McpBridgeTests
	instanceVariableNames: 'clientSocket'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Tests-MCP-Bridge'!
!classDefinition: 'McpBridgeTests class' category: #'Tests-MCP-Bridge'!
McpBridgeTests class
	instanceVariableNames: ''!

!classDefinition: #McpBridgeFailingSocketStub category: #'Tests-MCP-Bridge'!
Object subclass: #McpBridgeFailingSocketStub
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Tests-MCP-Bridge'!
!classDefinition: 'McpBridgeFailingSocketStub class' category: #'Tests-MCP-Bridge'!
McpBridgeFailingSocketStub class
	instanceVariableNames: ''!

!classDefinition: #McpBridgeGoneClientSocketStub category: #'Tests-MCP-Bridge'!
Object subclass: #McpBridgeGoneClientSocketStub
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Tests-MCP-Bridge'!
!classDefinition: 'McpBridgeGoneClientSocketStub class' category: #'Tests-MCP-Bridge'!
McpBridgeGoneClientSocketStub class
	instanceVariableNames: ''!

!classDefinition: #McpBridgeFailingSharedWorkspace category: #'Tests-MCP-Bridge'!
McpBridgeSharedWorkspace subclass: #McpBridgeFailingSharedWorkspace
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Tests-MCP-Bridge'!
!classDefinition: 'McpBridgeFailingSharedWorkspace class' category: #'Tests-MCP-Bridge'!
McpBridgeFailingSharedWorkspace class
	instanceVariableNames: ''!

!classDefinition: #McpBridgeRecordingSocketStub category: #'Tests-MCP-Bridge'!
Object subclass: #McpBridgeRecordingSocketStub
	instanceVariableNames: 'sent'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Tests-MCP-Bridge'!
!classDefinition: 'McpBridgeRecordingSocketStub class' category: #'Tests-MCP-Bridge'!
McpBridgeRecordingSocketStub class
	instanceVariableNames: ''!

!McpBridgeFailingSocketStub commentStamp: 'jlp 4/Sep/2026 16:15:00' prior: 0!
I stand in for a real Socket in tests, simulating a VM-level primitive failure (like the real `SocketPrimitiveFailed` seen from `receiveDataTimeout:`) instead of ever returning data.!

!McpBridgeFailingSharedWorkspace commentStamp: 'claude 26/Dec/2026 12:00:00' prior: 0!
I am a shared workspace whose window opens but whose text cannot be changed.!

!McpBridgeFailingSharedWorkspace class methodsFor: 'simulating' stamp: 'claude 26/Dec/2026 12:00:00'!
changeTextFrom: start to: stop with: aString
	self error: 'insertion failed (simulated)'! !

!McpBridgeFailingSocketStub methodsFor: 'simulating' stamp: 'jlp 4/Sep/2026 16:15:00'!
receiveDataTimeout: seconds
	^ Error signal: 'primSocketReceiveDataAvailable: failed (simulated)'! !

!McpBridgeFailingSocketStub methodsFor: 'simulating' stamp: 'jlp 4/Sep/2026 16:15:00'!
isConnected
	^ false! !

!McpBridgeGoneClientSocketStub commentStamp: 'claude 26/Dec/2026 12:00:00' prior: 0!
I stand in for a real Socket whose client sent one request and went away before reading the reply.!

!McpBridgeGoneClientSocketStub methodsFor: 'simulating' stamp: 'claude 26/Dec/2026 12:00:00'!
receiveDataTimeout: seconds
	^ '{"op": "get_platform_name", "params": {}}', String lfString! !

!McpBridgeGoneClientSocketStub methodsFor: 'simulating' stamp: 'claude 26/Dec/2026 12:00:00'!
sendData: aString
	^ ConnectionTimedOut signal: 'send data timeout; data not sent'! !

!McpBridgeGoneClientSocketStub methodsFor: 'simulating' stamp: 'claude 26/Dec/2026 12:00:00'!
isValid
	^ true! !

!McpBridgeGoneClientSocketStub methodsFor: 'simulating' stamp: 'claude 26/Dec/2026 12:00:00'!
isConnected
	^ false! !

!McpBridgeTests methodsFor: 'running' stamp: 'jlp 3/Sep/2026 20:55:58'!
setUp
	super setUp.! !

!McpBridgeTests methodsFor: 'running' stamp: 'jlp 3/Sep/2026 20:55:58'!
tearDown
	clientSocket ifNotNil: [clientSocket destroy].
	McpBridgeServer inactivityTimeoutSeconds: 60.
	McpBridgeServer verbose: false.
	McpBridgeServer treatAsVisibleUI: false.
	McpBridgeServer stop.
	self closeSharedWorkspace.
	super tearDown.! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 3/Sep/2026 20:55:58'!
testStartOnMakesServerReachableViaTcp
	"Given a McpBridgeServer started on a test port"
	McpBridgeServer startOn: 17890.

	"When a client socket connects to that port on localhost"
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17890.
	clientSocket waitForConnectionFor: 2.

	"Then the connection succeeds"
	self assert: clientSocket isConnected! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 5/Sep/2026 09:00:00'!
testProtocolVersionIsFour
	"Given the McpBridgeConnection class"
	| version |

	"When asking for its protocol version"
	version := McpBridgeConnection protocolVersion.

	"Then it is 4, so an older package fails the handshake with protocol_mismatch"
	self assert: version = 4! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 3/Sep/2026 20:55:58'!
testStartOnBindsOnlyToLoopback
	"Given a McpBridgeServer started on a test port"
	| connectionQueue listeningSocket |
	McpBridgeServer startOn: 17891.

	"When inspecting the local address the underlying listening socket is bound to"
	connectionQueue := McpBridgeServer instVarNamed: 'connectionQueue'.
	listeningSocket := connectionQueue instVarNamed: 'socket'.

	"Then it is bound to the loopback address only, never a wildcard/any-interface address"
	self assert: listeningSocket localAddressString = '127.0.0.1'! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 3/Sep/2026 20:55:58'!
testSecondConnectionWhileOneActiveGetsSessionBusy
	"Given a McpBridgeServer started on a test port with one connection already active"
	| firstSocket response expectedJson |
	McpBridgeServer startOn: 17892.
	firstSocket := Socket newTCP.
	[
		firstSocket
			connectTo: (NetNameResolver addressFromString: '127.0.0.1')
			port: 17892.
		firstSocket waitForConnectionFor: 2.
		self assert: firstSocket isConnected.

		"When a second client connects while the first connection is already active"
		clientSocket := Socket newTCP.
		clientSocket
			connectTo: (NetNameResolver addressFromString: '127.0.0.1')
			port: 17892.
		clientSocket waitForConnectionFor: 2.

		"Then the second connection receives a session_busy error line and is closed, while the first connection is left alone"
		response := clientSocket receiveDataTimeout: 2.
		expectedJson := '{"ok": false, "error": {"code": "session_busy", "message": "a session is already active; only one connection is allowed at a time"}}', String lfString.
		self assert: response equals: expectedJson.
		self assert: firstSocket isConnected.
	] ensure: [ firstSocket destroy ]! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 3/Sep/2026 20:55:58'!
testStaleActiveConnectionIsFreedAfterInactivityTimeout
	"Given a McpBridgeServer with a short inactivity timeout, and a first connection that goes silent"
	| firstSocket response |
	McpBridgeServer inactivityTimeoutSeconds: 0.2.
	McpBridgeServer startOn: 17893.
	firstSocket := Socket newTCP.
	[
		firstSocket
			connectTo: (NetNameResolver addressFromString: '127.0.0.1')
			port: 17893.
		firstSocket waitForConnectionFor: 2.
		self assert: firstSocket isConnected.

		"When the first connection stays silent past the inactivity timeout, and a second client then connects"
		(Delay forSeconds: 1) wait.
		clientSocket := Socket newTCP.
		clientSocket
			connectTo: (NetNameResolver addressFromString: '127.0.0.1')
			port: 17893.
		clientSocket waitForConnectionFor: 2.

		"Then the second connection is accepted as the new active session, not rejected with session_busy"
		response := clientSocket receiveDataTimeout: 1.
		self assert: response isEmpty.
	] ensure: [ firstSocket destroy ]! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 3/Sep/2026 20:55:58'!
testHandshakeRequestGetsSuccessResponse
	"Given a McpBridgeServer started on a test port with a client connected to it"
	| response expectedJson |
	McpBridgeServer startOn: 17894.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17894.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.

	"When the client sends the handshake request line"
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.

	"Then the client receives the handshake success response line"
	response := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": true, "result": {"protocol_version": 4}}', String lfString.
	self assert: response equals: expectedJson! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 3/Sep/2026 20:55:58'!
testHandshakeRequestWithMismatchedVersionGetsProtocolMismatchError
	"Given a McpBridgeServer started on a test port with a client connected to it"
	| response expectedJson |
	McpBridgeServer startOn: 17895.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17895.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.

	"When the client sends a handshake request line with a protocol_version that does not match the server's own"
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 2}}', String lfString.

	"Then the client receives a protocol_mismatch error response line naming both versions"
	response := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": false, "error": {"code": "protocol_mismatch", "message": "protocol version mismatch: expected 4, got 2"}}', String lfString.
	self assert: response equals: expectedJson! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 3/Sep/2026 20:55:58'!
testMalformedJsonAfterHandshakeGetsInvalidRequestError
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response expectedJson |
	McpBridgeServer startOn: 17896.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17896.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": true, "result": {"protocol_version": 4}}', String lfString.
	self assert: response equals: expectedJson.

	"When the client then sends a line of malformed JSON"
	clientSocket sendData: 'not valid json{', String lfString.

	"Then the client receives an invalid_request error response, and the connection is not dropped"
	response := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": false, "error": {"code": "invalid_request", "message": "malformed JSON request"}}', String lfString.
	self assert: response equals: expectedJson! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 3/Sep/2026 20:55:58'!
testHandshakeWithNonObjectParamsGetsInternalError
	"Given a McpBridgeServer started on a test port with a client connected to it"
	| response expectedJson |
	McpBridgeServer startOn: 17898.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17898.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.

	"When the client sends a handshake request whose params value is not an object/dictionary"
	clientSocket sendData: '{"op": "handshake", "params": "oops"}', String lfString.

	"Then the client receives an internal_error response, and the connection is not dropped"
	response := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": false, "error": {"code": "internal_error", "message": "unexpected error handling request: String>>between:and:"}}', String lfString.
	self assert: response equals: expectedJson! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 3/Sep/2026 20:55:58'!
testUnrecognizedOpAfterHandshakeGetsInvalidRequestError
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response expectedJson |
	McpBridgeServer startOn: 17897.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17897.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": true, "result": {"protocol_version": 4}}', String lfString.
	self assert: response equals: expectedJson.

	"When the client then sends a well-formed request naming an unrecognized operation"
	clientSocket sendData: '{"op": "not_a_real_operation", "params": {}}', String lfString.

	"Then the client receives an invalid_request error response, and the connection is not dropped"
	response := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": false, "error": {"code": "invalid_request", "message": "unrecognized operation: not_a_real_operation"}}', String lfString.
	self assert: response equals: expectedJson! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 3/Sep/2026 20:55:58'!
testListCategoriesRequestGetsSortedCategoryList
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded result |
	McpBridgeServer startOn: 17899.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17899.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a list_categories request"
	clientSocket sendData: '{"op": "list_categories", "params": {}}', String lfString.

	"Then the client receives a success response whose result is an alphabetically sorted array of category names that includes categories known to exist in this image"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	self assert: (result includes: 'MCP-Bridge').
	self assert: (result includes: 'Tests-MCP-Bridge').
	self assert: result asSortedCollection asArray equals: result asArray! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 3/Sep/2026 20:55:58'!
testGetVmVersionRequestGetsVmVersionString
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded result |
	McpBridgeServer startOn: 17930.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17930.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a get_vm_version request"
	clientSocket sendData: '{"op": "get_vm_version", "params": {}}', String lfString.

	"Then the client receives a success response whose result is the VM version string"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	self assert: result isString.
	self assert: result equals: Smalltalk vmVersion.
	self assert: (result includesSubString: 'VMMaker.oscog-eem.')! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 3/Sep/2026 21:00:00'!
testGetPlatformNameRequestGetsPlatformNameString
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded result |
	McpBridgeServer startOn: 17931.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17931.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a get_platform_name request"
	clientSocket sendData: '{"op": "get_platform_name", "params": {}}', String lfString.

	"Then the client receives a success response whose result is the platform name string"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	self assert: result isString.
	self assert: result equals: Smalltalk platformName! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 18/Oct/2026 12:00:00'!
testGetPlatformSubtypeRequestGetsPlatformSubtypeString
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded result |
	McpBridgeServer startOn: 17932.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17932.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a get_platform_subtype request"
	clientSocket sendData: '{"op": "get_platform_subtype", "params": {}}', String lfString.

	"Then the client receives a success response whose result is the platform subtype string"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	self assert: result isString.
	self assert: result equals: Smalltalk platformSubtype! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 18/Oct/2026 10:00:00'!
testGetLoadedModulesRequestGetsBuiltinAndLoadedArrays
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded result builtin loaded |
	McpBridgeServer startOn: 17933.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17933.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a get_loaded_modules request"
	clientSocket sendData: '{"op": "get_loaded_modules", "params": {}}', String lfString.

	"Then the client receives a success response whose result has builtin and loaded arrays of strings, in VM order"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	self assert: result keys asSortedCollection asArray equals: #('builtin' 'loaded').
	builtin := (result at: 'builtin') asArray.
	loaded := (result at: 'loaded') asArray.
	self assert: (builtin allSatisfy: [:each | each isString]).
	self assert: (loaded allSatisfy: [:each | each isString]).
	self assert: builtin equals: (Smalltalk listBuiltinModules collect: [:each | each asString]) asArray.
	self assert: loaded equals: (Smalltalk listLoadedModules collect: [:each | each asString]) asArray.
	self assert: builtin notEmpty.
	self assert: (builtin anySatisfy: [:each | each last = $)])! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 18/Oct/2026 13:00:00'!
testNewOpsShareSessionWithExistingOnes
	"Given a McpBridgeServer started on a test port with connection A already handshaken at protocol_version 4"
	| secondSocket response decoded |
	McpBridgeServer startOn: 17934.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17934.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).
	secondSocket := Socket newTCP.
	[
		"When a second connection B connects while A is active"
		secondSocket
			connectTo: (NetNameResolver addressFromString: '127.0.0.1')
			port: 17934.
		secondSocket waitForConnectionFor: 2.
		response := secondSocket receiveDataTimeout: 2.

		"Then B receives session_busy, and A's get_vm_version request still answers the VM version string"
		self assert: response equals: ('{"ok": false, "error": {"code": "session_busy", "message": "a session is already active; only one connection is allowed at a time"}}', String lfString).
		clientSocket sendData: '{"op": "get_vm_version", "params": {}}', String lfString.
		response := clientSocket receiveDataTimeout: 2.
		decoded := Json readFrom: (ReadStream on: response).
		self assert: (decoded at: 'ok') equals: true.
		self assert: (decoded at: 'result') equals: Smalltalk vmVersion.
	] ensure: [ secondSocket destroy ]! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 18/Oct/2026 14:00:00'!
testFourVmFactOpsLeaveImageStateUnchanged
	"Given a McpBridgeServer started on a test port with a handshaken client, and snapshots of the loaded modules and system categories"
	| response decoded modulesBefore categoryCountBefore |
	modulesBefore := Smalltalk listLoadedModules asArray copy.
	categoryCountBefore := SystemOrganization categories size.
	McpBridgeServer startOn: 17935.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17935.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client sends get_vm_version, get_platform_name, get_platform_subtype and get_loaded_modules"
	#('get_vm_version' 'get_platform_name' 'get_platform_subtype' 'get_loaded_modules') do: [:op |
		clientSocket sendData: '{"op": "', op, '", "params": {}}', String lfString.
		response := clientSocket receiveDataTimeout: 2.
		decoded := Json readFrom: (ReadStream on: response).
		self assert: (decoded at: 'ok') equals: true].

	"Then the loaded modules and the number of system categories are unchanged"
	self assert: Smalltalk listLoadedModules asArray equals: modulesBefore.
	self assert: SystemOrganization categories size equals: categoryCountBefore! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 3/Sep/2026 20:55:58'!
testListClassesRequestGetsSortedClassListForCategory
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded result |
	McpBridgeServer startOn: 17900.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17900.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a list_classes request for an existing category"
	clientSocket sendData: '{"op": "list_classes", "params": {"category": "MCP-Bridge"}}', String lfString.

	"Then the client receives a success response whose result is the sorted array of class names in that category"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	self assert: result asArray equals: #('McpBridgeConnection' 'McpBridgeConnectionQueue' 'McpBridgeServer' 'McpBridgeSharedWorkspace')! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 3/Sep/2026 20:55:58'!
testListClassesRequestForNonexistentCategoryGetsNotFoundError
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response expectedJson |
	McpBridgeServer startOn: 17901.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17901.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a list_classes request naming a category that does not exist in the image"
	clientSocket sendData: '{"op": "list_classes", "params": {"category": "NotARealCategory12345"}}', String lfString.

	"Then the client receives a not_found error response naming the missing category"
	response := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": false, "error": {"code": "not_found", "message": "category not found: ''NotARealCategory12345''"}}', String lfString.
	self assert: response equals: expectedJson! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 3/Sep/2026 21:05:00'!
testListProtocolsRequestGetsInstanceAndClassSideProtocolLists
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded result |
	McpBridgeServer startOn: 17902.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17902.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a list_protocols request for an existing class"
	clientSocket sendData: '{"op": "list_protocols", "params": {"class": "McpBridgeConnection"}}', String lfString.

	"Then the client receives a success response whose result carries the instance-side and class-side protocol names, each sorted alphabetically"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	self assert: ((result at: 'instance') includes: 'private').
	self assert: ((result at: 'instance') includes: 'starting').
	self assert: (result at: 'instance') asArray asSortedCollection asArray equals: (result at: 'instance') asArray.
	self assert: ((result at: 'class') includes: 'accessing').
	self assert: ((result at: 'class') includes: 'instance creation').
	self assert: (result at: 'class') asArray asSortedCollection asArray equals: (result at: 'class') asArray! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 4/Sep/2026 00:00:00'!
testListProtocolsRequestForNonexistentClassGetsNotFoundError
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response expectedJson |
	McpBridgeServer startOn: 17903.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17903.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a list_protocols request naming a class that does not exist in the image"
	clientSocket sendData: '{"op": "list_protocols", "params": {"class": "NotARealClass12345"}}', String lfString.

	"Then the client receives a not_found error response naming the missing class"
	response := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": false, "error": {"code": "not_found", "message": "class not found: ''NotARealClass12345''"}}', String lfString.
	self assert: response equals: expectedJson! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 4/Sep/2026 00:00:00'!
testListMethodsRequestGetsSortedMethodListForClassProtocolAndSide
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded result |
	McpBridgeServer startOn: 17904.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17904.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a list_methods request for an existing class, protocol and side"
	clientSocket sendData: '{"op": "list_methods", "params": {"class": "McpBridgeConnection", "protocol": "private", "side": "instance"}}', String lfString.

	"Then the client receives a success response whose result is the sorted array of method selectors in that class, protocol and side"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	self assert: (result includes: 'handleHandshake:').
	self assert: result asArray asSortedCollection asArray equals: result asArray! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 4/Sep/2026 21:00:00'!
testListMethodsRequestForNonexistentClassOrInvalidSideGetsNotFoundError
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response expectedJson |
	McpBridgeServer startOn: 17905.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17905.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client sends a list_methods request naming a class that does not exist in the image"
	clientSocket sendData: '{"op": "list_methods", "params": {"class": "NotARealClass12345", "protocol": "private", "side": "instance"}}', String lfString.

	"Then the client receives a not_found error response naming the missing class"
	response := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": false, "error": {"code": "not_found", "message": "class not found: ''NotARealClass12345''"}}', String lfString.
	self assert: response equals: expectedJson.

	"When the client then sends a list_methods request for an existing class with an unrecognized side value"
	clientSocket sendData: '{"op": "list_methods", "params": {"class": "McpBridgeConnection", "protocol": "private", "side": "sideways"}}', String lfString.

	"Then the client receives a not_found error response, not invalid_request, since the side value is well-formed but not a valid enum member"
	response := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": false, "error": {"code": "not_found", "message": "side not found: ''', 'sideways', '''"}}', String lfString.
	self assert: response equals: expectedJson! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 4/Sep/2026 18:30:00'!
testListMethodsRequestForNonexistentProtocolGetsNotFoundErrorNotEmptyList
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response expectedJson |
	McpBridgeServer startOn: 17914.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17914.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client sends a list_methods request for an existing class and side, but a protocol name that does not exist on it"
	clientSocket sendData: '{"op": "list_methods", "params": {"class": "McpBridgeConnection", "protocol": "NotARealProtocol12345", "side": "instance"}}', String lfString.

	"Then the client receives a not_found error response naming the missing protocol, rather than a
	misleading empty success result (the underlying Categorizer>>listAtCategoryNamed: silently
	answers #() for an unknown category name, which would otherwise be indistinguishable from a
	real, empty protocol)"
	response := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": false, "error": {"code": "not_found", "message": "protocol not found: ''NotARealProtocol12345''"}}', String lfString.
	self assert: response equals: expectedJson! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 4/Sep/2026 21:30:00'!
testGetMethodSourceRequestGetsMethodSourceText
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded result |
	McpBridgeServer startOn: 17906.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17906.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a get_method_source request for an existing class, selector and side"
	clientSocket sendData: '{"op": "get_method_source", "params": {"class": "McpBridgeConnection", "selector": "setSocket:", "side": "instance"}}', String lfString.

	"Then the client receives a success response whose result is a string containing the method's source text"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	self assert: (result includesSubstring: 'setSocket:' caseSensitive: true).
	self assert: (result includesSubstring: 'socket := aSocket' caseSensitive: true)! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 4/Sep/2026 23:00:00'!
testGetClassDefinitionRequestGetsClassDefinitionFields
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded result |
	McpBridgeServer startOn: 17908.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17908.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a get_class_definition request for an existing class"
	clientSocket sendData: '{"op": "get_class_definition", "params": {"class": "McpBridgeConnection"}}', String lfString.

	"Then the client receives a success response whose result carries the class's superclass name, instance variable names, class variable names and category"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	self assert: (result at: 'superclass') equals: 'Object'.
	self assert: (result at: 'instance_variable_names') asArray equals: #('socket' 'process').
	self assert: (result at: 'class_variable_names') asArray equals: #().
	self assert: (result at: 'category') equals: 'MCP-Bridge'! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 4/Sep/2026 22:00:00'!
testGetMethodSourceRequestForInstanceOnlySelectorOnClassSideGetsNotFoundError
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response expectedJson |
	McpBridgeServer startOn: 17907.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17907.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client sends a get_method_source request for a selector that only exists on the instance side, but names side: class"
	clientSocket sendData: '{"op": "get_method_source", "params": {"class": "McpBridgeConnection", "selector": "setSocket:", "side": "class"}}', String lfString.

	"Then the client receives a not_found error response, since the sides are independent namespaces and setSocket: is not implemented on the class side"
	response := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": false, "error": {"code": "not_found", "message": "method not found: McpBridgeConnection class>>setSocket:"}}', String lfString.
	self assert: response equals: expectedJson! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 4/Sep/2026 23:30:00'!
testGetClassDefinitionRequestForNonexistentClassGetsNotFoundError
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response expectedJson |
	McpBridgeServer startOn: 17909.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17909.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a get_class_definition request naming a class that does not exist in the image"
	clientSocket sendData: '{"op": "get_class_definition", "params": {"class": "NotARealClass12345"}}', String lfString.

	"Then the client receives a not_found error response naming the missing class"
	response := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": false, "error": {"code": "not_found", "message": "class not found: ''NotARealClass12345''"}}', String lfString.
	self assert: response equals: expectedJson! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 4/Sep/2026 23:45:00'!
testGetClassCommentRequestGetsClassCommentText
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded result |
	McpBridgeServer startOn: 17910.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17910.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a get_class_comment request for a class with a comment set"
	clientSocket sendData: '{"op": "get_class_comment", "params": {"class": "McpBridgeServer"}}', String lfString.

	"Then the client receives a success response whose result contains the class's actual comment text"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	self assert: (result includesSubstring: 'single-session, loopback-only, polling-based TCP server' caseSensitive: true)! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 4/Sep/2026 23:50:00'!
testGetClassCommentRequestForNonexistentClassGetsNotFoundError
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response expectedJson |
	McpBridgeServer startOn: 17911.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17911.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a get_class_comment request naming a class that does not exist in the image"
	clientSocket sendData: '{"op": "get_class_comment", "params": {"class": "NotARealClass12345"}}', String lfString.

	"Then the client receives a not_found error response naming the missing class"
	response := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": false, "error": {"code": "not_found", "message": "class not found: ''NotARealClass12345''"}}', String lfString.
	self assert: response equals: expectedJson! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 4/Sep/2026 23:55:00'!
testGetClassCommentRequestForUncommentedClassGetsNullResult
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response expectedJson |
	McpBridgeServer startOn: 17912.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17912.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a get_class_comment request for a class that exists but has no comment set"
	clientSocket sendData: '{"op": "get_class_comment", "params": {"class": "McpBridgeConnectionQueue"}}', String lfString.

	"Then the client receives a success response whose result is JSON null, not an error and not the default comment template text"
	response := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": true, "result": null}', String lfString.
	self assert: response equals: expectedJson! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 4/Sep/2026 16:15:00'!
testRequestLoopTerminatesCleanlyWhenSocketReceiveRaisesAnError
	"Given a McpBridgeConnection whose underlying socket raises an Error from receiveDataTimeout: (simulating a real VM primitive failure like SocketPrimitiveFailed)"
	| connection |
	connection := McpBridgeConnection on: McpBridgeFailingSocketStub new.

	"When the connection's request loop is started"
	connection start.
	(Delay forMilliseconds: 200) wait.

	"Then the request-loop process ends itself instead of leaving the error unhandled, which would otherwise open an interactive debugger and leave the process suspended forever"
	self assert: (connection instVarNamed: 'process') isTerminated! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 4/Sep/2026 17:00:00'!
testVerboseDefaultsToFalse
	"The verbose flag is off by default, since logging is opt-in"
	self deny: McpBridgeServer verbose! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 4/Sep/2026 17:30:00'!
testActiveConnectionSurvivesPastInactivityTimeoutWhenRequestsKeepArriving
	"Given a McpBridgeServer with a short inactivity timeout, and a connection that keeps sending requests spaced closer together than that timeout"
	| response |
	McpBridgeServer inactivityTimeoutSeconds: 0.3.
	McpBridgeServer startOn: 17913.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17913.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client sends two more requests, each within the timeout window of the previous one, but whose combined elapsed time exceeds the timeout"
	(Delay forMilliseconds: 200) wait.
	clientSocket sendData: '{"op": "list_categories", "params": {}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: (response includesSubstring: '"ok": true' caseSensitive: true).

	(Delay forMilliseconds: 200) wait.
	clientSocket sendData: '{"op": "list_categories", "params": {}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.

	"Then the connection is still alive and answered the third request normally, since each gap between requests stayed under the timeout — activity, not mere age since accept, is what keeps a connection alive"
	self assert: (response includesSubstring: '"ok": true' caseSensitive: true).
	self assert: clientSocket isConnected! !

!McpBridgeTests methodsFor: 'tests' stamp: 'jlp 4/Sep/2026 17:00:00'!
testVerboseCanBeSetAndRead
	"Given verbose is set to true"
	McpBridgeServer verbose: true.

	"Then it reads back as true"
	self assert: McpBridgeServer verbose.

	"And setting it back to false reads back as false"
	McpBridgeServer verbose: false.
	self deny: McpBridgeServer verbose! !

!McpBridgeTests methodsFor: 'tests' stamp: 'claude 19/Sep/2026 19:30:00'!
testListImplementorsOfRequestGetsSortedMethodReferenceArray
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded result sorted |
	McpBridgeServer startOn: 17915.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17915.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a list_implementors_of request for a widely-implemented selector"
	clientSocket sendData: '{"op": "list_implementors_of", "params": {"selector": "setSocket:"}}', String lfString.

	"Then the client receives a success response whose result is an array of class/selector/side entries, sorted alphabetically by class name, and includes a well-known implementor"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	self assert: (result detect: [:each |
		(each at: 'class') = 'McpBridgeConnection'
			and: [(each at: 'selector') = 'setSocket:'
			and: [(each at: 'side') = 'instance']]] ifNone: [nil]) notNil.
	sorted := result asSortedCollection: [:a :b | (a at: 'class') <= (b at: 'class')].
	self assert: sorted asArray equals: result asArray! !

!McpBridgeTests methodsFor: 'private' stamp: 'claude 19/Sep/2026 21:00:00'!
receiveFullResponseFrom: aSocket
	"Read data from aSocket in a loop, accumulating chunks, until the buffer contains a
	complete NDJSON line (ends in a newline). A single receiveDataTimeout: call can return
	at most 2000 bytes regardless of how much is available, so any response near or over
	that size requires more than one read to arrive in full."
	| buffer chunk |
	buffer := String new.
	[buffer includesSubstring: String lfString caseSensitive: true] whileFalse: [
		chunk := aSocket receiveDataTimeout: 2.
		chunk isEmpty ifFalse: [ buffer := buffer , chunk ] ].
	^ buffer! !

!McpBridgeTests methodsFor: 'private' stamp: 'claude 20/Sep/2026 00:30:00'!
fixtureArrayReferencingSelectorWithoutSendingIt
	"Exists only as a fixture for testListSendersOfRequestMatchesLiteralReferenceNotJustSends.
	The literal array below contains #zzzFixtureSelectorNeverSentNorImplemented as a bare Symbol
	literal -- never as an actual message send -- proving list_senders_of matches any literal
	reference in a method's compiled form, not only true call sites."
	^ #(#zzzFixtureSelectorNeverSentNorImplemented 42 'unused')! !

!McpBridgeTests methodsFor: 'private' stamp: 'claude 20/Sep/2026 01:15:00'!
zzzFixtureSelectorOnBothSides
	"Exists only as a fixture for testListImplementorsOfRequestReportsSameSelectorOnBothSidesAsTwoRows -- deliberately implemented under the identical selector name on both the instance side (this method) and the class side (McpBridgeTests class>>zzzFixtureSelectorOnBothSides), to prove list_implementors_of reports them as two independent rows rather than collapsing them."
	^ 1! !

!McpBridgeTests class methodsFor: 'private' stamp: 'claude 20/Sep/2026 01:15:00'!
zzzFixtureSelectorOnBothSides
	"Class-side counterpart of the instance-side fixture of the same name -- see that method's comment."
	^ 2! !

!McpBridgeTests methodsFor: 'tests' stamp: 'claude 19/Sep/2026 21:00:00'!
testListImplementorsOfRequestGetsFullSortedArrayAcrossMultipleReadChunks
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded result |
	McpBridgeServer startOn: 17916.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17916.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a list_implementors_of request for a selector implemented across many real classes in the image, large enough that the response exceeds a single 2000-byte socket read"
	clientSocket sendData: '{"op": "list_implementors_of", "params": {"selector": "printOn:"}}', String lfString.

	"Then, reading the full multi-chunk response via receiveFullResponseFrom:, the client receives a success response whose result is the complete, alphabetically sorted array of class/selector/side entries, including well-known implementors"
	response := self receiveFullResponseFrom: clientSocket.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	self assert: (result detect: [:each |
		(each at: 'class') = 'Collection'
			and: [(each at: 'selector') = 'printOn:'
			and: [(each at: 'side') = 'instance']]] ifNone: [nil]) notNil.
	self assert: (result detect: [:each |
		(each at: 'class') = 'Object'
			and: [(each at: 'selector') = 'printOn:'
			and: [(each at: 'side') = 'instance']]] ifNone: [nil]) notNil.
	self assert: (result asSortedCollection: [:a :b | (a at: 'class') <= (b at: 'class')]) asArray equals: result asArray! !

!McpBridgeTests methodsFor: 'tests' stamp: 'claude 19/Sep/2026 21:30:00'!
testListSendersOfRequestGetsMethodReferenceArrayNamingTheSender
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded result |
	McpBridgeServer startOn: 17917.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17917.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a list_senders_of request for a selector known to be referenced by another method's body"
	clientSocket sendData: '{"op": "list_senders_of", "params": {"selector": "setSocket:"}}', String lfString.

	"Then the client receives a success response whose result is an array of class/selector/side entries naming the sending method (McpBridgeConnection class>>on:), not the queried selector itself"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	self assert: (result detect: [:each |
		(each at: 'class') = 'McpBridgeConnection'
			and: [(each at: 'selector') = 'on:'
			and: [(each at: 'side') = 'class']]] ifNone: [nil]) notNil! !

!McpBridgeTests methodsFor: 'tests' stamp: 'claude 19/Sep/2026 22:00:00'!
testListImplementorsOfRequestForUnknownSelectorGetsEmptyArray
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded |
	McpBridgeServer startOn: 17918.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17918.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a list_implementors_of request for a selector that does not exist anywhere in the image"
	clientSocket sendData: '{"op": "list_implementors_of", "params": {"selector": "thisSelectorDoesNotExistAnywhereInThisImage12345"}}', String lfString.

	"Then the client receives a success response whose result is exactly an empty array, not an error"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	self assert: (decoded at: 'result') isEmpty! !

!McpBridgeTests methodsFor: 'tests' stamp: 'claude 19/Sep/2026 22:15:00'!
testListSendersOfRequestForUnknownSelectorGetsEmptyArray
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded |
	McpBridgeServer startOn: 17919.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17919.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a list_senders_of request for a selector that does not exist anywhere in the image"
	clientSocket sendData: '{"op": "list_senders_of", "params": {"selector": "thisSelectorDoesNotExistAnywhereInThisImage12345"}}', String lfString.

	"Then the client receives a success response whose result is exactly an empty array, not an error"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	self assert: (decoded at: 'result') isEmpty! !

!McpBridgeTests methodsFor: 'tests' stamp: 'claude 19/Sep/2026 22:30:00'!
testListImplementorsOfRequestWithMissingSelectorGetsInvalidRequestError
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded |
	McpBridgeServer startOn: 17920.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17920.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a list_implementors_of request with no selector param at all"
	clientSocket sendData: '{"op": "list_implementors_of", "params": {}}', String lfString.

	"Then the client receives an invalid_request error response, without attempting to reach the image"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: false.
	self assert: ((decoded at: 'error') at: 'code') equals: 'invalid_request'! !

!McpBridgeTests methodsFor: 'tests' stamp: 'claude 19/Sep/2026 22:45:00'!
testListSendersOfRequestWithMissingSelectorGetsInvalidRequestError
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded |
	McpBridgeServer startOn: 17921.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17921.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a list_senders_of request with no selector param at all"
	clientSocket sendData: '{"op": "list_senders_of", "params": {}}', String lfString.

	"Then the client receives an invalid_request error response, without attempting to reach the image"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: false.
	self assert: ((decoded at: 'error') at: 'code') equals: 'invalid_request'! !

!McpBridgeTests methodsFor: 'tests' stamp: 'claude 20/Sep/2026 00:15:00'!
testListImplementorsOfResultRowChainsDirectlyIntoGetMethodSource
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded result row requestJson sourceResponse sourceDecoded sourceResult |
	McpBridgeServer startOn: 17922.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17922.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client sends a list_implementors_of request, decodes the single-entry result, and then sends a second get_method_source request built literally from that row's class/selector/side values, not hardcoded literals"
	clientSocket sendData: '{"op": "list_implementors_of", "params": {"selector": "setSocket:"}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	row := result first.
	requestJson := '{"op": "get_method_source", "params": {"class": "', (row at: 'class'), '", "selector": "', (row at: 'selector'), '", "side": "', (row at: 'side'), '"}}', String lfString.
	clientSocket sendData: requestJson.

	"Then the second response is a success whose result string contains the real body of McpBridgeConnection>>setSocket:"
	sourceResponse := clientSocket receiveDataTimeout: 2.
	sourceDecoded := Json readFrom: (ReadStream on: sourceResponse).
	self assert: (sourceDecoded at: 'ok') equals: true.
	sourceResult := sourceDecoded at: 'result'.
	self assert: (sourceResult includesSubstring: 'socket := aSocket' caseSensitive: true)! !

!McpBridgeTests methodsFor: 'tests' stamp: 'claude 20/Sep/2026 00:30:00'!
testListSendersOfRequestMatchesLiteralReferenceNotJustSends
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded result |
	McpBridgeServer startOn: 17923.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17923.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a list_senders_of request for a selector that appears only as a bare literal inside a nested literal array, never as an actual message send"
	clientSocket sendData: '{"op": "list_senders_of", "params": {"selector": "zzzFixtureSelectorNeverSentNorImplemented"}}', String lfString.

	"Then the client receives a success response whose result includes the fixture method, which is reported as a sender purely because it references the selector as a literal, even though it never actually sends it"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	self assert: (result detect: [:each |
		(each at: 'class') = 'McpBridgeTests'
			and: [(each at: 'selector') = 'fixtureArrayReferencingSelectorWithoutSendingIt'
			and: [(each at: 'side') = 'instance']]] ifNone: [nil]) notNil! !

!McpBridgeTests methodsFor: 'tests' stamp: 'claude 20/Sep/2026 01:00:00'!
testListImplementorsOfSelectorMatchingIsCaseSensitive
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded |
	McpBridgeServer startOn: 17924.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17924.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a list_implementors_of request for a wrong-case version of the real, known-implemented selector setSocket: (capital S instead of lowercase)"
	clientSocket sendData: '{"op": "list_implementors_of", "params": {"selector": "SetSocket:"}}', String lfString.

	"Then the client receives a success response whose result is exactly an empty array, proving the wrong-case string does not match the real, correctly-cased implementor -- matching is case-sensitive, not case-insensitive"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	self assert: (decoded at: 'result') isEmpty! !

!McpBridgeTests methodsFor: 'tests' stamp: 'claude 20/Sep/2026 01:15:00'!
testListImplementorsOfRequestReportsSameSelectorOnBothSidesAsTwoRows
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded result |
	McpBridgeServer startOn: 17925.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17925.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a list_implementors_of request for a selector implemented under the identical name on both the instance side and the class side of McpBridgeTests"
	clientSocket sendData: '{"op": "list_implementors_of", "params": {"selector": "zzzFixtureSelectorOnBothSides"}}', String lfString.

	"Then the client receives a success response whose result contains exactly two entries for McpBridgeTests, one per side, neither collapsed into the other"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	self assert: (result detect: [:each |
		(each at: 'class') = 'McpBridgeTests'
			and: [(each at: 'selector') = 'zzzFixtureSelectorOnBothSides'
			and: [(each at: 'side') = 'instance']]] ifNone: [nil]) notNil.
	self assert: (result detect: [:each |
		(each at: 'class') = 'McpBridgeTests'
			and: [(each at: 'selector') = 'zzzFixtureSelectorOnBothSides'
			and: [(each at: 'side') = 'class']]] ifNone: [nil]) notNil.
	self assert: (result select: [:each | (each at: 'class') = 'McpBridgeTests']) size equals: 2! !

!McpBridgeTests methodsFor: 'tests' stamp: 'claude 20/Sep/2026 01:30:00'!
testGetMethodSourceForStaleImplementorsRowGetsOrdinaryNotFoundError
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded result row requestJson staleResponse expectedJson |
	McpBridgeServer startOn: 17926.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17926.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client sends a list_implementors_of request, decodes the single real row, then builds a get_method_source request using that row's real class and side but a substituted, deliberately nonexistent selector -- simulating a row that has gone stale since it was listed, because the method it once named has since been removed"
	clientSocket sendData: '{"op": "list_implementors_of", "params": {"selector": "setSocket:"}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	row := result first.
	requestJson := '{"op": "get_method_source", "params": {"class": "', (row at: 'class'), '", "selector": "thisMethodWasRemovedAfterListingItSelector12345", "side": "', (row at: 'side'), '"}}', String lfString.
	clientSocket sendData: requestJson.

	"Then the response is an ordinary not_found error, identical in code and shape to any other nonexistent-selector get_method_source call, proving there is no separate stale-row handling path"
	staleResponse := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": false, "error": {"code": "not_found", "message": "method not found: ', (row at: 'class'), '>>thisMethodWasRemovedAfterListingItSelector12345"}}', String lfString.
	self assert: staleResponse equals: expectedJson! !

!McpBridgeTests methodsFor: 'private' stamp: 'claude 20/Sep/2026 10:00:00'!
zzzFixtureSenderNamedWithLaterAlphabeticalOrder
	"Exists only as a fixture for testListSendersOfRequestSortsBySelectorWithinSameClassAndSide.
	Both this method and zzzFixtureSenderNamedWithEarlierAlphabeticalOrder send the same
	made-up selector, giving list_senders_of two rows in the same class and side, differing
	only by selector -- proving (or disproving) the selector-level sort tie-break."
	^ self zzzFixtureTieBreakTargetSelector! !

!McpBridgeTests methodsFor: 'private' stamp: 'claude 20/Sep/2026 10:00:01'!
zzzFixtureSenderNamedWithEarlierAlphabeticalOrder
	"See zzzFixtureSenderNamedWithLaterAlphabeticalOrder's comment. Defined SECOND in the
	file (after the 'Later' one) but alphabetically FIRST by selector name -- if the sort
	has no selector tie-break, this would come back after the 'Later' one (matching
	definition/scan order); if the tie-break works, it comes back first (alphabetical)."
	^ self zzzFixtureTieBreakTargetSelector! !

!McpBridgeTests methodsFor: 'tests' stamp: 'claude 20/Sep/2026 10:00:02'!
testListSendersOfRequestSortsBySelectorWithinSameClassAndSide
	"Given a McpBridgeServer started on a test port with a client connected to it that has already completed a successful handshake"
	| response decoded result |
	McpBridgeServer startOn: 17927.
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: 17927.
	clientSocket waitForConnectionFor: 2.
	self assert: clientSocket isConnected.
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 4}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 4}}', String lfString).

	"When the client then sends a list_senders_of request for a made-up selector sent only by two fixture methods in the same class and side, differing only by selector name"
	clientSocket sendData: '{"op": "list_senders_of", "params": {"selector": "zzzFixtureTieBreakTargetSelector"}}', String lfString.

	"Then the client receives a success response whose result has exactly two entries, both McpBridgeTests instance-side rows, ordered alphabetically by selector as the final tie-break -- the earlier-alphabetical selector first, the later-alphabetical selector second"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	self assert: result size equals: 2.
	self assert: ((result at: 1) at: 'class') equals: 'McpBridgeTests'.
	self assert: ((result at: 1) at: 'side') equals: 'instance'.
	self assert: ((result at: 2) at: 'class') equals: 'McpBridgeTests'.
	self assert: ((result at: 2) at: 'side') equals: 'instance'.
	self assert: ((result at: 1) at: 'selector') equals: 'zzzFixtureSenderNamedWithEarlierAlphabeticalOrder'.
	self assert: ((result at: 2) at: 'selector') equals: 'zzzFixtureSenderNamedWithLaterAlphabeticalOrder'! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
connectOn: aPort
	"Start the server on aPort and complete the handshake from clientSocket"
	McpBridgeServer startOn: aPort.
	self reconnectOn: aPort! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
reconnectOn: aPort
	clientSocket := Socket newTCP.
	clientSocket
		connectTo: (NetNameResolver addressFromString: '127.0.0.1')
		port: aPort.
	clientSocket waitForConnectionFor: 2.
	self exchange: '{"op": "handshake", "params": {"protocol_version": ', McpBridgeConnection protocolVersion printString, '}}'! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
exchange: aRequestLine
	"Send one request line and answer the decoded response"
	clientSocket sendData: aRequestLine; sendData: String lfString.
	^ self receiveResponse! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
receiveResponse
	"Answer the next response line, decoded"
	| received deadline |
	received := ''.
	deadline := Time millisecondClockValue + 5000.
	[ (received includes: Character lf) not and: [ Time millisecondClockValue < deadline ]]
		whileTrue: [ received := received, (clientSocket receiveDataTimeout: 1) ].
	self assert: received last equals: Character lf.
	^ Json readFrom: (ReadStream on: (UnicodeString fromUtf8Bytes: received asByteArray))! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
assert: aResponse isError: aCode message: aMessage
	self deny: (aResponse at: 'ok').
	self assert: ((aResponse at: 'error') at: 'code') equals: aCode.
	self assert: ((aResponse at: 'error') at: 'message') equals: aMessage! !

!McpBridgeTests methodsFor: 'tests - transport' stamp: 'claude 26/Dec/2026 12:00:00'!
testRequestLongerThanOneReadIsAnswered
	"A single receive answers at most 2000 bytes"
	| response |
	self connectOn: 17940.
	response := self exchange: '{"op": "get_platform_name", "params": {"ignored": "', (String new: 10000 withAll: $x), '"}}'.
	self assert: (response at: 'result') equals: Smalltalk platformName! !

!McpBridgeTests methodsFor: 'tests - transport' stamp: 'claude 26/Dec/2026 12:00:00'!
testRequestSentInManyPacketsIsAnswered
	self connectOn: 17941.
	#('{"op": "get_pl' 'atform_name", ' '"params": {}}') do: [ :part |
		clientSocket sendData: part.
		(Delay forMilliseconds: 50) wait ].
	self assert: ((self exchange: '') at: 'result') equals: Smalltalk platformName! !

!McpBridgeTests methodsFor: 'tests - transport' stamp: 'claude 26/Dec/2026 12:00:00'!
testTwoRequestsInOnePacketAreAnsweredInOrder
	| received |
	self connectOn: 17942.
	clientSocket sendData: '{"op": "get_platform_name", "params": {}}', String lfString, '{"op": "get_vm_version", "params": {}}', String lfString.
	(Delay forMilliseconds: 200) wait.
	received := clientSocket receiveDataTimeout: 2.
	self assert: received equals:
		'{"ok": true, "result": "', Smalltalk platformName, '"}', String lfString,
		'{"ok": true, "result": "', Smalltalk vmVersion, '"}', String lfString! !

!McpBridgeTests methodsFor: 'tests - transport' stamp: 'claude 26/Dec/2026 12:00:00'!
testRequestIsDecodedAsUtf8
	"Without decoding, the name received would not be the name of the category"
	self connectOn: 17943.
	SystemOrganization addCategory: 'ZzzFixture Categoría 😀'.
	[
		self assert: ((self exchange: '{"op": "list_classes", "params": {"category": "ZzzFixture Categoría 😀"}}') at: 'ok')
	] ensure: [ SystemOrganization removeCategory: 'ZzzFixture Categoría 😀' ]! !

!McpBridgeTests methodsFor: 'tests - transport' stamp: 'claude 26/Dec/2026 12:00:00'!
testNonAsciiSelectorIsAcceptedAsASelector
	self connectOn: 17944.
	self assert: ((self exchange: '{"op": "list_senders_of", "params": {"selector": "ningúnSelectorAsí"}}') at: 'result') isEmpty! !

!McpBridgeTests methodsFor: 'tests - transport' stamp: 'claude 26/Dec/2026 12:00:00'!
testLineThatIsNotValidUtf8GetsInvalidRequestAndConnectionSurvives
	"Stray, truncated, surrogate, overlong and out of range sequences"
	self connectOn: 17945.
	{ #[16rFF]. #[16rC3]. #[16rED 16rA0 16r80]. #[16rC0 16r80]. #[16rE0 16r80 16r80]. #[16rF0 16r80 16r80 16r80]. #[16rF4 16r90 16r80 16r80] } do: [ :bytes |
		self
			assert: (self exchange: '{"op": "list_classes", "params": {"category": "' asByteArray, bytes, '"}}' asByteArray)
			isError: 'invalid_request'
			message: 'request is not valid UTF-8' ].
	self assert: ((self exchange: '{"op": "get_platform_name", "params": {}}') at: 'ok')! !

!McpBridgeTests methodsFor: 'tests - transport' stamp: 'claude 26/Dec/2026 12:00:00'!
testTruncatedJsonGetsInvalidRequest
	self connectOn: 17946.
	#('{"op": "get_platform_name' '{"op": "a\u12' '{"op"') do: [ :line |
		self
			assert: (self exchange: line)
			isError: 'invalid_request'
			message: 'malformed JSON request' ]! !

!McpBridgeTests methodsFor: 'tests - transport' stamp: 'claude 26/Dec/2026 12:00:00'!
testByteOrderMarkGetsInvalidRequest
	"Cuis string streams skip U+FEFF, so it would be lost silently"
	self connectOn: 17947.
	{ 'a' asByteArray, #[16rEF 16rBB 16rBF]. '\ufeff'. '\uFEFF' } do: [ :bom |
		self
			assert: (self exchange: '{"op": "list_classes", "params": {"category": "' asByteArray, bom asByteArray, '"}}' asByteArray)
			isError: 'invalid_request'
			message: 'request contains U+FEFF (byte order mark), which Cuis cannot keep' ].
	"An escaped backslash followed by the same letters is ordinary text"
	self
		assert: (self exchange: '{"op": "list_classes", "params": {"category": "\\ufeff"}}')
		isError: 'not_found'
		message: 'category not found: ''\ufeff'''! !

!McpBridgeTests methodsFor: 'tests - transport' stamp: 'claude 26/Dec/2026 12:00:00'!
testUnpairedSurrogateEscapeGetsInvalidRequest
	self connectOn: 17948.
	#('\ud83d' '\ud83dx' '\ude00' '\ude00\ud83d' '\ud83d\u0041' '\uD83D\\ude00') do: [ :escape |
		self
			assert: (self exchange: '{"op": "list_classes", "params": {"category": "', escape, '"}}')
			isError: 'invalid_request'
			message: 'request contains an unpaired surrogate, which is not valid Unicode' ].
	self
		assert: (self exchange: '{"op": "list_classes", "params": {"category": "\ud83d\ude00"}}')
		isError: 'not_found'
		message: 'category not found: ''😀'''! !

!McpBridgeTests methodsFor: 'tests - transport' stamp: 'claude 26/Dec/2026 12:00:00'!
testUnfinishedLineOverTheLimitGetsInvalidRequestAndIsClosed
	| response |
	self connectOn: 17949.
	[ clientSocket sendData: (String new: 1024 * 1024 + 1 withAll: $x) ] on: Error do: [ :ex | ex return ].
	response := self receiveResponse.
	self assert: response isError: 'invalid_request' message: 'request line is longer than 1048576 bytes'.
	"Despite its comment, it answers whether the socket is still connected"
	self deny: (clientSocket waitForDisconnectionFor: 3)! !

!McpBridgeTests methodsFor: 'tests - transport' stamp: 'claude 26/Dec/2026 12:00:00'!
testLineAsLongAsTheLimitIsAnswered
	| request |
	self connectOn: 17950.
	request := '{"op": "get_platform_name", "params": {"ignored": ""}}'.
	request := (request copyReplaceAll: '""}}' with: '"', (String new: 1024 * 1024 - request size withAll: $x), '"}}').
	self assert: request size equals: 1024 * 1024.
	self assert: ((self exchange: request) at: 'ok')! !

!McpBridgeTests methodsFor: 'tests - transport' stamp: 'claude 26/Dec/2026 12:00:00'!
testReceivedDataCountsAsActivity
	"A request still arriving must not be cut by the inactivity check"
	McpBridgeServer inactivityTimeoutSeconds: 0.5.
	self connectOn: 17951.
	#('{"op": ' '"get_pl' 'atform_' 'name", ' '"params"' ': {}}') do: [ :part |
		clientSocket sendData: part.
		(Delay forMilliseconds: 200) wait ].
	self assert: ((self exchange: '') at: 'ok')! !

!McpBridgeTests methodsFor: 'tests - transport' stamp: 'claude 26/Dec/2026 12:00:00'!
testRequestIsDescribedForTheLogOnlyWhenVerbose
	"Json cannot render this params object, so describing it would fail"
	| unrenderable request |
	unrenderable := Dictionary new at: 'x' put: Object new; yourself.
	request := Dictionary new at: 'op' put: 'list_classes'; at: 'params' put: unrenderable; yourself.
	(McpBridgeConnection on: nil) logRequest: request.
	McpBridgeServer verbose: true.
	self should: [ (McpBridgeConnection on: nil) logRequest: request ] raise: Error! !

!McpBridgeTests methodsFor: 'tests - transport' stamp: 'claude 26/Dec/2026 12:00:00'!
testLogDescriptionOfARequest
	| request |
	request := Json readFrom: '{"op": "list_classes", "params": {"category": "Kernel"}}' readStream.
	self
		assert: ((McpBridgeConnection on: nil) descriptionForLogOf: request)
		equals: 'request: ''list_classes'' params: {"category": "Kernel"}'! !

!McpBridgeTests methodsFor: 'tests - transport' stamp: 'claude 26/Dec/2026 12:00:00'!
testLogDescriptionOfAWorkspaceRequestHasTheTextSizeButNotTheText
	| connection |
	connection := McpBridgeConnection on: nil.
	self
		assert: (connection descriptionForLogOf: (Json readFrom: '{"op": "write_workspace", "params": {"text": "señal", "mode": "append"}}' readStream))
		equals: 'request: write_workspace, text of 6 bytes'.
	self
		assert: (connection descriptionForLogOf: (Json readFrom: '{"op": "write_workspace", "params": {"text": 5}}' readStream))
		equals: 'request: write_workspace'.
	self
		assert: (connection descriptionForLogOf: (Json readFrom: '{"op": "read_workspace"}' readStream))
		equals: 'request: read_workspace'! !

!McpBridgeTests methodsFor: 'tests - transport' stamp: 'claude 26/Dec/2026 12:00:00'!
testClientGoneBeforeTheReplyEndsTheLoopWithoutADebugger
	| process stub |
	stub := McpBridgeGoneClientSocketStub new.
	process := (McpBridgeConnection on: stub) start; instVarNamed: 'process'.
	(Delay forMilliseconds: 200) wait.
	self assert: process isTerminated! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
closeSharedWorkspace
	self sharedWindow ifNotNil: [ :window | window isInWorld ifTrue: [ self closeWindow: window ]]! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
closeWindow: aSystemWindow
	"Close as the user does, agreeing to lose the text"
	(self editorOf: aSystemWindow) morph hasUnacceptedEdits: false.
	aSystemWindow delete! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
sharedWindow
	^ McpBridgeSharedWorkspace instVarNamed: 'window'! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
sharedModel
	^ self sharedWindow model! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
sharedEditor
	^ self editorOf: self sharedWindow! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
paneOf: aSystemWindow
	^ aSystemWindow layoutMorph submorphs detect: [ :each | each is: #ScrollPane ]! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
editorOf: aSystemWindow
	^ (self paneOf: aSystemWindow) innerTextMorph editor! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
typeAtEnd: aString
	"Edit as the user does"
	self sharedEditor
		selectFrom: self sharedModel actualContents size + 1 to: self sharedModel actualContents size;
		replaceSelectionWith: aString! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
select: aString
	"Select its first occurrence, as the user does"
	| start |
	start := self sharedModel actualContents asPlainString indexOfSubCollection: aString startingAt: 1.
	self sharedEditor selectFrom: start to: start + aString size - 1! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
outcomeOf: aTwoArgBlock
	"Answer the result of a shared workspace operation, or an Array with the code and message of its refusal"
	| outcome |
	aTwoArgBlock
		value: [ :result | outcome := result ]
		value: [ :code :message | outcome := { code. message } ].
	^ outcome! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
readShared
	^ self outcomeOf: [ :answer :refuse | McpBridgeSharedWorkspace readAnswering: answer refusing: refuse ]! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
appendShared: aString
	^ self outcomeOf: [ :answer :refuse | McpBridgeSharedWorkspace append: aString answering: answer refusing: refuse ]! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
replaceSharedWith: aString revision: aRevision
	^ self outcomeOf: [ :answer :refuse |
		McpBridgeSharedWorkspace replaceWith: aString revision: aRevision answering: answer refusing: refuse ]! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
sharedText
	^ self readShared at: 'text'! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
sharedRevision
	^ self readShared at: 'revision'! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
assertStale: anOutcome
	self assert: anOutcome equals: #('stale_revision' 'the shared workspace changed since that revision was read; call read_workspace again')! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
withPreference: aSymbol as: aBoolean do: aBlock
	| previous |
	previous := Preferences at: aSymbol.
	Preferences at: aSymbol put: aBoolean.
	aBlock ensure: [ Preferences at: aSymbol put: previous ]! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
sharedViewState
	"Whatever a read must leave as it was"
	| editor world |
	editor := self sharedEditor.
	world := self sharedWindow world.
	^ {
		self sharedModel actualContents asPlainString asUtf8Bytes.
		self sharedModel undoRedoCommandsPosition.
		editor markIndex. editor pointIndex.
		editor morph hasUnacceptedEdits.
		(self paneOf: self sharedWindow) scrollerOffset.
		world activeHand keyboardFocus.
		world submorphs asArray.
		self sharedWindow morphPosition. self sharedWindow visible }! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testReadWhenNotOpen
	| result |
	result := self readShared.
	self assert: result keys asArray equals: #('open' 'text' 'revision' 'selection').
	self assert: result values asArray equals: #(false nil nil nil).
	self assert: self sharedWindow isNil! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testFirstAppendOpensAWindowWithTheText
	| result read |
	result := self appendShared: '3 + 4'.
	self assert: (result at: 'created').
	self assert: self sharedWindow isInWorld.
	self assert: self sharedWindow visible.
	self assert: self sharedWindow label equals: 'Agent Workspace'.
	read := self readShared.
	self assert: (read at: 'open').
	self assert: (read at: 'text') equals: '3 + 4'.
	self assert: (read at: 'selection') isNil.
	self assert: (read at: 'revision') equals: (result at: 'revision')! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testOpenButEmptyIsNotClosed
	| read |
	self replaceSharedWith: '' revision: nil.
	read := self readShared.
	self assert: (read at: 'open').
	self assert: (read at: 'text') equals: ''.
	self assert: (read at: 'revision') notNil! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testReadIncludesUserEdits
	self appendShared: 'a'.
	self typeAtEnd: 'b'.
	self assert: self sharedText equals: 'ab'! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testReadAnswersTheSelectionWithoutFocus
	self appendShared: 'one two'.
	self sharedWindow world activeHand newKeyboardFocus: nil.
	self select: 'two'.
	self assert: (self readShared at: 'selection') equals: 'two'! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testReadChangesNothing
	| before |
	self appendShared: (String streamContents: [ :s | 200 timesRepeat: [ s nextPutAll: 'x := 1.'; newLine ]]).
	self typeAtEnd: 'more'.
	self select: 'x'.
	(self paneOf: self sharedWindow) scrollBy: 0 @ -100.
	before := self sharedViewState.
	self readShared.
	self assert: self sharedViewState equals: before! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testAppendStartsOnItsOwnLine
	self appendShared: 'a'.
	self appendShared: 'b', String newLineString.
	self appendShared: 'c'.
	self assert: self sharedText equals: 'a', String newLineString, 'b', String newLineString, 'c'! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testAppendToEmptyAddsNoNewline
	self replaceSharedWith: '' revision: nil.
	self appendShared: 'a'.
	self assert: self sharedText equals: 'a'! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testAppendToOpenWorkspaceAnswersNoRevision
	| result |
	self appendShared: 'a'.
	result := self appendShared: 'b'.
	self deny: (result at: 'created').
	self assert: (result includesKey: 'revision').
	self assert: (result at: 'revision') isNil! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testAppendSucceedsAfterUserEdits
	self appendShared: 'a'.
	self typeAtEnd: 'b'.
	self appendShared: 'c'.
	self assert: self sharedText equals: 'ab', String newLineString, 'c'! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testReplaceWithMatchingRevision
	| result |
	self appendShared: 'old text'.
	result := self replaceSharedWith: 'new' revision: self sharedRevision.
	self deny: (result at: 'created').
	self assert: self sharedText equals: 'new'.
	self assert: (result at: 'revision') equals: self sharedRevision! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testReplaceWithEmptyTextKeepsTheWindow
	self appendShared: 'old'.
	self replaceSharedWith: '' revision: self sharedRevision.
	self assert: (self readShared at: 'open').
	self assert: self sharedText equals: ''! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testReplaceWithStaleRevisionChangesNothing
	| revision before |
	self appendShared: 'a'.
	revision := self sharedRevision.
	self typeAtEnd: 'b'.
	before := self sharedViewState.
	self assertStale: (self replaceSharedWith: 'c' revision: revision).
	self assertStale: (self replaceSharedWith: 'c' revision: 'never issued').
	self assertStale: (self replaceSharedWith: 'c' revision: nil).
	self assert: self sharedViewState equals: before! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testReplaceWithoutRevisionIsRefusedOnAnEmptyOpenWorkspace
	self replaceSharedWith: '' revision: nil.
	self assertStale: (self replaceSharedWith: 'c' revision: nil).
	self assert: self sharedText equals: ''! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testReplaceWithoutRevisionOpensTheWindow
	| result |
	result := self replaceSharedWith: 'a' revision: nil.
	self assert: (result at: 'created').
	self assert: (result at: 'revision') equals: self sharedRevision.
	self assert: self sharedText equals: 'a'! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testReplaceWithRevisionWhenNotOpen
	self assertStale: (self replaceSharedWith: 'a' revision: 'any').
	self assert: self sharedWindow isNil! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testRevisionReturnsWhenAnEditIsUndone
	| revision |
	self appendShared: 'a'.
	revision := self sharedRevision.
	self typeAtEnd: 'b'.
	self deny: self sharedRevision = revision.
	self sharedEditor undo.
	self assert: self sharedRevision equals: revision! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testRevisionDependsOnEveryPartOfTheText
	| revisions |
	revisions := Set new.
	self appendShared: 'x'.
	#('' 'a' 'aa' 'ab' 'ba' 'abcdefg' 'abcdefgh' 'abcdefh' 'bbcdefg' 'a ' ' a' 'x_1' 'x:=1') do: [ :each |
		revisions add: ((self replaceSharedWith: each revision: self sharedRevision) at: 'revision') ].
	self assert: revisions size equals: 13! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testRevisionIgnoresWhatIsNotText
	| revision |
	self appendShared: 'x := 1. ', String newLineString, '^ x'.
	revision := self sharedRevision.
	self select: 'x'.
	self assert: self sharedRevision equals: revision.
	(self paneOf: self sharedWindow) scrollBy: 0 @ 5.
	self sharedWindow morphPosition: 10 @ 10.
	self sharedWindow setLabel: 'Renamed'.
	self sharedWindow collapse.
	self assert: self sharedRevision equals: revision! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testRevisionIgnoresStyling
	| revision |
	#(true false) do: [ :asArrow |
		self withPreference: #showAssignmentAsLeftArrow as: asArrow do: [
			self closeSharedWorkspace.
			revision := (self replaceSharedWith: 'x := 1. y _ 2. ^ x' revision: nil) at: 'revision'.
			"The styler did turn the underscore into an arrow"
			self assert: (self sharedModel actualContents asPlainString includes: Character smalltalkLeftArrow).
			self assert: self sharedRevision equals: revision ]]! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testRevisionBelongsToOneWindow
	| revision |
	self appendShared: 'same'.
	revision := self sharedRevision.
	self closeSharedWorkspace.
	self assertStale: (self replaceSharedWith: 'x' revision: revision).
	self appendShared: 'same'.
	self assertStale: (self replaceSharedWith: 'x' revision: revision)! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testTextFormIsTheOneOfSavedFiles
	#(true false) do: [ :asArrow |
		self withPreference: #showAssignmentAsLeftArrow as: asArrow do: [
			self closeSharedWorkspace.
			self appendShared: 'x := 1. y _ 2. ''canción 😀 _ ^ :=''. ^ x'.
			self assert: self sharedText asUtf8Bytes equals: self sharedModel contentsForFileSaving asUtf8Bytes.
			self assert: self sharedText equals: 'x := 1. y := 2. ''canción 😀 _ ^ :=''. ^ x' ]]! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testZeroWidthSpaceOfTheUserIsKept
	| text |
	text := 'a', Character zeroWidthSpace asString, 'b'.
	self appendShared: text.
	self assert: self sharedText asUtf8Bytes equals: text asUtf8Bytes! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testSelectionNextToArrows
	self withPreference: #showAssignmentAsLeftArrow as: true do: [
		self appendShared: 'x := 1. ^ x'.
		"Styling keeps the positions of the text: characters 3 to 4 are the assignment"
		self sharedEditor selectFrom: 3 to: 6.
		self assert: (self readShared at: 'selection') equals: ':= 1'.
		self sharedEditor selectFrom: 1 to: 4.
		self assert: (self readShared at: 'selection') equals: 'x :='.
		self sharedEditor selectFrom: 7 to: 9.
		self assert: (self readShared at: 'selection') equals: '. ^' ]! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testLineEndingsAreStoredAsNewlines
	| lines |
	lines := 'a', String crString, 'b', String crlfString, 'c', String lfString, 'd'.
	self appendShared: lines.
	self assert: self sharedText equals: ('a b c d' copyReplaceAll: ' ' with: String lfString).
	self replaceSharedWith: lines revision: self sharedRevision.
	self assert: self sharedText equals: ('a b c d' copyReplaceAll: ' ' with: String lfString).
	self deny: (self sharedModel actualContents asPlainString includes: Character cr)! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testReadAnswersNewlinesForACarriageReturnOfTheUser
	self appendShared: 'a'.
	self typeAtEnd: String crString, 'b', String crlfString, 'c'.
	self assert: self sharedText equals: 'a', String lfString, 'b', String lfString, 'c'! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testSizeLimitOnWrites
	| before |
	self assert: ((self replaceSharedWith: (String new: 65536 withAll: $ ) revision: nil) at: 'created').
	before := self sharedText.
	self
		assert: (self replaceSharedWith: (String new: 65537 withAll: $ ) revision: self sharedRevision)
		equals: #('text_too_large' 'text is 65537 bytes; the limit is 65536 bytes').
	"The newline that separates an appended text counts too"
	self assert: (self appendShared: 'a') equals: #('text_too_large' 'text is 65538 bytes; the limit is 65536 bytes').
	self assert: self sharedText equals: before! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testSizeLimitIsInUtf8BytesAndOpensNoWindow
	self
		assert: (self appendShared: (UnicodeString new: 32769 withAll: $é))
		equals: #('text_too_large' 'text is 65538 bytes; the limit is 65536 bytes').
	self assert: self sharedWindow isNil.
	self assert: ((self appendShared: (UnicodeString new: 32768 withAll: $é)) at: 'created')! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testReadOfATextEnlargedByTheUser
	self appendShared: 'a'.
	self typeAtEnd: (String new: 65536 withAll: $ ).
	self assert: self readShared equals: #('text_too_large' 'text is 65537 bytes; the limit is 65536 bytes')! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testOnlyOneWindow
	| window |
	self appendShared: 'a'.
	window := self sharedWindow.
	self appendShared: 'b'.
	self replaceSharedWith: 'c' revision: self sharedRevision.
	self assert: self sharedWindow == window.
	self assert: (window world submorphs select: [ :each | (each isKindOf: SystemWindow) and: [ each label = 'Agent Workspace' ]]) size equals: 1! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testIdentityIsNotTheTitle
	| decoy |
	decoy := Workspace new openLabel: 'Agent Workspace'.
	[
		self assert: (self readShared at: 'open') not.
		self appendShared: 'a'.
		self sharedWindow setLabel: 'Renamed'.
		self appendShared: 'b'.
		self assert: self sharedWindow label equals: 'Renamed'.
		self assert: self sharedText equals: 'a', String newLineString, 'b'.
		self assert: decoy model actualContents asPlainString equals: '' ]
			ensure: [ self closeWindow: decoy ]! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testClosedWindowIsForgotten
	| closed |
	self appendShared: 'old'.
	closed := self sharedWindow.
	self closeWindow: closed.
	self deny: (self readShared at: 'open').
	self assert: self sharedWindow isNil.
	self assert: ((self appendShared: 'fresh') at: 'created').
	self deny: self sharedWindow == closed.
	self assert: self sharedText equals: 'fresh'! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testOpeningKeepsTheKeyboardFocus
	| other focus hand |
	other := Workspace new openLabel: 'Other'.
	[
		hand := other world activeHand.
		focus := (self paneOf: other) innerTextMorph.
		hand newKeyboardFocus: focus.
		self appendShared: 'a'.
		self assert: hand keyboardFocus == focus ]
			ensure: [ self closeWindow: other ]! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testLaterWritesDoNotTouchTheWindow
	| other before after |
	self appendShared: 'a'.
	other := Workspace new openLabel: 'Other'.
	[
		other world activeHand newKeyboardFocus: (self paneOf: other) innerTextMorph.
		self sharedWindow collapse.
		before := self sharedViewState last: 4.
		self appendShared: 'b'.
		self replaceSharedWith: 'c' revision: self sharedRevision.
		after := self sharedViewState last: 4.
		self assert: after equals: before ]
			ensure: [ self closeWindow: other ]! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testAppendKeepsSelectionAndScroll
	| editor pane offset |
	self appendShared: (String streamContents: [ :s | 200 timesRepeat: [ s nextPutAll: 'x := 1.'; newLine ]]).
	self sharedWindow world doOneCycleNow.
	pane := self paneOf: self sharedWindow.
	editor := self sharedEditor.
	editor selectFrom: 9 to: 12.
	pane scrollBy: 0 @ -600.
	offset := pane scrollerOffset.
	self assert: offset y > 0.
	self appendShared: 'y := 2'.
	self assert: self sharedEditor == editor.
	self assert: editor markIndex equals: 9.
	self assert: editor pointIndex equals: 13.
	self assert: pane scrollerOffset equals: offset! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testAppendWithTheCursorAtTheEndKeepsItThere
	self appendShared: 'abc'.
	self sharedEditor selectFrom: 4 to: 3.
	self appendShared: 'def'.
	self assert: self sharedEditor markIndex equals: 4.
	self assert: self sharedEditor pointIndex equals: 4! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testReplaceWithAShorterTextKeepsTheCursorInside
	self appendShared: 'abcdef'.
	self sharedEditor selectFrom: 5 to: 6.
	self replaceSharedWith: 'xy' revision: self sharedRevision.
	self assert: self sharedEditor markIndex equals: 3.
	self assert: self sharedEditor pointIndex equals: 3! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testAppendIsOneUndoStep
	self appendShared: 'a'.
	self typeAtEnd: 'b'.
	self appendShared: 'c'.
	self typeAtEnd: 'd'.
	self sharedEditor undo.
	self assert: self sharedText equals: 'ab', String newLineString, 'c'.
	self sharedEditor undo.
	self assert: self sharedText equals: 'ab'.
	self sharedEditor undo.
	self assert: self sharedText equals: 'a'! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testReplaceIsOneUndoStep
	self appendShared: 'a'.
	self typeAtEnd: 'b'.
	self replaceSharedWith: 'new' revision: self sharedRevision.
	self typeAtEnd: 'er'.
	self sharedEditor undo.
	self assert: self sharedText equals: 'new'.
	self sharedEditor undo.
	self assert: self sharedText equals: 'ab'.
	self sharedEditor redo.
	self assert: self sharedText equals: 'new'! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testUndoCannotRemoveTheFirstText
	self appendShared: 'a'.
	self sharedEditor undo.
	self assert: self sharedText equals: 'a'! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testWritesKeepVariablesAndUnsavedEdits
	self appendShared: 'a'.
	(self sharedModel bindingOf: 'v') value: 42.
	self typeAtEnd: 'b'.
	self assert: self sharedEditor morph hasUnacceptedEdits.
	self appendShared: 'c'.
	self replaceSharedWith: 'd' revision: self sharedRevision.
	self assert: (self sharedModel bindingOf: 'v') value equals: 42.
	self assert: self sharedEditor morph hasUnacceptedEdits! !

!McpBridgeTests methodsFor: 'tests - shared workspace' stamp: 'claude 26/Dec/2026 12:00:00'!
testWindowIsDeletedWhenTheFirstTextCannotBeInserted
	| world windows |
	world := UISupervisor ui.
	windows := world submorphs asArray.
	self
		should: [ McpBridgeFailingSharedWorkspace append: 'a' answering: [ :result | ] refusing: [ :code :message | ]]
		raise: Error
		withMessageText: 'insertion failed (simulated)'.
	self assert: world submorphs asArray equals: windows.
	self deny: McpBridgeFailingSharedWorkspace isOpen! !

!McpBridgeRecordingSocketStub commentStamp: 'claude 26/Dec/2026 12:00:00' prior: 0!
I stand in for a real Socket and keep the decoded replies sent through me.!

!McpBridgeRecordingSocketStub methodsFor: 'simulating' stamp: 'claude 26/Dec/2026 12:00:00'!
sendData: aByteArray
	self sent add: (Json readFrom: (UnicodeString fromUtf8Bytes: aByteArray) readStream)! !

!McpBridgeRecordingSocketStub methodsFor: 'accessing' stamp: 'claude 26/Dec/2026 12:00:00'!
sent
	^ sent ifNil: [ sent := OrderedCollection new ]! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
connectWithVisibleUIOn: aPort
	McpBridgeServer treatAsVisibleUI: true.
	self connectOn: aPort! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
requestLineFor: anOp params: aDictionary
	^ Json render: (OrderedDictionary new at: 'op' put: anOp; at: 'params' put: aDictionary; yourself)! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
send: aRequestLine
	clientSocket sendData: aRequestLine asUtf8Bytes; sendData: String lfString! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
waitUntilQueued
	"Wait until the connection has queued its request for the UI process, which is running this test"
	self waitUntil: [ (UISupervisor ui instVarNamed: 'deferredUIMessages') isEmpty not ]! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
waitUntil: aBlock
	| deadline |
	deadline := Time millisecondClockValue + 5000.
	[ aBlock value or: [ Time millisecondClockValue > deadline ]] whileFalse: [ (Delay forMilliseconds: 10) wait ].
	self assert: aBlock value! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
pumpUI
	UISupervisor ui runDeferredUIMessages! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
exchangeWithUI: aRequestLine
	"Like exchange:, letting the UI run what the connection queues"
	self send: aRequestLine.
	self waitUntil: [ self pumpUI. clientSocket dataAvailable ].
	^ self receiveResponse! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
readOverSocket
	^ (self exchangeWithUI: '{"op": "read_workspace", "params": {}}') at: 'result'! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
write: aString
	^ self exchangeWithUI: (self requestLineFor: 'write_workspace' params: (Dictionary new at: 'text' put: aString; yourself))! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
write: aString replacing: aRevision
	^ self exchangeWithUI: (self requestLineFor: 'write_workspace' params: (Dictionary new
		at: 'text' put: aString;
		at: 'mode' put: 'replace';
		at: 'revision' put: aRevision;
		yourself))! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
serveInUI: aTwoArgBlock on: aSocketStub
	"Answer the Process in which a connection waits for the UI to run aTwoArgBlock"
	| process |
	McpBridgeServer treatAsVisibleUI: true.
	process := [ (McpBridgeConnection on: aSocketStub) serveInUI: aTwoArgBlock ] newProcess.
	process priority: Processor highIOPriority; resume.
	self waitUntilQueued.
	^ process! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 26/Dec/2026 12:00:00'!
assertUIBusy: aResponse
	self assert: aResponse isError: 'ui_busy' message: 'the Cuis user interface did not respond within 3 seconds; nothing was done'! !

!McpBridgeTests methodsFor: 'tests - shared workspace operations' stamp: 'claude 26/Dec/2026 12:00:00'!
testReadAndWriteOverTheConnection
	| response read |
	self connectWithVisibleUIOn: 17952.
	read := self readOverSocket.
	self deny: (read at: 'open').
	self assert: (read includesKey: 'text').
	self assert: (read at: 'text') isNil.
	response := self write: 'a'.
	self assert: (response at: 'ok').
	self assert: ((response at: 'result') at: 'created').
	read := self readOverSocket.
	self assert: (read at: 'open').
	self assert: (read at: 'text') equals: 'a'.
	self assert: (read at: 'selection') isNil.
	self assert: (read at: 'revision') equals: ((response at: 'result') at: 'revision').
	response := self write: 'b' replacing: (read at: 'revision').
	self assert: (response at: 'ok').
	self assert: self sharedText equals: 'b'.
	response := self exchangeWithUI: '{"op": "write_workspace", "params": {"text": "c", "mode": "append"}}'.
	self assert: ((response at: 'result') at: 'revision') isNil.
	self assert: self sharedText equals: 'b', String newLineString, 'c'! !

!McpBridgeTests methodsFor: 'tests - shared workspace operations' stamp: 'claude 26/Dec/2026 12:00:00'!
testStaleRevisionOverTheConnection
	self connectWithVisibleUIOn: 17953.
	self write: 'a'.
	self
		assert: (self write: 'b' replacing: 'unknown')
		isError: 'stale_revision'
		message: 'the shared workspace changed since that revision was read; call read_workspace again'.
	self assert: (self readOverSocket at: 'text') equals: 'a'! !

!McpBridgeTests methodsFor: 'tests - shared workspace operations' stamp: 'claude 26/Dec/2026 12:00:00'!
testUserEditBeforeTheReplaceRunsMakesItStale
	| revision |
	self connectWithVisibleUIOn: 17954.
	self write: 'a'.
	revision := self sharedRevision.
	self send: '{"op": "write_workspace", "params": {"text": "b", "mode": "replace", "revision": "', revision, '"}}'.
	self waitUntilQueued.
	self typeAtEnd: ' typed'.
	self pumpUI.
	self assert: ((self receiveResponse at: 'error') at: 'code') equals: 'stale_revision'.
	self assert: self sharedText equals: 'a typed'! !

!McpBridgeTests methodsFor: 'tests - shared workspace operations' stamp: 'claude 26/Dec/2026 12:00:00'!
testCharactersSplitBetweenReadsSurvive
	"With units of 11 bytes, reads of 2000 bytes end inside every kind of character"
	| text |
	self connectWithVisibleUIOn: 17955.
	text := UnicodeString streamContents: [ :s |
		900 timesRepeat: [ s nextPutAll: 'xé€😀', String tab ]].
	self assert: ((self write: text) at: 'ok').
	self assert: (self readOverSocket at: 'text') asUtf8Bytes equals: text asUtf8Bytes! !

!McpBridgeTests methodsFor: 'tests - shared workspace operations' stamp: 'claude 26/Dec/2026 12:00:00'!
testQuotesBackslashesTabsAndLineEndsSurvive
	| text |
	self connectWithVisibleUIOn: 17956.
	text := 'it''s "quoted" \ and \n', String tab, 'tab', String lfString, 'next'.
	self write: text.
	self assert: (self readOverSocket at: 'text') equals: text! !

!McpBridgeTests methodsFor: 'tests - shared workspace operations' stamp: 'claude 26/Dec/2026 12:00:00'!
testLargestTextIsAcceptedWithEveryCharacterEscaped
	| escaped response |
	self connectWithVisibleUIOn: 17957.
	escaped := String streamContents: [ :s | 65536 timesRepeat: [ s nextPutAll: '\u0020' ]].
	response := self exchangeWithUI: '{"op": "write_workspace", "params": {"text": "', escaped, '"}}'.
	self assert: (response at: 'ok').
	self assert: (self readOverSocket at: 'text') size equals: 65536.
	self
		assert: (self write: 'a')
		isError: 'text_too_large'
		message: 'text is 65538 bytes; the limit is 65536 bytes'! !

!McpBridgeTests methodsFor: 'tests - shared workspace operations' stamp: 'claude 26/Dec/2026 12:00:00'!
testInvalidWritesAreRefusedAndOpenNoWindow
	| textMessage revisionMessage modeMessage |
	textMessage := 'missing or invalid text param'.
	revisionMessage := 'invalid revision param: it must be a string'.
	modeMessage := 'invalid mode param: it must be "append" or "replace"'.
	self connectWithVisibleUIOn: 17958.
	{
		'{}' -> textMessage.
		'{"text": 5}' -> textMessage.
		'{"text": null}' -> textMessage.
		'["text"]' -> textMessage.
		'{"text": ""}' -> 'text is empty, so there is nothing to append'.
		'{"text": "a", "mode": "insert"}' -> modeMessage.
		'{"text": "a", "mode": null}' -> modeMessage.
		'{"text": "a", "mode": 1}' -> modeMessage.
		'{"text": "a", "mode": "replace", "revision": null}' -> revisionMessage.
		'{"text": "a", "mode": "replace", "revision": 7}' -> revisionMessage.
		'{"text": "a", "revision": "x"}' -> 'revision is only accepted with mode "replace", since append does not check it'.
		'{"text": "\uD83D"}' -> 'request contains an unpaired surrogate, which is not valid Unicode'
	} do: [ :each |
		self
			assert: (self exchange: '{"op": "write_workspace", "params": ', each key, '}')
			isError: 'invalid_request'
			message: each value ].
	self assert: (self exchange: '{"op": "write_workspace"}') isError: 'invalid_request' message: textMessage.
	self deny: (self readOverSocket at: 'open')! !

!McpBridgeTests methodsFor: 'tests - shared workspace operations' stamp: 'claude 26/Dec/2026 12:00:00'!
testNoVisibleUserInterface
	"The image that runs the tests is headless"
	self connectOn: 17959.
	{ '{"op": "read_workspace", "params": {}}'. '{"op": "write_workspace", "params": {"text": "a"}}' } do: [ :each |
		self assert: (self exchange: each) isError: 'no_ui' message: 'this image has no visible user interface' ].
	self assert: ((self exchange: '{"op": "get_platform_name", "params": {}}') at: 'ok').
	self pumpUI.
	self deny: McpBridgeSharedWorkspace isOpen! !

!McpBridgeTests methodsFor: 'tests - shared workspace operations' stamp: 'claude 26/Dec/2026 12:00:00'!
testBusyUserInterface
	self connectWithVisibleUIOn: 17960.
	self assertUIBusy: (self exchange: '{"op": "write_workspace", "params": {"text": "a"}}').
	self pumpUI.
	self deny: McpBridgeSharedWorkspace isOpen.
	self assertUIBusy: (self exchange: '{"op": "read_workspace", "params": {}}').
	"The connection goes on, and nothing of the earlier write appears"
	self write: 'b'.
	self assert: (self readOverSocket at: 'text') equals: 'b'! !

!McpBridgeTests methodsFor: 'tests - shared workspace operations' stamp: 'claude 26/Dec/2026 12:00:00'!
testWriteWaitingForTheUIIsCancelledIfItsConnectionEnds
	| process applied |
	applied := false.
	process := self serveInUI: [ :answer :refuse | applied := true ] on: McpBridgeRecordingSocketStub new.
	process terminate.
	self pumpUI.
	self deny: applied! !

!McpBridgeTests methodsFor: 'tests - shared workspace operations' stamp: 'claude 26/Dec/2026 12:00:00'!
testOperationAlreadyRunningAfterThreeSecondsIsNotReportedAsBusy
	| stub |
	stub := McpBridgeRecordingSocketStub new.
	self serveInUI: [ :answer :refuse |
		(Delay forMilliseconds: 3300) wait.
		answer value: 'late' ] on: stub.
	self pumpUI.
	self assert: stub sent size equals: 1.
	self assert: (stub sent first at: 'result') equals: 'late'! !

!McpBridgeTests methodsFor: 'tests - shared workspace operations' stamp: 'claude 26/Dec/2026 12:00:00'!
testErrorInTheOperationIsAnInternalError
	| stub |
	stub := McpBridgeRecordingSocketStub new.
	self serveInUI: [ :answer :refuse | self error: 'simulated' ] on: stub.
	self pumpUI.
	self assert: stub sent size equals: 1.
	self assert: stub sent first isError: 'internal_error' message: 'unexpected error handling request: simulated'! !

!McpBridgeTests methodsFor: 'tests - shared workspace operations' stamp: 'claude 26/Dec/2026 12:00:00'!
testReplyIsSentBeforeTheWindowIsRefreshedAndIgnoresItsErrors
	| stub repliesBeforeRefresh |
	stub := McpBridgeRecordingSocketStub new.
	self serveInUI: [ :answer :refuse |
		answer value: 'applied'.
		repliesBeforeRefresh := stub sent size.
		self error: 'simulated' ] on: stub.
	self pumpUI.
	self assert: repliesBeforeRefresh equals: 1.
	self assert: stub sent size equals: 1.
	self assert: (stub sent first at: 'result') equals: 'applied'! !

!McpBridgeTests methodsFor: 'tests - shared workspace operations' stamp: 'claude 26/Dec/2026 12:00:00'!
testWrittenTextIsNeverEvaluated
	| classes globals |
	self connectWithVisibleUIOn: 17961.
	classes := Smalltalk classNames size.
	globals := Smalltalk size.
	{
		'Object subclass: #ZzzWritten instanceVariableNames: '''' classVariableNames: '''' poolDictionaries: '''' category: ''Zzz'''.
		'!!classDefinition: #ZzzWritten category: ''Zzz''!!', String newLineString, 'Object subclass: #ZzzWritten!!'.
		'Smalltalk at: #ZzzGlobal put: 1'.
		'Smalltalk quit' } do: [ :each |
			self assert: ((self write: each) at: 'ok').
			self assert: ((self write: each replacing: self sharedRevision) at: 'ok') ].
	self assert: Smalltalk classNames size equals: classes.
	self assert: Smalltalk size equals: globals.
	self deny: (SystemOrganization categories includes: 'Zzz' asSymbol)! !

!McpBridgeTests methodsFor: 'tests - shared workspace operations' stamp: 'claude 26/Dec/2026 12:00:00'!
testOtherWorkspacesAreNotTouched
	| other response |
	self connectWithVisibleUIOn: 17962.
	other := Workspace new.
	other actualContents: 'private'.
	other := other openLabel: 'Other'.
	[
		response := self exchangeWithUI: '{"op": "write_workspace", "params": {"text": "a", "window": "Other", "title": "Other"}}'.
		self assert: (response at: 'ok').
		response := self exchangeWithUI: '{"op": "read_workspace", "params": {"window": "Other"}}'.
		self assert: ((response at: 'result') at: 'text') equals: 'a'.
		self write: 'b' replacing: self sharedRevision.
		self assert: other isInWorld.
		self assert: other label equals: 'Other'.
		self assert: other model actualContents asPlainString equals: 'private' ]
			ensure: [ self closeWindow: other ]! !

!McpBridgeTests methodsFor: 'tests - shared workspace operations' stamp: 'claude 26/Dec/2026 12:00:00'!
testSharedWorkspaceOutlivesTheServer
	self connectWithVisibleUIOn: 17963.
	self write: 'kept'.
	clientSocket destroy.
	McpBridgeServer stop.
	self connectOn: 17964.
	self assert: (self readOverSocket at: 'text') equals: 'kept'! !

!McpBridgeTests methodsFor: 'tests - shared workspace operations' stamp: 'claude 26/Dec/2026 12:00:00'!
testRepliesWithOnlyLatinCharactersAreUtf8
	"Cuis keeps a text without characters beyond Latin in one byte per character, which is not UTF-8"
	self connectWithVisibleUIOn: 17965.
	self write: 'ñandú'.
	self assert: (self readOverSocket at: 'text') equals: 'ñandú'.
	self
		assert: (self exchangeWithUI: '{"op": "list_classes", "params": {"category": "ZzzCategoría"}}')
		isError: 'not_found'
		message: 'category not found: ''ZzzCategoría'''! !
