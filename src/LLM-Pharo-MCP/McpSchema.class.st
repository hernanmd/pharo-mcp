"
I represent a JSON schema used by MCP objects.

"
Class {
	#name : 'McpSchema',
	#superclass : 'Object',
	#instVars : [
		'type',
		'properties',
		'required',
		'description',
		'items',
		'enum'
	],
	#category : 'LLM-Pharo-MCP-Ressources',
	#package : 'LLM-Pharo-MCP',
	#tag : 'Ressources'
}

{ #category : 'instance creation' }
McpSchema class >> array: itemSchema [

	^ self new
		  type: 'array';
		  items: itemSchema;
		  yourself
]

{ #category : 'instance creation' }
McpSchema class >> boolean [

	^ self new
		  type: 'boolean';
		  yourself
]

{ #category : 'instance creation' }
McpSchema class >> boolean: aDescription [

	^ self new
		  type: 'boolean';
		  description: aDescription;
		  yourself
]

{ #category : 'instance creation' }
McpSchema class >> enum: values [

	^ self new
		  type: 'string';
		  enum: values;
		  yourself
]

{ #category : 'instance creation' }
McpSchema class >> integer [

	^ self new
		  type: 'integer';
		  yourself
]

{ #category : 'instance creation' }
McpSchema class >> integer: aDescription [

	^ self new
		  type: 'integer';
		  description: aDescription;
		  yourself
]

{ #category : 'instance creation' }
McpSchema class >> number [

	^ self new
		  type: 'number';
		  yourself
]

{ #category : 'instance creation' }
McpSchema class >> number: aDescription [

	^ self new
		  type: 'number';
		  description: aDescription;
		  yourself
]

{ #category : 'instance creation' }
McpSchema class >> object: propertyAssociations [
	"Create an object schema from an array of property name -> McpSchema associations"

	| props |
	props := OrderedDictionary new.
	propertyAssociations do: [ :assoc | props at: assoc key put: assoc value ].
	^ self new
		  type: 'object';
		  properties: props;
		  yourself
]

{ #category : 'instance creation' }
McpSchema class >> object: propertyAssociations required: requiredNames [
	"Create an object schema with required properties"

	^ (self object: propertyAssociations)
		  required: requiredNames;
		  yourself
]

{ #category : 'instance creation' }
McpSchema class >> string [

	^ self new
		  type: 'string';
		  yourself
]

{ #category : 'instance creation' }
McpSchema class >> string: aDescription [

	^ self new
		  type: 'string';
		  description: aDescription;
		  yourself
]

{ #category : 'converting' }
McpSchema >> asDictionary [

	| dict |
	dict := OrderedDictionary new.
	dict at: 'type' put: type.
	description ifNotNil: [ dict at: 'description' put: description ].
	properties ifNotNil: [
		| propsDict |
		propsDict := OrderedDictionary new.
		properties keysAndValuesDo: [ :k :v |
			propsDict at: k put: v asDictionary ].
		dict at: 'properties' put: propsDict ].
	required ifNotNil: [ dict at: 'required' put: required asArray ].
	items ifNotNil: [ dict at: 'items' put: items asDictionary ].
	enum ifNotNil: [ dict at: 'enum' put: enum asArray ].
	^ dict
]

{ #category : 'accessing' }
McpSchema >> description [

	^ description
]

{ #category : 'accessing' }
McpSchema >> description: anObject [

	description := anObject
]

{ #category : 'accessing' }
McpSchema >> enum [

	^ enum
]

{ #category : 'accessing' }
McpSchema >> enum: anObject [

	enum := anObject
]

{ #category : 'accessing' }
McpSchema >> items [

	^ items
]

{ #category : 'accessing' }
McpSchema >> items: anObject [

	items := anObject
]

{ #category : 'accessing' }
McpSchema >> properties [

	^ properties
]

{ #category : 'accessing' }
McpSchema >> properties: anObject [

	properties := anObject
]

{ #category : 'accessing' }
McpSchema >> required [

	^ required
]

{ #category : 'accessing' }
McpSchema >> required: anObject [

	required := anObject
]

{ #category : 'accessing' }
McpSchema >> type [

	^ type
]

{ #category : 'accessing' }
McpSchema >> type: anObject [

	type := anObject
]

{ #category : 'validation' }
McpSchema >> validate: aValue [
	"Answer an Array of human-readable violation strings for aValue against this schema.
	 An empty array means aValue is valid. This is a pragmatic JSON-Schema subset validator:
	 it covers type, required, enum and recursion into object properties and array items.
	 It does NOT implement format/minimum/maximum/pattern constraints."

	| violations |
	violations := OrderedCollection new.
	self validate: aValue into: violations path: ''.
	^ violations asArray
]

{ #category : 'validation' }
McpSchema >> validate: aValue into: violations path: path [
	self validateTypeOf: aValue into: violations path: path.
	(enum notNil and: [ (enum includes: aValue) not ]) ifTrue: [
		violations add: path , ' is not one of the allowed enum values' ].
	(type = 'object' and: [ aValue isKindOf: Dictionary ]) ifTrue: [
		required ifNotNil: [
			required do: [ :name |
				(aValue includesKey: name) ifFalse: [
					violations add: path , ' is missing required property ' , name asString ] ] ].
		properties ifNotNil: [
			properties keysAndValuesDo: [ :name :schema |
				(aValue includesKey: name) ifTrue: [
					schema validate: (aValue at: name) into: violations path: path , name asString ] ] ] ].
	(type = 'array' and: [ aValue isKindOf: SequenceableCollection ]) ifTrue: [
		items ifNotNil: [
			aValue doWithIndex: [ :each :index |
				items validate: each into: violations path: path , '[' , index asString , ']' ] ] ]
]

{ #category : 'validation' }
McpSchema >> validateTypeOf: aValue into: violations path: path [
	type ifNil: [ ^ self ].
	type = 'object' ifTrue: [
		(aValue isKindOf: Dictionary) ifFalse: [
			violations add: path , ' must be an object' ]. ^ self ].
	type = 'array' ifTrue: [
		(aValue isKindOf: SequenceableCollection) ifFalse: [
			violations add: path , ' must be an array' ]. ^ self ].
	type = 'string' ifTrue: [
		(aValue isString) ifFalse: [ violations add: path , ' must be a string' ]. ^ self ].
	type = 'boolean' ifTrue: [
		(aValue = true or: [ aValue = false ]) ifFalse: [ violations add: path , ' must be a boolean' ]. ^ self ].
	type = 'integer' ifTrue: [
		(aValue isInteger) ifFalse: [ violations add: path , ' must be an integer' ]. ^ self ].
	type = 'number' ifTrue: [
		(aValue isNumber) ifFalse: [ violations add: path , ' must be a number' ]. ^ self ]
]
