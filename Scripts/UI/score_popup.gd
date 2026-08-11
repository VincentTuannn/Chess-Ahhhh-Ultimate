# score_popup.gd
# Floating score text that flies upward and fades out (Balatro-style).

class_name ScorePopup
extends Control

static func spawn(parent: Node, pos: Vector2, chips: int, mult: float, total: int):
	var popup = ScorePopup.new()
	popup.position = pos
	popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(popup)
	popup._animate(chips, mult, total)

func _animate(chips: int, mult: float, total: int):
	var label = Label.new()
	label.text = "+%d × %.1f = %d" % [chips, mult, total]
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(-80, 0)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)

	# Fly up + fade out
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(label, "position:y", -60.0, 1.2).set_ease(Tween.EASE_OUT)
	tw.tween_property(label, "modulate:a", 0.0, 1.2).set_delay(0.5)
	tw.chain().tween_callback(queue_free)
