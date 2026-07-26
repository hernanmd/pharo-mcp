"
I represent the result returned from a tool call.

"
Class {
	#name : 'McpToolResult',
	#superclass : 'Object',
	#instVars : [
		'content',
		'isError'
	],
	#category : 'LLM-Pharo-MCP-Tools',
	#package : 'LLM-Pharo-MCP',
	#tag : 'Tools'
}

{ #category : 'as yet unclassified' }
McpToolResult class >> error: contentItems [

	^ self new
		  content: contentItems;
		  isError: true;
		  yourself
]

{ #category : 'as yet unclassified' }
McpToolResult class >> errorText: aString [

	^ self error: { McpContentItem text: aString }
]

{ #category : 'instance creation' }
McpToolResult class >> success: contentItems [

	^ self new
		  content: contentItems;
		  isError: false;
		  yourself
]

{ #category : 'as yet unclassified' }
McpToolResult class >> successText: aString [

	^ self success: { McpContentItem text: aString }
]

{ #category : 'converting' }
McpToolResult >> asDictionary [

	| dict |
	dict := OrderedDictionary new.
	dict
		at: 'content'
		put: (content collect: [ :each | each asDictionary ]) asArray.
	isError ifTrue: [ dict at: 'isError' put: true ].
	^ dict
]

{ #category : 'initialization' }
McpToolResult >> content [

	^ content
]

{ #category : 'initialization' }
McpToolResult >> content: anObject [

	content := anObject
]

{ #category : 'initialization' }
McpToolResult >> initialize [

	super initialize.
	content := #(  ).
	isError := false
]

{ #category : 'initialization' }
McpToolResult >> isError [

	^ isError
]

{ #category : 'initialization' }
McpToolResult >> isError: anObject [

	isError := anObject
]

{ #category : 'truncating' }
McpToolResult >> truncatedTo: maxBytes [
	"Return a copy of this result whose text content items are truncated to maxBytes.
	 Non-text content (images, resources) is left untouched. nil maxBytes returns self.
	 This bounds the token cost of tool results sent back to the LLM."

	| truncatedContent |
	maxBytes ifNil: [ ^ self ].
	truncatedContent := content collect: [ :each | each truncateTextTo: maxBytes ].
	^ self class new
		  content: truncatedContent;
		  isError: isError; yourself
]
