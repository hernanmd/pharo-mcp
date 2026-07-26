"
I represent one content item returned by resources or prompts.

"
Class {
	#name : 'McpContentItem',
	#superclass : 'Object',
	#instVars : [
		'type',
		'text',
		'mimeType',
		'data',
		'uri'
	],
	#category : 'LLM-Pharo-MCP-Core',
	#package : 'LLM-Pharo-MCP',
	#tag : 'Core'
}

{ #category : 'accessing' }
McpContentItem class >> image: base64Data mimeType: aMimeType [

	^ self new
		  type: 'image';
		  data: base64Data;
		  mimeType: aMimeType;
		  yourself
]

{ #category : 'accessing' }
McpContentItem class >> resource: aUri text: aString mimeType: aMimeType [

	^ self new
		  type: 'resource';
		  uri: aUri;
		  text: aString;
		  mimeType: aMimeType;
		  yourself
]

{ #category : 'accessing' }
McpContentItem class >> text: aString [

	^ self new
		  type: 'text';
		  text: aString;
		  yourself
]

{ #category : 'accessing' }
McpContentItem >> asDictionary [

	| dict |
	dict := OrderedDictionary new.
	dict at: 'type' put: type.
	self isText ifTrue: [ dict at: 'text' put: text ].
	self isImage ifTrue: [
		dict at: 'data' put: data.
		dict at: 'mimeType' put: mimeType ].
	self isResource ifTrue: [
		| resource |
		resource := OrderedDictionary new.
		resource at: 'uri' put: uri.
		text ifNotNil: [ resource at: 'text' put: text ].
		mimeType ifNotNil: [ resource at: 'mimeType' put: mimeType ].
		dict at: 'resource' put: resource ].
	^ dict
]

{ #category : 'accessing' }
McpContentItem >> data [

	^ data
]

{ #category : 'accessing' }
McpContentItem >> data: anObject [

	data := anObject
]

{ #category : 'accessing' }
McpContentItem >> isImage [

	^ type = 'image'
]

{ #category : 'accessing' }
McpContentItem >> isResource [

	^ type = 'resource'
]

{ #category : 'accessing' }
McpContentItem >> isText [

	^ type = 'text'
]

{ #category : 'accessing' }
McpContentItem >> mimeType [

	^ mimeType
]

{ #category : 'accessing' }
McpContentItem >> mimeType: anObject [

	mimeType := anObject
]

{ #category : 'accessing' }
McpContentItem >> text [

	^ text
]

{ #category : 'accessing' }
McpContentItem >> text: anObject [

	text := anObject
]

{ #category : 'truncating' }
McpContentItem >> truncateTextTo: maxBytes [
	"Return a copy of this content item with its text truncated to maxBytes.
	 Only text content is truncated; image/resource content is returned unchanged.
	 A trailing marker records the original size so the caller knows data was cut."

	| truncated |
	self isText ifFalse: [ ^ self ].
	text ifNil: [ ^ self ].
	text size <= maxBytes ifTrue: [ ^ self ].
	truncated := text copyFrom: 1 to: maxBytes.
	^ self class
		  text: truncated , String cr , '...(truncated from ' , text size asString , ' bytes; refine the query to narrow the result)'
]

{ #category : 'accessing' }
McpContentItem >> type [

	^ type
]

{ #category : 'accessing' }
McpContentItem >> type: anObject [

	type := anObject
]

{ #category : 'accessing' }
McpContentItem >> uri [

	^ uri
]

{ #category : 'accessing' }
McpContentItem >> uri: anObject [

	uri := anObject
]
