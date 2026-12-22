extends Node2D

const FAN_RADIUS := 400.0
const ANGLE_STEP := 8.0
const HOVER_LIFT := 40.0
const HOVER_TIME := 0.12

var playerHand: Array[Card] = [] #ur deck
var _base_positions: Dictionary[Card, Vector2] = {} #positions in the game ui
var _tweens: Dictionary[Card, Tween] = {} #animations saved w each card

func _ready() -> void:
	playerHand.clear()
	for i in 6:
		playerHand.append(Card.random())
	setupCards()

func setupCards() -> void:
	var count := playerHand.size()
	if count == 0:
		return #obv return if hand is empty 

	var screen_bounds := get_viewport().get_visible_rect().size #size of the screen
	var pivot := Vector2(screen_bounds.x / 2.0, screen_bounds.y - 150.0 + FAN_RADIUS)
	#^^setting cards to the center of the screen (/2.0) and 150 pixels up from the bottom plus radius

	for i in count:
		var card := playerHand[i]
		if card.get_parent() == null:
			add_child(card)
			card.mouse_entered.connect(_on_card_hovered.bind(card)) #calls for hover and unhover see functions below
			card.mouse_exited.connect(_on_card_unhovered.bind(card))

		#math i found for rotating cards into a fan
		card.pivot_offset = card.size / 2.0
		var angle := (i - (count - 1) / 2.0) * ANGLE_STEP
		var center_pos := pivot + Vector2.UP.rotated(deg_to_rad(angle)) * FAN_RADIUS
		var base_pos := center_pos - card.pivot_offset

		card.rotation_degrees = angle
		card.position = base_pos
		card.z_index = 0 #e.g. layers like if one card should appear on top of another

		_base_positions[card] = base_pos

func _on_card_hovered(card: Card) -> void:
	if not _base_positions.has(card):
		return
	#card.z_index = 100
	var target := _base_positions[card] + Vector2.UP.rotated(card.rotation) * HOVER_LIFT
	#get the card base pos, plus a unit vector up, rotated by the cards rotation with magnitude hover_lift
	_tween_card_to(card, target)

func _on_card_unhovered(card: Card) -> void:
	if not _base_positions.has(card):
		return
	card.z_index = 0
	_tween_card_to(card, _base_positions[card])

#tweening is like just a smooth transition from one position to another
func _tween_card_to(card: Card, target: Vector2) -> void:
	if _tweens.has(card) and _tweens[card].is_valid():
		_tweens[card].kill()

	var tween := create_tween()
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(card, "position", target, HOVER_TIME)
	_tweens[card] = tween
