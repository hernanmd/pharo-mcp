Class {
	#name : 'McpToolResultTest',
	#superclass : 'TestCase',
	#category : 'LLM-Pharo-MCP-Tests',
	#package : 'LLM-Pharo-MCP-Tests'
}

{ #category : 'tests' }
McpToolResultTest >> testDefaultInitialization [

	| result |
	result := McpToolResult new.
	self deny: result isError.
	self assert: result content isEmpty
]

{ #category : 'tests' }
McpToolResultTest >> testErrorAsDictionary [

	| result dict |
	result := McpToolResult errorText: 'Failed'.
	dict := result asDictionary.
	self assert: (dict at: 'isError') equals: true.
	self assert: ((dict at: 'content') first at: 'text') equals: 'Failed'
]

{ #category : 'tests' }
McpToolResultTest >> testErrorText [

	| result |
	result := McpToolResult errorText: 'Something failed'.
	self assert: result isError.
	self assert: result content size equals: 1.
	self assert: result content first text equals: 'Something failed'
]

{ #category : 'tests' }
McpToolResultTest >> testSuccessAsDictionary [

	| result dict |
	result := McpToolResult successText: 'OK'.
	dict := result asDictionary.
	self assert: (dict at: 'content') size equals: 1.
	self assert: ((dict at: 'content') first at: 'type') equals: 'text'.
	self assert: ((dict at: 'content') first at: 'text') equals: 'OK'.
	self deny: (dict includesKey: 'isError')
]

{ #category : 'tests' }
McpToolResultTest >> testSuccessText [

	| result |
	result := McpToolResult successText: 'All good'.
	self deny: result isError.
	self assert: result content size equals: 1.
	self assert: result content first text equals: 'All good'.
	self assert: result content first isText
]

{ #category : 'tests' }
McpToolResultTest >> testSuccessWithMultipleContent [

	| result items |
	items := {
		         McpContentItem text: 'Line 1'.
		         McpContentItem text: 'Line 2' }.
	result := McpToolResult success: items.
	self deny: result isError.
	self assert: result content size equals: 2
]

{ #category : 'tests' }
McpToolResultTest >> testTruncatedToBoundsTextAndKeepsErrorFlag [
	| big result truncated text |
	big := String new: 5000 withAll: $x.
	result := McpToolResult errorText: big.
	truncated := result truncatedTo: 1000.
	self assert: truncated isError.
	text := truncated content first text.
	self assert: (text size > 1000) description: 'marker adds bytes'.
	self assert: (text beginsWith: (String new: 1000 withAll: $x)).
	self assert: (text includesSubstring: 'truncated from 5000 bytes')
]

{ #category : 'tests' }
McpToolResultTest >> testTruncatedToLeavesSmallTextUnchanged [
	| result truncated |
	result := McpToolResult successText: 'small'.
	truncated := result truncatedTo: 1000.
	self assert: (truncated content first text) equals: 'small'
]

{ #category : 'tests' }
McpToolResultTest >> testTruncatedToNilIsNoop [
	| result |
	result := McpToolResult successText: 'hello'.
	self assert: (result truncatedTo: nil) == result
]
