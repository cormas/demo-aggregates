"
DemoAggregatesModel represents a landscape with trees and groves that expands.
"
Class {
	#name : 'DAggregatesModel',
	#superclass : 'CMAbstractModel',
	#category : 'DemoAggregates-Model',
	#package : 'DemoAggregates-Model'
}

{ #category : 'as yet unclassified' }
DAggregatesModel class >> aboutThisModel [

	^ ''
]

{ #category : 'model - metadata' }
DAggregatesModel class >> modelName [ 
^'Demo aggregates'
]

{ #category : 'as yet unclassified' }
DAggregatesModel class >> prefix [

	^ 'DA'
]

{ #category : 'aggregates' }
DAggregatesModel >> buildForests [
	"Release all the groves, then creates the Aggregates from trees. Each aggregate must be bigger than 2 cells"

	self releaseAggregateType: DAGrove.
	self
		createAggregates: DAGrove
		from: DAPlot
		verifying: [ :aCell | aCell tree ]
		minimumSize: 2.
		
	(self @@ DAGrove) do: [ :agg | "self spaceModel meanCompactness: DAGrove"
		agg initNeighbourhood ]
]

{ #category : 'aggregates' }
DAggregatesModel >> buildSmallForests [
	"Create the Aggregates from trees. Each aggregate must be bigger than 2 cells and not belonging to an existing grove"

	self
		createAggregates: DAGrove
		from: DAPlot
		verifying: [ :aCell | aCell tree and: [ aCell belongsToGrove not ] ]
		minimumSize: 2.
	self groves do: [ :agg |
		agg initNeighbourhood ]
]

{ #category : 'charts' }
DAggregatesModel >> chartGroveSizes [
	"How large is a grove on average, and how large are all the surrounds of the groves?"

	<chart>
	^ CMChart new
		  title: 'Size of the groves';
		  yTitle: 'Number of cells';
		  add: (CMLineSeries new x: #currentTimeStep y: #grovesAverageSize;
				   label: 'Average size of the groves';
				   color: (Color fromHexString: 'FF9900');
				   yourself);
		  add: (CMLineSeries new x: #currentTimeStep y: #totalSurrounds;
				   label: 'Size of the groves'' surrounds';
				   color: (Color fromHexString: '3498DB');
				   yourself);
		  yourself
]

{ #category : 'charts' }
DAggregatesModel >> chartGroves [
	"How many groves are there?"

	<chart>
	^ CMChart new
		  title: 'Groves';
		  yTitle: 'Number of groves';
		  add: (CMLineSeries new x: #currentTimeStep y: #nbOfGroves;
				   label: 'Number of groves';
				   color: (Color fromHexString: '00B44C');
				   yourself);
		  yourself
]

{ #category : 'accessing' }
DAggregatesModel >> groves [

	^ self @@ DAGrove
]

{ #category : 'probes' }
DAggregatesModel >> grovesAverageSize [

	<probe>
	^ (self groves collect: [ :each | each size ]) average
]

{ #category : 'init' }
DAggregatesModel >> initForest [
	"1st init: just creates a grid with some trees"

	<init>
	self
		createGridNumberOfRows: 20
		numberOfColumns: 20
		neighbourhood: 4
		closed: true.
	(self pickRandomCells: (self cells size / 5) rounded) do: #beTree.
	self buildForests
]

{ #category : 'init' }
DAggregatesModel >> initSquareForests [
	"3rd init: just creates a grid and divided it by 3 x 5 aggregates"

	"creates the grid"

	<init>
	self
		createGridNumberOfRows: 20
		numberOfColumns: 20
		neighbourhood: 4
		closed: true.
	"creates 15 regular aggregates"
	self
		createAggregates: DAGrove
		horizontalDividers: 5
		verticalDividers: 3.
	"set some trees"
	(self pickRandomCells: (self cells size / 15) rounded) do: #beTree.
	self groves first beTree.
	(self groves at: 8) beTree.
	self groves last beTree.
	"Remove previous aggregates and creates the groves"
	self buildForests
]

{ #category : 'probes' }
DAggregatesModel >> nbOfGroves [

	<probe>
	^ self groves size
]

{ #category : 'perspectives' }
DAggregatesModel >> perspectiveFilledGroves [
	"Show each grove as one solid shape over its plots"

	<perspective>
	^ CMPerspective new show: DAGrove as: #aspectFilled:
]

{ #category : 'control' }
DAggregatesModel >> stepMerge [
	"Each cell has a small probability of changing its state. 
	Then each grove expands on 10% of its external cells. 
	Then, the existing aggregates are sorted from the biggest to the smallest, then each one updates its components: may integrate a smaller ones in contact (merging) or be eaten by biggers.
	Finally the scheduler checks for new groves that have been born not in contact to the previous ones "

	<control>
	self askInOrder: DAPlot toDo: [ :c | c changeState ].
	self askInOrder: self groves toDo: [ :a | a expand ].
	
	self buildSmallForests.
	
	self
		askInOrder:
			(self groves asSortedCollection: [ :a :b | a size > b size ])
		toDo: #mergeWithNeighbours
]

{ #category : 'control' }
DAggregatesModel >> stepRebuild [
	"Each cell has a small probability of changing its state. 
	Then each grove expands on 10% of its external cells. 
	Finally, the aggregates are rebuilt"

	<control>
	self askInOrder: DAPlot toDo: [ :c | c changeState ].
	self askInOrder: self groves toDo: [ :a | a expand ].
	self buildForests
]

{ #category : 'probes' }
DAggregatesModel >> totalSurrounds [

	<probe>
	^ (self groves collect: [ :each | each surroundSize ]) sum
]
