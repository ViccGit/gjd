class_name Card extends Control

enum Suit {SPADES, HEARTS, DIAMONDS, CLUBS}

const CARD_SCENE: PackedScene = preload("res://scenes/card.tscn")

var value: int = 1
var suit: Suit = Suit.SPADES

@onready var nLabel: Label = %NumberLabel
@onready var sLabel: Label = %SuitLabel

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	for child in get_children():
		if child is Control:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pivot_offset = size / 2.0
	
	if nLabel.label_settings != null:
		nLabel.label_settings = nLabel.label_settings.duplicate()
	if sLabel.label_settings != null:
		sLabel.label_settings = sLabel.label_settings.duplicate()
	
	refresh()

static func random() -> Card:
	var card: Card = CARD_SCENE.instantiate() as Card
	card.value = randi_range(1, 13)
	card.suit = Suit.values().pick_random() as Suit
	return card

func refresh() -> void:
	match value:
		1:
			nLabel.text = "A"
		11:
			nLabel.text = "J"
		12:
			nLabel.text = "Q"
		13:
			nLabel.text = "K"
		_:
			nLabel.text = str(value)

	match suit:
		Suit.SPADES:
			sLabel.text = "♠"
			color(0)
		Suit.HEARTS:
			sLabel.text = "♥"
			color(1)
		Suit.DIAMONDS:
			sLabel.text = "♦"
			color(1)
		Suit.CLUBS:
			sLabel.text = "♣"
			color(0)

func color(c: int) -> void:
	if (c == 1):
		var redColor = Color(0.49, 0.0, 0.163, 1.0)
		nLabel.label_settings.font_color = redColor
		sLabel.label_settings.font_color = redColor
	else:
		var blackColor = Color("250738")
		nLabel.label_settings.font_color = blackColor
		sLabel.label_settings.font_color = blackColor
