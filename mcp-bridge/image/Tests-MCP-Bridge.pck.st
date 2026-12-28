'From Cuis7.8 [latest update: #7959] on 3 September 2026 at 8:55:58 pm'!
'Description '!
!provides: 'Tests-MCP-Bridge' 1 1!
!requires: 'Cuis-Base' 60 5557 nil!
!requires: 'MCP-Bridge' 1 4 nil!
SystemOrganization addCategory: #'Tests-MCP-Bridge'!


!classDefinition: #McpBridgeTests category: #'Tests-MCP-Bridge'!
TestCase subclass: #McpBridgeTests
	instanceVariableNames: 'clientSocket savedLevel testWindows'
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

!classDefinition: #McpBridgeUIStateWithLive category: #'Tests-MCP-Bridge'!
McpBridgeUIState subclass: #McpBridgeUIStateWithLive
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Tests-MCP-Bridge'!
!classDefinition: 'McpBridgeUIStateWithLive class' category: #'Tests-MCP-Bridge'!
McpBridgeUIStateWithLive class
	instanceVariableNames: ''!

!classDefinition: #McpBridgeUITestSubject category: #'Tests-MCP-Bridge'!
Object subclass: #McpBridgeUITestSubject
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Tests-MCP-Bridge'!
!classDefinition: 'McpBridgeUITestSubject class' category: #'Tests-MCP-Bridge'!
McpBridgeUITestSubject class
	instanceVariableNames: ''!

!classDefinition: #McpBridgeUITestSubSubject category: #'Tests-MCP-Bridge'!
McpBridgeUITestSubject subclass: #McpBridgeUITestSubSubject
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Tests-MCP-Bridge'!
!classDefinition: 'McpBridgeUITestSubSubject class' category: #'Tests-MCP-Bridge'!
McpBridgeUITestSubSubject class
	instanceVariableNames: ''!

!classDefinition: #McpBridgeHostileObject category: #'Tests-MCP-Bridge'!
Object subclass: #McpBridgeHostileObject
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Tests-MCP-Bridge'!
!classDefinition: 'McpBridgeHostileObject class' category: #'Tests-MCP-Bridge'!
McpBridgeHostileObject class
	instanceVariableNames: 'armed calls'!

!classDefinition: #McpBridgeFailingModel category: #'Tests-MCP-Bridge'!
Object subclass: #McpBridgeFailingModel
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Tests-MCP-Bridge'!
!classDefinition: 'McpBridgeFailingModel class' category: #'Tests-MCP-Bridge'!
McpBridgeFailingModel class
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
	super setUp.
	savedLevel := McpBridgeUIState chosenLevel.
	testWindows := OrderedCollection new.! !

!McpBridgeTests methodsFor: 'running' stamp: 'jlp 3/Sep/2026 20:55:58'!
tearDown
	clientSocket ifNotNil: [clientSocket destroy].
	McpBridgeServer inactivityTimeoutSeconds: 60.
	McpBridgeServer verbose: false.
	McpBridgeServer treatAsVisibleUI: false.
	McpBridgeServer stop.
	self closeSharedWorkspace.
	self closeTestWindows.
	McpBridgeUIState chooseLevel: savedLevel.
	McpBridgeUIStateWithLive chooseLevel: nil.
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
testProtocolVersionIsFive
	"Given the McpBridgeConnection class"
	| version |

	"When asking for its protocol version"
	version := McpBridgeConnection protocolVersion.

	"Then it is 5, so an older package fails the handshake with protocol_mismatch"
	self assert: version = 5! !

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.

	"Then the client receives the handshake success response line"
	response := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": true, "result": {"protocol_version": 5}}', String lfString.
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
	expectedJson := '{"ok": false, "error": {"code": "protocol_mismatch", "message": "protocol version mismatch: expected 5, got 2"}}', String lfString.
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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": true, "result": {"protocol_version": 5}}', String lfString.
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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	expectedJson := '{"ok": true, "result": {"protocol_version": 5}}', String lfString.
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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).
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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

	"When the client then sends a list_classes request for an existing category"
	clientSocket sendData: '{"op": "list_classes", "params": {"category": "MCP-Bridge"}}', String lfString.

	"Then the client receives a success response whose result is the sorted array of class names in that category"
	response := clientSocket receiveDataTimeout: 2.
	decoded := Json readFrom: (ReadStream on: response).
	self assert: (decoded at: 'ok') equals: true.
	result := decoded at: 'result'.
	self assert: result asArray equals: #('McpBridgeConnection' 'McpBridgeConnectionQueue' 'McpBridgeServer' 'McpBridgeSharedWorkspace' 'McpBridgeUISnapshot' 'McpBridgeUIState')! !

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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
	clientSocket sendData: '{"op": "handshake", "params": {"protocol_version": 5}}', String lfString.
	response := clientSocket receiveDataTimeout: 2.
	self assert: response equals: ('{"ok": true, "result": {"protocol_version": 5}}', String lfString).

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

!McpBridgeUIStateWithLive commentStamp: 'claude 27/Dec/2026 12:00:00' prior: 0!
I am the visibility setting of a later package that adds the level 'live'.!

!McpBridgeUIStateWithLive class methodsFor: 'levels' stamp: 'claude 27/Dec/2026 12:00:00'!
levels
	^ super levels, #('live')! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
closeTestWindows
	testWindows reverseDo: [ :each | self discardTestWindow: each ].
	testWindows := OrderedCollection new! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
discardTestWindow: aSystemWindow
	"Close without asking, and end the process a debugger stopped"
	(aSystemWindow model isKindOf: Debugger) ifTrue: [
		(aSystemWindow model instVarNamed: 'interruptedProcess') ifNotNil: [ :process | process terminate ]].
	aSystemWindow allMorphsDo: [ :each | (each isKindOf: InnerTextMorph) ifTrue: [ each hasUnacceptedEdits: false ]].
	aSystemWindow isInWorld ifTrue: [ aSystemWindow delete ]! !

!McpBridgeTests methodsFor: 'tests - ui state level' stamp: 'claude 27/Dec/2026 12:00:00'!
testLevelsAreOrderedLowestFirst
	self assert: McpBridgeUIState levels asArray equals: #('off' 'layout' 'context' 'text').
	self assert: McpBridgeUIStateWithLive levels asArray equals: #('off' 'layout' 'context' 'text' 'live')! !

!McpBridgeTests methodsFor: 'tests - ui state level' stamp: 'claude 27/Dec/2026 12:00:00'!
testLevelIsTheHighestWhenNeverChosen
	McpBridgeUIState chooseLevel: nil.
	self assert: McpBridgeUIState level equals: 'text'.
	self assert: McpBridgeUIStateWithLive level equals: 'live'! !

!McpBridgeTests methodsFor: 'tests - ui state level' stamp: 'claude 27/Dec/2026 12:00:00'!
testChosenLevelIsKept
	McpBridgeUIState chooseLevel: 'context'.
	self assert: McpBridgeUIState level equals: 'context'.
	McpBridgeUIStateWithLive chooseLevel: 'text'.
	self assert: McpBridgeUIStateWithLive level equals: 'text'! !

!McpBridgeTests methodsFor: 'tests - ui state level' stamp: 'claude 27/Dec/2026 12:00:00'!
testUnknownChosenLevelGivesTheHighest
	"An older package loaded after a newer one does not know its level"
	McpBridgeUIState chooseLevel: 'live'.
	self assert: McpBridgeUIState level equals: 'text'! !

!McpBridgeTests methodsFor: 'tests - ui state level' stamp: 'claude 27/Dec/2026 12:00:00'!
testLevelIncludesTheLevelsBelowIt
	self assert: (McpBridgeUIState level: 'context' includes: 'layout').
	self assert: (McpBridgeUIState level: 'context' includes: 'context').
	self deny: (McpBridgeUIState level: 'context' includes: 'text').
	self deny: (McpBridgeUIState level: 'off' includes: 'layout').
	self assert: (McpBridgeUIStateWithLive level: 'live' includes: 'text')! !

!McpBridgeTests methodsFor: 'tests - ui state level' stamp: 'claude 27/Dec/2026 12:00:00'!
testLevelIsKeptWhenTheServerRestarts
	McpBridgeUIState chooseLevel: 'layout'.
	McpBridgeServer startOn: 17970.
	McpBridgeServer stop.
	self assert: McpBridgeUIState level equals: 'layout'! !

!McpBridgeTests methodsFor: 'tests - ui state level' stamp: 'claude 27/Dec/2026 12:00:00'!
testWorldMenuEntryShowsTheLevel
	| options entry |
	McpBridgeUIState chooseLevel: 'context'.
	options := McpBridgeUIState worldMenuOptions.
	self assert: options size equals: 1.
	entry := options first.
	self assert: (entry at: #label) equals: 'Agent visibility: context'.
	self assert: (entry at: #object) equals: McpBridgeUIState.
	self assert: (entry at: #selector) equals: #offerLevelMenu.
	self deny: (entry includesKey: #submenuOf).
	"After Restore Display, which is item 30 of group 20"
	self assert: (entry at: #itemGroup) equals: 20.
	self assert: (entry at: #itemOrder) > 30.
	self assert: ((Smalltalk allClassesImplementing: #worldMenuOptions) includes: McpBridgeUIState class)! !

!McpBridgeTests methodsFor: 'tests - ui state level' stamp: 'claude 27/Dec/2026 12:00:00'!
testLevelMenuOffersEveryLevelWithTheCurrentOneMarked
	| items |
	McpBridgeUIState chooseLevel: 'context'.
	items := McpBridgeUIState levelMenu items.
	self assert: items size equals: 4.
	items with: McpBridgeUIState levels do: [ :item :level |
		self assert: (item instVarNamed: 'contentString') equals:
			(level = 'context' ifTrue: [ '<on>' ] ifFalse: [ '<off>' ]), (McpBridgeUIState descriptionOf: level).
		self assert: (item instVarNamed: 'target') equals: McpBridgeUIState.
		self assert: (item instVarNamed: 'selector') equals: #chooseLevel:.
		self assert: (item instVarNamed: 'arguments') asArray equals: { level }].
	self assert: ((McpBridgeUIState descriptionOf: 'text') beginsWith: 'text')! !

!McpBridgeTests methodsFor: 'tests - ui state level' stamp: 'claude 27/Dec/2026 12:00:00'!
testChoosingALevelInTheMenuAppliesIt
	| item |
	McpBridgeUIState chooseLevel: nil.
	item := McpBridgeUIState levelMenu items detect: [ :each | (each instVarNamed: 'arguments') first = 'layout' ].
	item invokeWithEvent: nil.
	self assert: McpBridgeUIState level equals: 'layout'! !

!McpBridgeTests methodsFor: 'tests - ui state ids' stamp: 'claude 27/Dec/2026 12:00:00'!
testWindowIdsAreStableAndDistinct
	| a b idA |
	a := Object new.
	b := Object new.
	idA := McpBridgeUIState windowIdFor: a.
	self assert: (idA beginsWith: 'w').
	self assert: (McpBridgeUIState windowIdFor: a) equals: idA.
	self deny: (McpBridgeUIState windowIdFor: b) = idA! !

!McpBridgeTests methodsFor: 'tests - ui state ids' stamp: 'claude 27/Dec/2026 12:00:00'!
testFrameIdsAreDistinctFromWindowIds
	| a frameId |
	a := Object new.
	frameId := McpBridgeUIState frameIdFor: a.
	self assert: (frameId beginsWith: 'f').
	self assert: (McpBridgeUIState frameIdFor: a) equals: frameId.
	self deny: ((McpBridgeUIState windowIdFor: a) allButFirst) = frameId allButFirst! !

!McpBridgeTests methodsFor: 'tests - ui state ids' stamp: 'claude 27/Dec/2026 12:00:00'!
testIdsAreNotReusedAfterTheCounterIsLost
	"As when the package is removed and loaded again"
	| before after |
	before := McpBridgeUIState windowIdFor: Object new.
	McpBridgeUIState instVarNamed: 'lastId' put: nil.
	after := McpBridgeUIState windowIdFor: Object new.
	self assert: after allButFirst asNumber > before allButFirst asNumber! !

!McpBridgeTests methodsFor: 'tests - ui state ids' stamp: 'claude 27/Dec/2026 12:00:00'!
testIdRegistriesDoNotKeepObjectsAlive
	| registry weak |
	weak := WeakArray with: Object new.
	McpBridgeUIState windowIdFor: weak first.
	registry := McpBridgeUIState instVarNamed: 'windowIds'.
	self assert: (registry includesKey: weak first).
	Smalltalk garbageCollect.
	(Delay forMilliseconds: 100) wait.
	Smalltalk garbageCollect.
	self assert: weak first isNil! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
worldWindows
	^ SystemWindow windowsIn: UISupervisor ui satisfying: [ :each | true ]! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
openTestWindow: aBlock
	"Answer the window aBlock opens, which tearDown closes"
	| before window |
	before := self worldWindows.
	aBlock value.
	window := self worldWindows detect: [ :each | (before includes: each) not ].
	testWindows add: window.
	^ window! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
openWorkspace: aString
	^ self openTestWindow: [ Workspace new contents: aString; openLabel: 'Test workspace' ]! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
snapshotAt: aLevel
	^ self outcomeOf: [ :answer :refuse |
		McpBridgeUISnapshot takeAt: aLevel in: UISupervisor ui answering: answer refusing: refuse ]! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
entryFor: aWindow in: aSnapshot
	| id |
	id := McpBridgeUIState windowIdFor: aWindow.
	^ (aSnapshot at: 'windows') detect: [ :each | (each at: 'id') = id ] ifNone: [ nil ]! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
entryFor: aWindow at: aLevel
	^ self entryFor: aWindow in: (self snapshotAt: aLevel)! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
idsInSnapshotOf: someWindows at: aLevel
	"The ids of someWindows, in the order the snapshot lists them"
	| ids |
	ids := someWindows collect: [ :each | McpBridgeUIState windowIdFor: each ].
	^ (((self snapshotAt: aLevel) at: 'windows') collect: [ :each | each at: 'id' ]) select: [ :each | ids includes: each ]! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
focus: aMorph
	UISupervisor ui activeHand newKeyboardFocus: aMorph! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
focusedPaneAfterFocusing: aMorph
	| focus |
	self focus: aMorph.
	focus := (self snapshotAt: 'layout') at: 'focus'.
	self assert: (focus at: 'window') equals: (McpBridgeUIState windowIdFor: aMorph owningWindow).
	^ focus at: 'pane'! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
listOf: aWindow getting: aSelector
	^ (self allMorphsOf: aWindow) detect: [ :each |
		((each isKindOf: PluggableListMorph) or: [ each isKindOf: HierarchicalListMorph ]) and: [
			(each instVarNamed: 'getListSelector') = aSelector ]]! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
textPanesOf: aWindow
	^ (self allMorphsOf: aWindow) select: [ :each | each isKindOf: TextModelMorph ]! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testLayoutSnapshotHasOnlyLayoutFields
	| snapshot entry window |
	window := self openWorkspace: 'a'.
	snapshot := self snapshotAt: 'layout'.
	self assert: snapshot keys asArray equals: #('level' 'levels' 'windows' 'active_window' 'focus').
	self assert: (snapshot at: 'level') equals: 'layout'.
	self assert: (snapshot at: 'levels') asArray equals: McpBridgeUIState levels asArray.
	entry := self entryFor: window in: snapshot.
	self assert: entry keys asArray equals: #('id' 'title' 'kind' 'window_class' 'collapsed' 'agent_workspace')! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testWindowsAreListedFrontToBack
	| first second |
	first := self openWorkspace: 'a'.
	second := self openWorkspace: 'b'.
	self assert: (self idsInSnapshotOf: { first. second } at: 'layout') asArray
		equals: { McpBridgeUIState windowIdFor: second. McpBridgeUIState windowIdFor: first }.
	first activate.
	self assert: (self idsInSnapshotOf: { first. second } at: 'layout') asArray
		equals: { McpBridgeUIState windowIdFor: first. McpBridgeUIState windowIdFor: second }! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testCollapsedWindowsKeepTheirPlace
	| first second third |
	first := self openWorkspace: 'a'.
	second := self openWorkspace: 'b'.
	third := self openWorkspace: 'c'.
	second collapse.
	self assert: (self idsInSnapshotOf: { first. second. third } at: 'layout') asArray
		equals: ({ third. second. first } collect: [ :each | McpBridgeUIState windowIdFor: each ]).
	self assert: ((self entryFor: second at: 'layout') at: 'collapsed').
	self deny: ((self entryFor: first at: 'layout') at: 'collapsed')! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testMorphsThatAreNotWindowsAreNotListed
	| box menu count |
	count := ((self snapshotAt: 'layout') at: 'windows') size.
	box := BoxMorph new.
	menu := MenuMorph entitled: 'A menu'.
	[
		UISupervisor ui addMorphFront: box; addMorphFront: menu.
		self assert: ((self snapshotAt: 'layout') at: 'windows') size equals: count
	] ensure: [ box delete. menu delete ]! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testAWorldWithoutWindowsGivesNoWindows
	| snapshot |
	snapshot := self outcomeOf: [ :answer :refuse |
		McpBridgeUISnapshot takeAt: 'layout' in: WorldMorph new answering: answer refusing: refuse ].
	self assert: (snapshot at: 'windows') isEmpty.
	self assert: (snapshot at: 'active_window') isNil.
	self assert: (snapshot at: 'focus') isNil! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testWindowTitleIdAndClass
	| window entry |
	window := self openWorkspace: 'a'.
	window setLabel: 'OrderedCollection>>add: is failing'.
	entry := self entryFor: window at: 'layout'.
	self assert: (entry at: 'title') equals: 'OrderedCollection>>add: is failing'.
	self assert: (entry at: 'window_class') equals: 'WorkspaceWindow'.
	self assert: ((entry at: 'id') beginsWith: 'w')! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testWindowIdsAreStableAndNewForAReopenedWindow
	| window id |
	window := self openWorkspace: 'a'.
	id := (self entryFor: window at: 'layout') at: 'id'.
	self assert: ((self entryFor: window at: 'layout') at: 'id') equals: id.
	window collapse.
	self assert: ((self entryFor: window at: 'layout') at: 'id') equals: id.
	self discardTestWindow: window.
	window := self openWorkspace: 'a'.
	self deny: ((self entryFor: window at: 'layout') at: 'id') = id! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testKindsOfWindows
	| kindAndClass |
	kindAndClass := [ :aBlock | | entry |
		entry := self entryFor: (self openTestWindow: aBlock) at: 'layout'.
		{ entry at: 'kind'. entry at: 'window_class' } ].
	self assert: (kindAndClass value: [ BrowserWindow fullOnClass: OrderedCollection selector: #add: ]) equals: #('Browser' 'BrowserWindow').
	self assert: (kindAndClass value: [ HierarchyBrowserWindow onClass: OrderedCollection selector: #add: ]) equals: #('Browser' 'HierarchyBrowserWindow').
	self assert: (kindAndClass value: [ MethodSetWindow openMessageList: (Smalltalk allImplementorsOf: #add:) label: 'Implementors of add:' ]) equals: #('Browser' 'MethodSetWindow').
	self assert: (kindAndClass value: [ ProtocolBrowserWindow openFullProtocolForClass: Point ]) equals: #('Browser' 'ProtocolBrowserWindow').
	self assert: (kindAndClass value: [ MessageNamesWindow open: MessageNames new label: 'Message names' ]) equals: #('Browser' 'MessageNamesWindow').
	self assert: (kindAndClass value: [ CodeFileBrowserWindow new openInWorld ]) equals: #('Other' 'CodeFileBrowserWindow').
	self assert: (kindAndClass value: [ Inspector openOn: 3 @ 4 ]) equals: #('Inspector' 'InspectorWindow').
	self assert: (kindAndClass value: [ Workspace new openLabel: 'A workspace' ]) equals: #('Workspace' 'WorkspaceWindow').
	self assert: (kindAndClass value: [ SystemWindow new openInWorld ]) equals: #('Other' 'SystemWindow').
	self assert: (kindAndClass value: [ Debugger openDebugging: [ 3 + 4 ] label: 'A debugger' ]) equals: #('Debugger' 'DebuggerWindow').
	self assert: (kindAndClass value: [ self openNotifier ]) equals: #('Debugger' 'PreDebugWindow')! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testTranscriptWindowKind
	| window entry |
	window := self worldWindows detect: [ :each | each isKindOf: TranscriptWindow ] ifNone: [
		self openTestWindow: [ Transcript open ]].
	entry := self entryFor: window at: 'layout'.
	self assert: (entry at: 'kind') equals: 'Transcript'.
	self assert: (entry at: 'window_class') equals: 'TranscriptWindow'! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testDebuggerWindowsTellNotifiers
	| full notifier |
	full := self openTestWindow: [ Debugger openDebugging: [ 3 + 4 ] label: 'A debugger' ].
	notifier := self openTestWindow: [ self openNotifier ].
	self deny: ((self entryFor: full at: 'layout') at: 'notifier').
	self assert: ((self entryFor: notifier at: 'layout') at: 'notifier').
	self assert: (self entryFor: full at: 'layout') keys asArray equals: #('id' 'title' 'kind' 'window_class' 'collapsed' 'notifier')! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testOnlyTheSharedWorkspaceIsTheAgentWorkspace
	| other |
	other := self openWorkspace: 'a'.
	self appendShared: 'b'.
	self deny: ((self entryFor: other at: 'layout') at: 'agent_workspace').
	self assert: ((self entryFor: self sharedWindow at: 'layout') at: 'agent_workspace').
	self assert: ((self entryFor: self sharedWindow at: 'layout') at: 'kind') equals: 'Workspace'! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testOtherKindsHaveNoKindFields
	| entry |
	entry := self entryFor: (self openTestWindow: [ Inspector openOn: 3 @ 4 ]) at: 'layout'.
	self assert: entry keys asArray equals: #('id' 'title' 'kind' 'window_class' 'collapsed')! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testActiveWindowIsTheTopWindow
	| first second |
	first := self openWorkspace: 'a'.
	second := self openWorkspace: 'b'.
	first activate.
	self assert: ((self snapshotAt: 'layout') at: 'active_window') equals: (McpBridgeUIState windowIdFor: first).
	second activate.
	self assert: ((self snapshotAt: 'layout') at: 'active_window') equals: (McpBridgeUIState windowIdFor: second)! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testNoFocusOutsideAWindow
	self openWorkspace: 'a'.
	self focus: UISupervisor ui.
	self assert: ((self snapshotAt: 'layout') at: 'focus') isNil.
	self focus: nil.
	self assert: ((self snapshotAt: 'layout') at: 'focus') isNil! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testFocusInAWorkspace
	| window |
	window := self openWorkspace: 'a'.
	self assert: (self focusedPaneAfterFocusing: (self paneOf: window) innerTextMorph) equals: 'text'! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testFocusedPanesOfABrowser
	| window |
	window := self openTestWindow: [ BrowserWindow fullOnClass: OrderedCollection selector: #add: ].
	self assert: (self focusedPaneAfterFocusing: (self listOf: window getting: #systemCategoryRoots)) equals: 'categories'.
	self assert: (self focusedPaneAfterFocusing: (self listOf: window getting: #classItems)) equals: 'classes'.
	self assert: (self focusedPaneAfterFocusing: (self listOf: window getting: #messageCategoryList)) equals: 'protocols'.
	self assert: (self focusedPaneAfterFocusing: (self listOf: window getting: #messageList)) equals: 'methods'.
	self assert: (self focusedPaneAfterFocusing: (window instVarNamed: 'codePane') innerTextMorph) equals: 'code'.
	"The annotation and comment panes have no name"
	self assert: (self focusedPaneAfterFocusing: ((self textPanesOf: window) detect: [ :each | each ~~ (window instVarNamed: 'codePane') ]) innerTextMorph) isNil! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testFocusedPanesOfAMethodList
	| window |
	window := self openTestWindow: [ MethodSetWindow openMessageList: (Smalltalk allImplementorsOf: #add:) label: 'Implementors of add:' ].
	self assert: (self focusedPaneAfterFocusing: (self listOf: window getting: #messageList)) equals: 'methods'.
	self assert: (self focusedPaneAfterFocusing: (window instVarNamed: 'codePane') innerTextMorph) equals: 'code'! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testFocusedPanesOfADebugger
	| window |
	window := self openTestWindow: [ Debugger openDebugging: [ 3 + 4 ] label: 'A debugger' ].
	#(#stackList 'stack' #codePane 'code' #receiverInspector 'receiver_fields' #receiverInspectorText 'receiver_value'
		#contextVariableInspector 'context_fields' #contextVariableInspectorText 'context_value') pairsDo: [ :variable :name | | pane |
		pane := window instVarNamed: variable.
		(pane isKindOf: TextModelMorph) ifTrue: [ pane := pane innerTextMorph ].
		self assert: (self focusedPaneAfterFocusing: pane) equals: name ]! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testFocusedPaneOfANotifier
	| window |
	window := self openTestWindow: [ self openNotifier ].
	self assert: (self focusedPaneAfterFocusing: (self listOf: window getting: #contextStackList)) equals: 'stack'! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testFocusedPanesOfAnInspector
	| window texts |
	window := self openTestWindow: [ Inspector openOn: 3 @ 4 ].
	texts := self textPanesOf: window.
	self assert: (self focusedPaneAfterFocusing: (self listOf: window getting: #fieldList)) equals: 'fields'.
	self assert: (self focusedPaneAfterFocusing: (texts detect: [ :each | (each model instVarNamed: 'textGetter') = #acceptedContents ]) innerTextMorph) equals: 'value'.
	self assert: (self focusedPaneAfterFocusing: (texts detect: [ :each | (each model instVarNamed: 'textGetter') isNil ]) innerTextMorph) equals: 'code'! !

!McpBridgeTests methodsFor: 'tests - ui state layout' stamp: 'claude 27/Dec/2026 12:00:00'!
testFocusedPanesOfAnOtherWindowAreNumberedInReadingOrder
	| window top bottom list |
	window := self openTestWindow: [ self openOtherWindow ].
	top := (self textPanesOf: window) detect: [ :each | each model actualContents asString = 'top' ].
	bottom := (self textPanesOf: window) detect: [ :each | each model actualContents asString = 'bottom' ].
	list := (self allMorphsOf: window) detect: [ :each | each isKindOf: PluggableListMorph ].
	self assert: (self focusedPaneAfterFocusing: top innerTextMorph) equals: 'text'.
	self assert: (self focusedPaneAfterFocusing: bottom innerTextMorph) equals: 'text2'.
	self assert: (self focusedPaneAfterFocusing: list) isNil! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
openNotifier
	^ PreDebugWindow open: (Debugger newDebugging: [ 3 + 4 ]) label: 'A notifier' message: nil! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
openOtherWindow
	"A window of no known kind: a list, then two text panes, the second below the first"
	| window |
	window := SystemWindow new.
	window setLabel: 'Other window'.
	window layoutMorph
		addMorph: (PluggableListMorph withModel: (Inspector inspect: 3 @ 4) listGetter: #fieldList indexGetter: #selectionIndex indexSetter: #toggleIndex:) proportionalHeight: 0.2;
		addMorph: (TextModelMorph withText: 'top') proportionalHeight: 0.4;
		addMorph: (TextModelMorph withText: 'bottom') proportionalHeight: 0.4.
	window openInWorld.
	window morphExtent: 400 @ 400.
	window allMorphsDo: [ :each | each layoutSubmorphsIfNeeded ].
	^ window! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
allMorphsOf: aMorph
	| all |
	all := OrderedCollection new.
	aMorph allMorphsDo: [ :each | all add: each ].
	^ all! !

!McpBridgeUITestSubject commentStamp: 'claude 27/Dec/2026 12:00:00' prior: 0!
My methods leave frames on the stack of a process that suspends itself, for a debugger to show.!

!McpBridgeUITestSubject methodsFor: 'suspending' stamp: 'claude 27/Dec/2026 12:00:00'!
suspendAfter: aNumber
	aNumber = 0 ifTrue: [
		Processor activeProcess suspend.
		^ 0 ].
	^ (self suspendAfter: aNumber - 1) + 1! !

!McpBridgeUITestSubject methodsFor: 'suspending' stamp: 'claude 27/Dec/2026 12:00:00'!
suspendInBlock
	#(1) do: [ :each | self suspendAfter: 0 ]! !

!McpBridgeUITestSubject class methodsFor: 'suspending' stamp: 'claude 27/Dec/2026 12:00:00'!
suspendAfter: aNumber
	^ (self new suspendAfter: aNumber) + 0! !

!McpBridgeHostileObject commentStamp: 'claude 27/Dec/2026 12:00:00' prior: 0!
Once armed, I fail and count every printOn:, class, name and size sent to me or to my class, as user code that must never run during a snapshot. Unarmed, I behave as usual.!

!McpBridgeHostileObject class methodsFor: 'arming' stamp: 'claude 27/Dec/2026 12:00:00'!
strike
	armed == true ifFalse: [ ^ self ].
	calls := (calls ifNil: [ 0 ]) + 1.
	self error: 'user code ran'! !

!McpBridgeHostileObject class methodsFor: 'arming' stamp: 'claude 27/Dec/2026 12:00:00'!
armedDuring: aBlock
	"Answer how many times user code ran"
	calls := 0.
	armed := true.
	aBlock ensure: [ armed := false ].
	^ calls! !

!McpBridgeHostileObject methodsFor: 'hostile' stamp: 'claude 27/Dec/2026 12:00:00'!
printOn: aStream
	self class strike.
	super printOn: aStream! !

!McpBridgeHostileObject methodsFor: 'hostile' stamp: 'claude 27/Dec/2026 12:00:00'!
class
	McpBridgeHostileObject strike.
	^ super class! !

!McpBridgeHostileObject methodsFor: 'hostile' stamp: 'claude 27/Dec/2026 12:00:00'!
name
	McpBridgeHostileObject strike.
	^ 'a hostile object'! !

!McpBridgeHostileObject methodsFor: 'hostile' stamp: 'claude 27/Dec/2026 12:00:00'!
size
	McpBridgeHostileObject strike.
	^ super size! !

!McpBridgeHostileObject methodsFor: 'suspending' stamp: 'claude 27/Dec/2026 12:00:00'!
suspendHere
	Processor activeProcess suspend! !

!McpBridgeHostileObject class methodsFor: 'hostile' stamp: 'claude 27/Dec/2026 12:00:00'!
name
	self strike.
	^ super name! !

!McpBridgeHostileObject class methodsFor: 'hostile' stamp: 'claude 27/Dec/2026 12:00:00'!
printOn: aStream
	self strike.
	super printOn: aStream! !

!McpBridgeFailingModel commentStamp: 'claude 27/Dec/2026 12:00:00' prior: 0!
I stand in for the model of a tool window and fail at whatever I am asked.!

!McpBridgeFailingModel methodsFor: 'failing' stamp: 'claude 27/Dec/2026 12:00:00'!
doesNotUnderstand: aMessage
	^ self error: 'this model cannot be read (simulated)'! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
debuggerOn: aBlock label: aString
	"Open a debugger on a process that runs aBlock until it suspends itself"
	| process |
	process := aBlock newProcess.
	process priority: Processor activePriority + 1.
	process resume.
	^ self openTestWindow: [
		Debugger new
			process: process context: process suspendedContext;
			openFullMorphicLabel: aString ]! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
framesOf: aWindow
	^ (self entryFor: aWindow at: 'context') at: 'frames'! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
text: aString
	^ OrderedDictionary new
		at: 'text' put: aString;
		at: 'truncated' put: false;
		at: 'size' put: aString asUtf8Bytes size;
		yourself! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testContextSnapshotAddsTheSelection
	| snapshot window |
	window := self openWorkspace: 'a'.
	snapshot := self snapshotAt: 'context'.
	self assert: snapshot keys asArray equals: #('level' 'levels' 'windows' 'active_window' 'focus' 'selection' 'selection_from' 'truncated').
	self deny: (snapshot at: 'truncated').
	"A workspace has no context fields of its own, only its panes"
	self assert: (self entryFor: window in: snapshot) keys asArray equals: #('id' 'title' 'kind' 'window_class' 'collapsed' 'agent_workspace' 'panes')! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testSelectionInTheFocusedPane
	| window |
	window := self openWorkspace: 'hello world'.
	self focus: (self paneOf: window) innerTextMorph.
	(self editorOf: window) selectFrom: 7 to: 11.
	self assert: ((self snapshotAt: 'context') at: 'selection') equals: (self text: 'world').
	self assert: ((self snapshotAt: 'layout') includesKey: 'selection') not! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testNoSelectionForACursor
	| window |
	window := self openWorkspace: 'hello world'.
	self focus: (self paneOf: window) innerTextMorph.
	(self editorOf: window) selectFrom: 7 to: 6.
	self assert: ((self snapshotAt: 'context') at: 'selection') isNil! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testNoSelectionOutsideTheFocusedTextPane
	"With a focus, no other pane gives the top-level selection"
	| window inspector valuePane |
	window := self openWorkspace: 'hello world'.
	(self editorOf: window) selectFrom: 7 to: 11.
	inspector := self openTestWindow: [ Inspector openOn: 3 @ 4 ].
	inspector model toggleIndex: 1.
	self focus: (self listOf: inspector getting: #fieldList).
	self assert: ((self snapshotAt: 'context') at: 'selection') isNil.
	valuePane := (self textPanesOf: inspector) detect: [ :each | (each model instVarNamed: 'textGetter') = #acceptedContents ].
	self focus: valuePane innerTextMorph.
	valuePane innerTextMorph editor selectAll.
	self assert: valuePane innerTextMorph editor hasSelection.
	self assert: ((self snapshotAt: 'context') at: 'selection') isNil! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testSelectionKeptAfterTheFocusLeaves
	"With focusFollowsMouse, the hand releases the focus when the pointer leaves the pane, and the editor keeps its selection"
	| window inner snapshot |
	window := self openWorkspace: 'hello world'.
	window activate.
	inner := (self paneOf: window) innerTextMorph.
	self focus: inner.
	(self editorOf: window) selectFrom: 7 to: 11.
	UISupervisor ui activeHand releaseKeyboardFocusIf: inner.
	snapshot := self snapshotAt: 'context'.
	self assert: (snapshot at: 'focus') isNil.
	self assert: (snapshot at: 'selection') equals: (self text: 'world')! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testSelectionFromNamesTheFocusedPane
	| window snapshot |
	window := self openWorkspace: 'hello world'.
	self focus: (self paneOf: window) innerTextMorph.
	(self editorOf: window) selectFrom: 7 to: 11.
	snapshot := self snapshotAt: 'context'.
	self assert: (self selectionFromOf: snapshot) equals: { McpBridgeUIState windowIdFor: window. 'text' }.
	(self editorOf: window) selectFrom: 7 to: 6.
	self assert: ((self snapshotAt: 'context') at: 'selection_from') isNil.
	self assert: ((self snapshotAt: 'layout') includesKey: 'selection_from') not! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testEveryTextPaneReportsItsSelection
	| window panes |
	window := self openTestWindow: [ self openOtherWindow ].
	self select: 'ott' in: ((self textPanesOf: window) detect: [ :each | each model actualContents asString = 'bottom' ]).
	self focus: nil.
	self assert: ((self entryFor: window at: 'context') at: 'panes') equals: { self pane: 'text' selection: nil. self pane: 'text2' selection: 'ott' }.
	"Also at text, next to the pane's text"
	panes := self panesOf: window.
	self assert: (panes second at: 'selection') equals: (self text: 'ott').
	self assert: (panes second at: 'text') equals: 'bottom'! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testPaneSelectionsDoNotNeedTheFocus
	| first second |
	first := self openWorkspace: 'hello world'.
	second := self openWorkspace: 'another text'.
	(self editorOf: first) selectFrom: 1 to: 5.
	self focus: (self paneOf: second) innerTextMorph.
	(self editorOf: second) selectFrom: 1 to: 7.
	self assert: ((self entryFor: first at: 'context') at: 'panes') equals: { self pane: 'text' selection: 'hello' }.
	self assert: ((self entryFor: second at: 'context') at: 'panes') equals: { self pane: 'text' selection: 'another' }! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testWithoutFocusTheSelectionComesFromTheActiveWindow
	| first second snapshot |
	first := self openWorkspace: 'hello world'.
	second := self openWorkspace: 'another text'.
	(self editorOf: first) selectFrom: 1 to: 5.
	(self editorOf: second) selectFrom: 1 to: 7.
	second activate.
	self focus: nil.
	snapshot := self snapshotAt: 'context'.
	self assert: (snapshot at: 'selection') equals: (self text: 'another').
	self assert: (self selectionFromOf: snapshot) equals: { McpBridgeUIState windowIdFor: second. 'text' }.
	first activate.
	self focus: nil.
	snapshot := self snapshotAt: 'context'.
	self assert: (snapshot at: 'selection') equals: (self text: 'hello').
	self assert: (self selectionFromOf: snapshot) equals: { McpBridgeUIState windowIdFor: first. 'text' }.
	"Only the active window: another window's selection is not used"
	(self editorOf: first) selectFrom: 1 to: 0.
	snapshot := self snapshotAt: 'context'.
	self assert: (snapshot at: 'selection') isNil.
	self assert: (snapshot at: 'selection_from') isNil! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testWithoutFocusTheFirstPaneWithASelectionIsTaken
	| window snapshot |
	window := self openTestWindow: [ self openOtherWindow ].
	self select: 'ott' in: ((self textPanesOf: window) detect: [ :each | each model actualContents asString = 'bottom' ]).
	window activate.
	self focus: nil.
	snapshot := self snapshotAt: 'context'.
	self assert: (snapshot at: 'selection') equals: (self text: 'ott').
	self assert: (self selectionFromOf: snapshot) equals: { McpBridgeUIState windowIdFor: window. 'text2' }.
	"In reading order, the pane above comes first"
	self select: 'op' in: ((self textPanesOf: window) detect: [ :each | each model actualContents asString = 'top' ]).
	snapshot := self snapshotAt: 'context'.
	self assert: (snapshot at: 'selection') equals: (self text: 'op').
	self assert: (self selectionFromOf: snapshot) equals: { McpBridgeUIState windowIdFor: window. 'text' }! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testValuePanesGiveNoSelectionWithoutFocus
	| inspector valuePane snapshot |
	inspector := self openTestWindow: [ Inspector openOn: 3 @ 4 ].
	inspector model toggleIndex: 1.
	valuePane := (self textPanesOf: inspector) detect: [ :each | (each model instVarNamed: 'textGetter') = #acceptedContents ].
	valuePane innerTextMorph editor selectAll.
	self assert: valuePane innerTextMorph editor hasSelection.
	inspector activate.
	self focus: nil.
	snapshot := self snapshotAt: 'context'.
	self assert: (snapshot at: 'selection') isNil.
	self assert: ((self entryFor: inspector in: snapshot) at: 'panes') equals: { self pane: 'code' selection: nil }! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testBrowserContext
	| entry |
	entry := self entryFor: (self openTestWindow: [ BrowserWindow fullOnClass: OrderedCollection selector: #add: ]) at: 'context'.
	self assert: entry keys asArray equals: #('id' 'title' 'kind' 'window_class' 'collapsed' 'category' 'class' 'side' 'protocol' 'selector' 'unaccepted_edits' 'panes').
	self assert: (entry at: 'category') equals: 'Collections-Sequenceable'.
	self assert: (entry at: 'class') equals: 'OrderedCollection'.
	self assert: (entry at: 'side') equals: 'instance'.
	self assert: (entry at: 'protocol') equals: 'adding'.
	self assert: (entry at: 'selector') equals: 'add:'.
	self deny: (entry at: 'unaccepted_edits')! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testBrowserContextOnTheClassSide
	| entry |
	entry := self entryFor: (self openTestWindow: [ BrowserWindow fullOnClass: Point class selector: #x:y: ]) at: 'context'.
	self assert: (entry at: 'class') equals: 'Point'.
	self assert: (entry at: 'side') equals: 'class'.
	self assert: (entry at: 'selector') equals: 'x:y:'! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testBrowserWithNothingSelected
	| entry |
	entry := self entryFor: (self openTestWindow: [ BrowserWindow open: Browser new label: 'System Browser' ]) at: 'context'.
	#('category' 'class' 'side' 'protocol' 'selector') do: [ :each |
		self assert: (entry includesKey: each).
		self assert: (entry at: each) isNil ]! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testMethodListContext
	| window entry |
	window := self openTestWindow: [
		MethodSetWindow openMessageList: { MethodReference class: Point class selector: #x:y: } label: 'A method list' ].
	window model messageListIndex: 1.
	entry := self entryFor: window at: 'context'.
	self assert: (entry at: 'kind') equals: 'Browser'.
	self assert: (entry at: 'category') isNil.
	self assert: (entry at: 'class') equals: 'Point'.
	self assert: (entry at: 'side') equals: 'class'.
	self assert: (entry at: 'protocol') isNil.
	self assert: (entry at: 'selector') equals: 'x:y:'! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testUnacceptedEditsOfABrowser
	| window |
	window := self openTestWindow: [ BrowserWindow fullOnClass: OrderedCollection selector: #add: ].
	(window instVarNamed: 'codePane') innerTextMorph hasUnacceptedEdits: true.
	self assert: ((self entryFor: window at: 'context') at: 'unaccepted_edits')! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testBrowserNamesAClassRemovedSinceAndTheSourceIsNotFound
	| class window entry stub |
	class := Object subclass: #McpBridgeDoomedClass instanceVariableNames: '' classVariableNames: '' poolDictionaries: '' category: 'Tests-MCP-Bridge-Doomed'.
	[
		class compile: 'doomed ^ 1' classified: 'testing'.
		window := self openTestWindow: [ BrowserWindow fullOnClass: class selector: #doomed ].
		class removeFromSystem.
		entry := self entryFor: window at: 'context'.
		self assert: (entry at: 'class') equals: 'McpBridgeDoomedClass'.
		self assert: (entry at: 'selector') equals: 'doomed'.
		stub := McpBridgeRecordingSocketStub new.
		(McpBridgeConnection on: stub) handleGetMethodSource: (Dictionary new
			at: 'params' put: (Dictionary new
				at: 'class' put: (entry at: 'class');
				at: 'side' put: (entry at: 'side');
				at: 'selector' put: (entry at: 'selector');
				yourself);
			yourself).
		self assert: ((stub sent first at: 'error') at: 'code') equals: 'not_found'
	] ensure: [
		(Smalltalk includesKey: #McpBridgeDoomedClass) ifTrue: [ class removeFromSystem ].
		SystemOrganization removeCategory: 'Tests-MCP-Bridge-Doomed' ]! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testDebuggerError
	| block |
	block := [ McpBridgeUITestSubject new suspendAfter: 0 ].
	self assert: ((self entryFor: (self debuggerOn: block label: 'MessageNotUnderstood: UndefinedObject>>foo') at: 'context') at: 'error') equals: 'MessageNotUnderstood: UndefinedObject>>foo'.
	self assert: ((self entryFor: (self debuggerOn: block label: 'Halt') at: 'context') at: 'error') equals: 'Halt'.
	self assert: ((self entryFor: (self debuggerOn: block label: 'Debugger') at: 'context') at: 'error') isNil! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testDebuggerContext
	| window entry frames |
	window := self debuggerOn: [ McpBridgeUITestSubSubject new suspendAfter: 2 ] label: 'Halt'.
	entry := self entryFor: window at: 'context'.
	self assert: entry keys asArray equals: #('id' 'title' 'kind' 'window_class' 'collapsed' 'notifier' 'error' 'frames' 'more_frames' 'selected_frame' 'unaccepted_edits' 'panes').
	frames := entry at: 'frames'.
	self assert: frames first keys asArray equals: #('index' 'id' 'method' 'class' 'side' 'selector' 'receiver_class' 'block').
	1 to: 3 do: [ :i | | frame |
		frame := frames at: i.
		self assert: (frame at: 'index') equals: i.
		self assert: (frame at: 'method') equals: 'McpBridgeUITestSubject>>suspendAfter:'.
		self assert: (frame at: 'class') equals: 'McpBridgeUITestSubject'.
		self assert: (frame at: 'side') equals: 'instance'.
		self assert: (frame at: 'selector') equals: 'suspendAfter:'.
		self assert: (frame at: 'receiver_class') equals: 'McpBridgeUITestSubSubject'.
		self deny: (frame at: 'block') ].
	self assert: ((frames at: 4) at: 'method') equals: 'McpBridgeTests>>testDebuggerContext'.
	self assert: ((frames at: 4) at: 'block').
	self assert: ((frames at: 4) at: 'receiver_class') equals: 'McpBridgeTests'.
	self deny: (entry at: 'more_frames').
	self assert: (entry at: 'selected_frame') equals: 1.
	self deny: (entry at: 'unaccepted_edits')! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testDebuggerFramesOfBlocksClassSideAndDoIts
	| frames |
	frames := self framesOf: (self debuggerOn: [ McpBridgeUITestSubject new suspendInBlock ] label: 'Halt').
	self assert: ((frames at: 2) at: 'method') equals: 'McpBridgeUITestSubject>>suspendInBlock'.
	self assert: ((frames at: 2) at: 'block').
	self assert: ((frames at: 3) at: 'method') equals: 'SequenceableCollection>>do:'.
	self assert: ((frames at: 3) at: 'receiver_class') equals: 'Array'.
	frames := self framesOf: (self debuggerOn: [ McpBridgeUITestSubject suspendAfter: 0 ] label: 'Halt').
	self assert: ((frames at: 2) at: 'method') equals: 'McpBridgeUITestSubject class>>suspendAfter:'.
	self assert: ((frames at: 2) at: 'class') equals: 'McpBridgeUITestSubject'.
	self assert: ((frames at: 2) at: 'side') equals: 'class'.
	self assert: ((frames at: 2) at: 'receiver_class') equals: 'McpBridgeUITestSubject class'.
	frames := self framesOf: (self debuggerOn: [ Compiler evaluate: 'McpBridgeUITestSubject new suspendAfter: 0' ] label: 'Halt').
	self assert: ((frames at: 2) at: 'method') equals: 'UndefinedObject>>DoIt'.
	self assert: ((frames at: 2) at: 'class') equals: 'UndefinedObject'.
	self assert: ((frames at: 2) at: 'selector') equals: 'DoIt'! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testAtMostAHundredFrames
	| window entry |
	window := self debuggerOn: [ McpBridgeUITestSubject new suspendAfter: 150 ] label: 'Halt'.
	entry := self entryFor: window at: 'context'.
	self assert: (entry at: 'frames') size equals: Debugger defaultDebugStackSize.
	self assert: (entry at: 'more_frames').
	window model fullyExpandStack.
	entry := self entryFor: window at: 'context'.
	self assert: (entry at: 'frames') size equals: 100.
	self assert: ((entry at: 'frames') last at: 'index') equals: 100.
	self assert: (entry at: 'more_frames')! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testSelectedFrame
	| window |
	window := self debuggerOn: [ McpBridgeUITestSubject new suspendAfter: 3 ] label: 'Halt'.
	window model toggleContextStackIndex: 3.
	self assert: ((self entryFor: window at: 'context') at: 'selected_frame') equals: 3.
	window model instVarNamed: 'contextStackIndex' put: 0.
	self assert: ((self entryFor: window at: 'context') at: 'selected_frame') isNil! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testFrameIdsStayWhileTheirFramesStay
	| window ids before sizes |
	window := self debuggerOn: [ McpBridgeUITestSubject new suspendAfter: 3 ] label: 'Halt'.
	ids := [ ((self framesOf: window) collect: [ :each | each at: 'id' ]) asArray ].
	before := ids value.
	self assert: before asSet size equals: before size.
	sizes := Set with: before size.
	{ [ window model doStep ]. [ window model doStep ]. [ window model send ]. [ window model send ] } do: [ :step | | after common |
		step value.
		after := ids value.
		common := before size min: after size.
		self assert: (after last: common) equals: (before last: common).
		sizes add: after size.
		before := after ].
	self assert: sizes size > 1.
	window model toggleContextStackIndex: 3.
	window model restart.
	self assert: ids value equals: (before allButFirst: 2)! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testFrameIdsAreNewForANewDebugger
	| first second |
	first := (self framesOf: (self debuggerOn: [ McpBridgeUITestSubject new suspendAfter: 1 ] label: 'Halt')) collect: [ :each | each at: 'id' ].
	self closeTestWindows.
	second := (self framesOf: (self debuggerOn: [ McpBridgeUITestSubject new suspendAfter: 1 ] label: 'Halt')) collect: [ :each | each at: 'id' ].
	self assert: (first asSet intersection: second asSet) isEmpty! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testNotifierContext
	| entry |
	entry := self entryFor: (self openTestWindow: [ self openNotifier ]) at: 'context'.
	self assert: (entry at: 'notifier').
	self assert: (entry at: 'error') equals: 'A notifier'.
	self assert: (entry at: 'frames') notEmpty.
	self assert: ((entry at: 'frames') first at: 'index') equals: 1.
	self deny: (entry at: 'unaccepted_edits')! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testInspectorContext
	| window entry |
	window := self openTestWindow: [ Inspector openOn: 3 @ 4 ].
	entry := self entryFor: window at: 'context'.
	self assert: entry keys asArray equals: #('id' 'title' 'kind' 'window_class' 'collapsed' 'object_class' 'selected_field' 'panes').
	self assert: (entry at: 'object_class') equals: 'Point'.
	self assert: (entry at: 'selected_field') isNil.
	window model toggleIndex: 3.
	self assert: ((self entryFor: window at: 'context') at: 'selected_field') equals: 'x'.
	window model toggleIndex: 1.
	self assert: ((self entryFor: window at: 'context') at: 'selected_field') equals: 'self'! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testInspectorContextOfCollectionsAndClasses
	| window |
	window := self openTestWindow: [ Inspector openOn: (Dictionary new at: 1 put: 2; yourself) ].
	self assert: ((self entryFor: window at: 'context') at: 'object_class') equals: 'Dictionary'.
	window := self openTestWindow: [ Inspector openOn: #(7 8 9) ].
	window model toggleIndex: 4.
	self assert: ((self entryFor: window at: 'context') at: 'object_class') equals: 'Array'.
	self assert: ((self entryFor: window at: 'context') at: 'selected_field') equals: '2'.
	window := self openTestWindow: [ Inspector openOn: Point ].
	self assert: ((self entryFor: window at: 'context') at: 'object_class') equals: 'Point class'! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testObjectsToolsShowAreNeverSentMessages
	| inspector debugger classInspector calls inspectorEntry debuggerEntry |
	inspector := self openTestWindow: [ Inspector openOn: McpBridgeHostileObject new ].
	classInspector := self openTestWindow: [ Inspector openOn: McpBridgeHostileObject ].
	debugger := self debuggerOn: [ McpBridgeHostileObject new suspendHere ] label: 'Halt'.
	McpBridgeUIState levels allButFirst do: [ :level |
		calls := McpBridgeHostileObject armedDuring: [
			inspectorEntry := self entryFor: inspector at: level.
			debuggerEntry := self entryFor: debugger at: level ].
		self assert: calls equals: 0 ].
	self deny: (inspectorEntry includesKey: 'unreadable').
	self assert: (inspectorEntry at: 'object_class') equals: 'McpBridgeHostileObject'.
	self assert: ((self entryFor: classInspector at: 'context') at: 'object_class') equals: 'McpBridgeHostileObject class'.
	self assert: ((debuggerEntry at: 'frames') first at: 'receiver_class') equals: 'McpBridgeHostileObject'.
	self assert: ((debuggerEntry at: 'frames') first at: 'class') equals: 'McpBridgeHostileObject'! !

!McpBridgeTests methodsFor: 'tests - ui state context' stamp: 'claude 27/Dec/2026 12:00:00'!
testAWindowThatCannotBeReadIsStillListed
	| browser workspace model entry |
	browser := self openTestWindow: [ BrowserWindow fullOnClass: OrderedCollection selector: #add: ].
	workspace := self openWorkspace: 'a'.
	model := browser model.
	browser instVarNamed: 'model' put: McpBridgeFailingModel new.
	[ entry := self entryFor: browser at: 'context' ] ensure: [ browser instVarNamed: 'model' put: model ].
	self assert: entry keys asArray equals: #('id' 'title' 'kind' 'window_class' 'collapsed' 'unreadable').
	self assert: (entry at: 'unreadable').
	self assert: (entry at: 'kind') equals: 'Browser'.
	self deny: ((self entryFor: workspace at: 'context') includesKey: 'unreadable')! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
panesOf: aWindow
	^ (self entryFor: aWindow at: 'text') at: 'panes'! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
pane: aName text: aString
	^ (self pane: aName selection: nil)
		addAll: (self text: aString);
		yourself! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
pane: aName selection: aStringOrNil
	^ OrderedDictionary new
		at: 'pane' put: aName;
		at: 'selection' put: (aStringOrNil ifNotNil: [ self text: aStringOrNil ]);
		yourself! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
select: aString in: aTextModelMorph
	| start |
	start := aTextModelMorph model actualContents asString findString: aString.
	aTextModelMorph innerTextMorph editor selectFrom: start to: start + aString size - 1! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
selectionFromOf: aSnapshot
	^ (aSnapshot at: 'selection_from') ifNotNil: [ :from | { from at: 'window'. from at: 'pane' } ]! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
snapshotOfOnly: someWindows at: aLevel
	"For tests that measure the whole snapshot. The world of the headless tests starts empty, but
	the Transcript may have opened its window meanwhile."
	self worldWindows do: [ :each |
		((each isKindOf: TranscriptWindow) and: [ (someWindows includes: each) not ]) ifTrue: [ each delete ]].
	self assert: self worldWindows asSet equals: someWindows asSet.
	^ self snapshotAt: aLevel! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
jsonSizeOf: anObject
	^ McpBridgeUISnapshot new jsonSizeOf: anObject! !

!McpBridgeTests methodsFor: 'tests - ui state text' stamp: 'claude 27/Dec/2026 12:00:00'!
testTextSnapshotAddsPanes
	| window entry |
	window := self openWorkspace: 'x := 1'.
	entry := self entryFor: window at: 'text'.
	self assert: entry keys asArray equals: #('id' 'title' 'kind' 'window_class' 'collapsed' 'agent_workspace' 'panes').
	self assert: (entry at: 'panes') equals: { self pane: 'text' text: 'x := 1' }.
	"At context, the panes have no text"
	self assert: ((self entryFor: window at: 'context') at: 'panes') equals: { self pane: 'text' selection: nil }! !

!McpBridgeTests methodsFor: 'tests - ui state text' stamp: 'claude 27/Dec/2026 12:00:00'!
testPanesOfABrowser
	| window panes |
	window := self openTestWindow: [ BrowserWindow fullOnClass: OrderedCollection selector: #add: ].
	panes := self panesOf: window.
	self assert: (panes collect: [ :each | each at: 'pane' ]) asArray equals: #('code').
	self assert: ((panes first at: 'text') beginsWith: 'add: newObject').
	self deny: (panes first at: 'truncated')! !

!McpBridgeTests methodsFor: 'tests - ui state text' stamp: 'claude 27/Dec/2026 12:00:00'!
testPanesOfDebuggersAndInspectors
	| debugger notifier inspector |
	debugger := self debuggerOn: [ McpBridgeUITestSubject new suspendAfter: 0 ] label: 'Halt'.
	self assert: ((self panesOf: debugger) collect: [ :each | each at: 'pane' ]) asArray equals: #('code').
	self assert: (((self panesOf: debugger) first at: 'text') includesSubString: 'suspendAfter: aNumber').
	notifier := self openTestWindow: [ self openNotifier ].
	self assert: (self panesOf: notifier) isEmpty.
	inspector := self openTestWindow: [ Inspector openOn: 3 @ 4 ].
	inspector model toggleIndex: 1.
	((self textPanesOf: inspector) detect: [ :each | (each model instVarNamed: 'textGetter') isNil ]) model actualContents: 'self x'.
	self assert: (self panesOf: inspector) equals: { self pane: 'code' text: 'self x' }! !

!McpBridgeTests methodsFor: 'tests - ui state text' stamp: 'claude 27/Dec/2026 12:00:00'!
testValuePanesNeverGiveText
	| inspector debugger |
	inspector := self openTestWindow: [ Inspector openOn: 3 @ 4 ].
	inspector model toggleIndex: 1.
	debugger := self debuggerOn: [ McpBridgeUITestSubject new suspendAfter: 0 ] label: 'Halt'.
	debugger model receiverInspector toggleIndex: 1.
	{ inspector. debugger } do: [ :each |
		self deny: ((self panesOf: each) anySatisfy: [ :pane |
			(McpBridgeUISnapshot new valuePaneNames includes: (pane at: 'pane')) or: [ (pane at: 'text') includesSubString: '3@4' ]]) ]! !

!McpBridgeTests methodsFor: 'tests - ui state text' stamp: 'claude 27/Dec/2026 12:00:00'!
testPanesOfAnOtherWindow
	| window |
	window := self openTestWindow: [ self openOtherWindow ].
	self assert: (self panesOf: window) equals: { self pane: 'text' text: 'top'. self pane: 'text2' text: 'bottom' }! !

!McpBridgeTests methodsFor: 'tests - ui state text' stamp: 'claude 27/Dec/2026 12:00:00'!
testTranscriptPane
	| window |
	window := self worldWindows detect: [ :each | each isKindOf: TranscriptWindow ] ifNone: [
		self openTestWindow: [ Transcript open ]].
	Transcript show: 'shown in the Transcript'; newLine.
	self assert: (self panesOf: window) size equals: 1.
	self assert: ((self panesOf: window) first at: 'pane') equals: 'text'.
	self assert: (((self panesOf: window) first at: 'text') includesSubString: 'shown in the Transcript')! !

!McpBridgeTests methodsFor: 'tests - ui state text' stamp: 'claude 27/Dec/2026 12:00:00'!
testTextsIncludeUnacceptedEditsAndCollapsedWindows
	| workspace browser code |
	workspace := self openWorkspace: 'abc'.
	(self editorOf: workspace) selectFrom: 4 to: 3; replaceSelectionWith: 'def'.
	workspace collapse.
	self assert: ((self panesOf: workspace) first at: 'text') equals: 'abcdef'.
	browser := self openTestWindow: [ BrowserWindow fullOnClass: OrderedCollection selector: #add: ].
	code := (browser instVarNamed: 'codePane') innerTextMorph editor.
	code selectFrom: 1 to: 0; replaceSelectionWith: 'edited '.
	self assert: (((self panesOf: browser) first at: 'text') beginsWith: 'edited add: newObject').
	self assert: ((self entryFor: browser at: 'text') at: 'unaccepted_edits')! !

!McpBridgeTests methodsFor: 'tests - ui state text' stamp: 'claude 27/Dec/2026 12:00:00'!
testTextsAreInTheFormOfSavedFiles
	#(true false) do: [ :asArrow |
		self withPreference: #showAssignmentAsLeftArrow as: asArrow do: [
			self closeSharedWorkspace.
			self appendShared: 'x := 1. y _ 2. ''canción 😀 _ ^ :=''. ^ x'.
			self assert: ((self panesOf: self sharedWindow) first at: 'text') equals: 'x := 1. y := 2. ''canción 😀 _ ^ :=''. ^ x' ]].
	self assert: ((self panesOf: (self openWorkspace: 'a', String crString, 'b', String crlfString, 'c')) first at: 'text')
		equals: 'a', String lfString, 'b', String lfString, 'c'! !

!McpBridgeTests methodsFor: 'tests - ui state size' stamp: 'claude 27/Dec/2026 12:00:00'!
testJsonSizeFollowsJsonStringify
	self assert: (self jsonSizeOf: nil) equals: 4.
	self assert: (self jsonSizeOf: true) equals: 4.
	self assert: (self jsonSizeOf: false) equals: 5.
	self assert: (self jsonSizeOf: 123) equals: 3.
	self assert: (self jsonSizeOf: 'a"b\c') equals: 9.
	self assert: (self jsonSizeOf: (String withAll: { Character tab. Character lf. Character cr. Character backspace. Character newPage })) equals: 12.
	self assert: (self jsonSizeOf: (String with: (Character value: 1) with: (Character value: 31))) equals: 14.
	self assert: (self jsonSizeOf: (String with: (Character value: 127))) equals: 3.
	self assert: (self jsonSizeOf: 'é😀') equals: 8.
	self assert: (self jsonSizeOf: (UnicodeString with: (Character codePoint: 16rD800))) equals: 11.
	self assert: (self jsonSizeOf: #()) equals: 2.
	self assert: (self jsonSizeOf: #(1 'a' nil)) equals: 12.
	self assert: (self jsonSizeOf: OrderedDictionary new) equals: 2.
	self assert: (self jsonSizeOf: (OrderedDictionary new at: 'a' put: 1; at: 'bc' put: #(true); yourself)) equals: 19! !

!McpBridgeTests methodsFor: 'tests - ui state size' stamp: 'claude 27/Dec/2026 12:00:00'!
testSnapshotOfExactlyTheLimitIsWhole
	| window snapshot size |
	window := self openWorkspace: ''.
	size := self jsonSizeOf: (self snapshotOfOnly: { window } at: 'text').
	"The size of the text, in five digits instead of one, also counts"
	window model actualContents: (String new: 65536 - size - 4 withAll: $a).
	snapshot := self snapshotOfOnly: { window } at: 'text'.
	self assert: (self jsonSizeOf: snapshot) equals: 65536.
	self deny: (snapshot at: 'truncated').
	self assert: ((self entryFor: window in: snapshot) at: 'panes') first equals: (self pane: 'text' text: window model actualContents asString)! !

!McpBridgeTests methodsFor: 'tests - ui state size' stamp: 'claude 27/Dec/2026 12:00:00'!
testSnapshotOneByteOverTheLimitIsCut
	| window snapshot size pane |
	window := self openWorkspace: ''.
	size := (self jsonSizeOf: (self snapshotOfOnly: { window } at: 'text')) + 4.
	window model actualContents: (String new: 65537 - size withAll: $a).
	snapshot := self snapshotOfOnly: { window } at: 'text'.
	self assert: (snapshot at: 'truncated').
	pane := ((self entryFor: window in: snapshot) at: 'panes') first.
	self assert: (pane at: 'truncated').
	self assert: (pane at: 'size') equals: 65537 - size.
	"Cutting one byte also turns two false into true, one byte shorter each"
	self assert: (pane at: 'text') size equals: 65536 - size.
	self assert: (self jsonSizeOf: snapshot) equals: 65534! !

!McpBridgeTests methodsFor: 'tests - ui state size' stamp: 'claude 27/Dec/2026 12:00:00'!
testTextsAreCutToOneCommonLength
	| short long longer snapshot texts limit |
	short := self openWorkspace: 'short'.
	long := self openWorkspace: (String new: 40000 withAll: $b).
	longer := self openWorkspace: (String new: 50000 withAll: $c).
	snapshot := self snapshotOfOnly: { short. long. longer } at: 'text'.
	texts := { short. long. longer } collect: [ :each | ((self entryFor: each in: snapshot) at: 'panes') first ].
	self assert: (texts first at: 'text') equals: 'short'.
	self deny: (texts first at: 'truncated').
	self assert: (texts second at: 'truncated').
	self assert: (texts third at: 'truncated').
	self assert: (texts second at: 'text') size equals: (texts third at: 'text') size.
	self assert: (texts second at: 'size') equals: 40000.
	self assert: ((texts second at: 'text') allSatisfy: [ :each | each = $b ]).
	"The largest common length that fits"
	self assert: (self jsonSizeOf: snapshot) <= 65536.
	limit := (texts second at: 'text') size + 1.
	long model actualContents: (String new: limit withAll: $b).
	longer model actualContents: (String new: limit withAll: $c).
	self assert: (self jsonSizeOf: (self snapshotOfOnly: { short. long. longer } at: 'text')) > (65536 - 4)! !

!McpBridgeTests methodsFor: 'tests - ui state size' stamp: 'claude 27/Dec/2026 12:00:00'!
testCutsKeepTheBeginningAndNeverSplitACharacter
	| window snapshot pane |
	window := self openWorkspace: 'start', (String new: 70000 withAll: $a).
	snapshot := self snapshotOfOnly: { window } at: 'text'.
	pane := ((self entryFor: window in: snapshot) at: 'panes') first.
	self assert: ((pane at: 'text') beginsWith: 'start').
	"Make the cut fall inside a 4-byte character, wherever it falls"
	window model actualContents: (UnicodeString new: 20000 withAll: (Character codePoint: 16r1F600)).
	snapshot := self snapshotOfOnly: { window } at: 'text'.
	pane := ((self entryFor: window in: snapshot) at: 'panes') first.
	self assert: (pane at: 'truncated').
	self assert: (pane at: 'size') equals: 80000.
	self assert: ((pane at: 'text') allSatisfy: [ :each | each codePoint = 16r1F600 ]).
	self assert: (self jsonSizeOf: snapshot) <= 65536.
	self assert: (self jsonSizeOf: snapshot) > (65536 - 4 - 4)! !

!McpBridgeTests methodsFor: 'tests - ui state size' stamp: 'claude 27/Dec/2026 12:00:00'!
testTheTranscriptKeepsItsEnd
	| window snapshot pane |
	window := self worldWindows detect: [ :each | each isKindOf: TranscriptWindow ] ifNone: [
		self openTestWindow: [ Transcript open ]].
	self withoutTranscriptOnStdoutDo: [ Transcript show: (String new: 70000 withAll: $t); show: 'THE END' ].
	snapshot := self snapshotOfOnly: { window } at: 'text'.
	pane := ((self entryFor: window in: snapshot) at: 'panes') first.
	self assert: (pane at: 'truncated').
	self assert: ((pane at: 'text') endsWith: 'THE END')! !

!McpBridgeTests methodsFor: 'tests - ui state size' stamp: 'claude 27/Dec/2026 12:00:00'!
testTheSelectionIsCutLikeAnyText
	| window snapshot |
	window := self openWorkspace: (String new: 70000 withAll: $s).
	self focus: (self paneOf: window) innerTextMorph.
	(self editorOf: window) selectAll.
	snapshot := self snapshotOfOnly: { window } at: 'context'.
	self assert: (snapshot at: 'truncated').
	self assert: ((snapshot at: 'selection') at: 'truncated').
	self assert: ((snapshot at: 'selection') at: 'size') equals: 70000.
	self assert: (self jsonSizeOf: snapshot) <= 65536! !

!McpBridgeTests methodsFor: 'tests - ui state size' stamp: 'claude 27/Dec/2026 12:00:00'!
testPaneSelectionsAreCutLikeAnyText
	| window snapshot pane |
	window := self openWorkspace: (String new: 70000 withAll: $s).
	(self editorOf: window) selectAll.
	window activate.
	self focus: nil.
	snapshot := self snapshotOfOnly: { window } at: 'text'.
	self assert: (snapshot at: 'truncated').
	pane := ((self entryFor: window in: snapshot) at: 'panes') first.
	self assert: ((pane at: 'selection') at: 'truncated').
	self assert: ((pane at: 'selection') at: 'size') equals: 70000.
	self assert: ((snapshot at: 'selection') at: 'truncated').
	"Three texts cut to one length"
	self assert: ((pane at: 'selection') at: 'text') size equals: (pane at: 'text') size.
	self assert: ((snapshot at: 'selection') at: 'text') size equals: (pane at: 'text') size.
	self assert: (self jsonSizeOf: snapshot) <= 65536.
	self assert: (self jsonSizeOf: snapshot) > (65536 - 12)! !

!McpBridgeTests methodsFor: 'tests - ui state size' stamp: 'claude 27/Dec/2026 12:00:00'!
testTooLargeEvenWithoutTexts
	| window outcome |
	window := self openWorkspace: 'text'.
	window setLabel: (String new: 70000 withAll: $l).
	outcome := self snapshotOfOnly: { window } at: 'text'.
	self assert: outcome first equals: 'text_too_large'.
	self assert: (outcome second beginsWith: 'the snapshot is ').
	self assert: (outcome second endsWith: ' bytes with every text cut to empty; the limit is 65536 bytes')! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
withoutTranscriptOnStdoutDo: aBlock
	| previous |
	previous := Transcript instVarNamed: 'logToStdout'.
	Transcript logToStdout: false.
	aBlock ensure: [ Transcript logToStdout: previous ]! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
getUiState
	^ self exchangeWithUI: '{"op": "get_ui_state", "params": {}}'! !

!McpBridgeTests methodsFor: 'tests - ui state operation' stamp: 'claude 27/Dec/2026 12:00:00'!
testGetUiStateOverTheConnection
	| window response entry |
	McpBridgeUIState chooseLevel: nil.
	window := self openWorkspace: 'x := 1'.
	self connectWithVisibleUIOn: 17971.
	response := self getUiState.
	self assert: (response at: 'ok').
	self assert: ((response at: 'result') at: 'level') equals: 'text'.
	entry := self entryFor: window in: (response at: 'result').
	self assert: ((entry at: 'panes') first at: 'text') equals: 'x := 1'! !

!McpBridgeTests methodsFor: 'tests - ui state operation' stamp: 'claude 27/Dec/2026 12:00:00'!
testGetUiStateIgnoresItsParams
	| window response |
	McpBridgeUIState chooseLevel: 'context'.
	window := self openWorkspace: 'a'.
	self connectWithVisibleUIOn: 17972.
	response := self exchangeWithUI: '{"op": "get_ui_state", "params": {"level": "text", "windows": ["w1"], "junk": [1, 2]}}'.
	self assert: ((response at: 'result') at: 'level') equals: 'context'.
	self assert: (self entryFor: window in: (response at: 'result')) notNil.
	self assert: McpBridgeUIState level equals: 'context'.
	response := self exchangeWithUI: '{"op": "get_ui_state"}'.
	self assert: ((response at: 'result') at: 'level') equals: 'context'! !

!McpBridgeTests methodsFor: 'tests - ui state operation' stamp: 'claude 27/Dec/2026 12:00:00'!
testNoOperationSetsTheLevel
	"Only the level menu of the World menu chooses a level"
	| senders |
	senders := (Smalltalk allCallsOn: #chooseLevel:) select: [ :each |
		each actualClass category = 'MCP-Bridge' ].
	self assert: (senders collect: [ :each | each actualClass name, '>>', each methodSymbol ]) asArray equals: #('McpBridgeUIState class>>levelMenu').
	self deny: ((McpBridgeConnection new operationHandlers keys) anySatisfy: [ :each | each includesSubString: 'level' ])! !

!McpBridgeTests methodsFor: 'tests - ui state operation' stamp: 'claude 27/Dec/2026 12:00:00'!
testWritingToTheAgentWorkspaceDoesNotChangeTheLevel
	McpBridgeUIState chooseLevel: 'context'.
	self connectWithVisibleUIOn: 17973.
	self write: 'McpBridgeUIState chooseLevel: ''text''. McpBridgeUIState chooseLevel: ''off'''.
	self assert: McpBridgeUIState level equals: 'context'.
	self assert: (((self getUiState at: 'result') at: 'level')) equals: 'context'! !

!McpBridgeTests methodsFor: 'tests - ui state operation' stamp: 'claude 27/Dec/2026 12:00:00'!
testOffIsAnsweredAtOnceEvenWithoutAUserInterface
	| response result |
	McpBridgeUIState chooseLevel: 'off'.
	"The image that runs the tests is headless, and nothing lets the UI run"
	self connectOn: 17974.
	response := self exchange: '{"op": "get_ui_state", "params": {}}'.
	self assert: (response at: 'ok').
	result := response at: 'result'.
	self assert: result keys asArray equals: #('level' 'levels' 'message').
	self assert: (result at: 'level') equals: 'off'.
	self assert: (result at: 'levels') asArray equals: McpBridgeUIState levels asArray.
	self assert: ((result at: 'message') includesSubString: 'turned UI sharing off').
	self assert: ((result at: 'message') includesSubString: '''layout''').
	self assert: ((result at: 'message') includesSubString: 'World menu').
	McpBridgeServer treatAsVisibleUI: true.
	self assert: ((self exchange: '{"op": "get_ui_state", "params": {}}') at: 'ok')! !

!McpBridgeTests methodsFor: 'tests - ui state operation' stamp: 'claude 27/Dec/2026 12:00:00'!
testNoUserInterfaceAboveOff
	McpBridgeUIState chooseLevel: 'layout'.
	self connectOn: 17975.
	self assert: (self exchange: '{"op": "get_ui_state", "params": {}}') isError: 'no_ui' message: 'this image has no visible user interface'! !

!McpBridgeTests methodsFor: 'tests - ui state operation' stamp: 'claude 27/Dec/2026 12:00:00'!
testBusyUserInterfaceAboveOff
	McpBridgeUIState chooseLevel: 'layout'.
	self connectWithVisibleUIOn: 17976.
	self assertUIBusy: (self exchange: '{"op": "get_ui_state", "params": {}}').
	self pumpUI.
	"Nothing more was sent for the refused request"
	self assert: ((self exchange: '{"op": "get_platform_name", "params": {}}') at: 'result') equals: Smalltalk platformName! !

!McpBridgeTests methodsFor: 'tests - ui state operation' stamp: 'claude 27/Dec/2026 12:00:00'!
testALevelChosenWhileWaitingForTheUIApplies
	| response |
	McpBridgeUIState chooseLevel: 'text'.
	self connectWithVisibleUIOn: 17977.
	self send: '{"op": "get_ui_state", "params": {}}'.
	self waitUntilQueued.
	McpBridgeUIState chooseLevel: 'layout'.
	self waitUntil: [ self pumpUI. clientSocket dataAvailable ].
	response := self receiveResponse at: 'result'.
	self assert: (response at: 'level') equals: 'layout'.
	self deny: (response includesKey: 'selection').
	McpBridgeUIState chooseLevel: 'text'.
	self send: '{"op": "get_ui_state", "params": {}}'.
	self waitUntilQueued.
	McpBridgeUIState chooseLevel: 'off'.
	self waitUntil: [ self pumpUI. clientSocket dataAvailable ].
	self assert: (self receiveResponse at: 'result') equals: McpBridgeUISnapshot offResult! !

!McpBridgeTests methodsFor: 'tests - ui state operation' stamp: 'claude 27/Dec/2026 12:00:00'!
testTheLevelAppliesToEveryConnection
	McpBridgeUIState chooseLevel: 'context'.
	self connectWithVisibleUIOn: 17978.
	self assert: ((self getUiState at: 'result') at: 'level') equals: 'context'.
	clientSocket destroy.
	McpBridgeServer stop.
	self connectWithVisibleUIOn: 17979.
	self assert: ((self getUiState at: 'result') at: 'level') equals: 'context'! !

!McpBridgeTests methodsFor: 'tests - ui state operation' stamp: 'claude 27/Dec/2026 12:00:00'!
testGetUiStateIsLoggedByNameOnly
	self
		assert: (McpBridgeConnection new descriptionForLogOf: (Json readFrom: '{"op": "get_ui_state", "params": {"secret": "x"}}' readStream))
		equals: 'request: get_ui_state'! !

!McpBridgeTests methodsFor: 'tests - ui state operation' stamp: 'claude 27/Dec/2026 12:00:00'!
testASnapshotShowsOneMoment
	"A message the UI had queued before the request runs before the snapshot, not during it"
	| first opened response |
	McpBridgeUIState chooseLevel: 'layout'.
	self connectWithVisibleUIOn: 17980.
	first := self getUiState at: 'result'.
	self assert: (self getUiState at: 'result') equals: first.
	UISupervisor whenUIinSafeState: [ opened := self openWorkspace: 'queued before' ].
	self send: '{"op": "get_ui_state", "params": {}}'.
	self waitUntil: [ self pumpUI. clientSocket dataAvailable ].
	response := self receiveResponse at: 'result'.
	self assert: (self entryFor: opened in: response) notNil! !

!McpBridgeTests methodsFor: 'tests - ui state operation' stamp: 'claude 27/Dec/2026 12:00:00'!
testASnapshotChangesNothing
	| windows before |
	windows := self openSnapshotFixture.
	before := self stateOf: windows.
	McpBridgeUIState levels allButFirst do: [ :each | self snapshotAt: each ].
	self assert: (self stateOf: windows) equals: before! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
openSnapshotFixture
	"A collapsed window, a focused pane with a selection, a scrolled pane, unaccepted edits, an inspector and a debugger"
	| collapsed focused browser inspector debugger |
	collapsed := self openWorkspace: 'collapsed'.
	collapsed collapse.
	browser := self openTestWindow: [ BrowserWindow fullOnClass: OrderedCollection selector: #add: ].
	(browser instVarNamed: 'codePane') innerTextMorph editor selectFrom: 1 to: 0; replaceSelectionWith: 'edited '.
	inspector := self openTestWindow: [ Inspector openOn: 3 @ 4 ].
	inspector model toggleIndex: 3.
	debugger := self debuggerOn: [ McpBridgeUITestSubject new suspendAfter: 120 ] label: 'Halt'.
	focused := self openWorkspace: (String new: 2000 withAll: $f), 'selected', String lfString.
	(self paneOf: focused) scrollBy: 0 @ 20.
	self focus: (self paneOf: focused) innerTextMorph.
	(self editorOf: focused) selectFrom: 2001 to: 2008.
	^ { collapsed. browser. inspector. debugger. focused }! !

!McpBridgeTests methodsFor: 'support' stamp: 'claude 27/Dec/2026 12:00:00'!
stateOf: someWindows
	"What a snapshot must leave as it was"
	| state |
	state := OrderedCollection new.
	state
		add: (self worldWindows collect: [ :each | each ]) asArray;
		add: (someWindows collect: [ :each | each visible ]);
		add: (someWindows collect: [ :each | each label ]);
		add: SystemWindow topWindow;
		add: (UISupervisor ui activeHand instVarNamed: 'keyboardFocus');
		add: (Transcript instVarNamed: 'lastIndex');
		add: Smalltalk allClasses size;
		add: Smalltalk keys size.
	someWindows do: [ :window |
		(self allMorphsOf: window) do: [ :each |
			(each isKindOf: InnerTextMorph) ifTrue: [ | editor |
				editor := each instVarNamed: 'editor'.
				state
					add: editor notNil;
					add: each hasUnacceptedEdits;
					add: each model actualContents asString;
					add: (each model instVarNamed: 'undoRedoCommands') position;
					add: (editor ifNotNil: [ { editor markIndex. editor pointIndex } ]) ].
			(each isKindOf: PluggableScrollPane) ifTrue: [ state add: each scrollerOffset ].
			(each isKindOf: PluggableListMorph) ifTrue: [ state add: each scroller selectedRow; add: (each instVarNamed: 'list') copy ]].
		(window model isKindOf: Debugger) ifTrue: [
			state
				add: (window model instVarNamed: 'contextStack') size;
				add: (window model instVarNamed: 'contextStackIndex') ]].
	^ state asArray! !

!McpBridgeTests methodsFor: 'tests - ui state operation' stamp: 'claude 27/Dec/2026 12:00:00'!
testTheSharedWorkspaceIsNotGovernedByTheLevel
	McpBridgeUIState levels do: [ :each |
		McpBridgeUIState chooseLevel: each.
		self connectWithVisibleUIOn: 17981.
		self assert: ((self write: each) at: 'ok').
		self assert: ((self readOverSocket at: 'text') endsWith: each).
		clientSocket destroy.
		McpBridgeServer stop ]! !
