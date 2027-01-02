class_name OfflineRewardGrid
extends VBoxContainer
## Shared offline presentation. Reward entries are already-credited amounts;
## extending the grid never grants or calculates a resource.
var duration: OrnamentalTextSeparator
var frame: PanelContainer
var grid: GridContainer
var values: Array[Label] = []
var _entries: Array[Dictionary] = []


func _ready() -> void:
	add_theme_constant_override(&"separation", 8)
	duration = OrnamentalTextSeparator.new()
	duration.font_size = 13
	add_child(duration)
	frame = UiParts.page_frame(self)
	grid = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override(&"h_separation", 8)
	grid.add_theme_constant_override(&"v_separation", 4)
	UiParts.compact_inset(frame, Vector2(10, 8)).add_child(grid)
	grid.draw.connect(_draw_dividers)
	grid.sort_children.connect(grid.queue_redraw)
	grid.resized.connect(grid.queue_redraw)


func display(time: String, rewards: Array[Dictionary]) -> void:
	duration.label.text = time
	if _entries != rewards:
		for child: Node in grid.get_children():
			grid.remove_child(child)
			child.queue_free()
		values.clear()
		for reward: Dictionary in rewards:
			var cell := UiParts.row(grid, 4)
			cell.size_flags_horizontal = SIZE_EXPAND_FILL
			cell.custom_minimum_size.y = 36
			cell.alignment = BoxContainer.ALIGNMENT_CENTER
			cell.add_child(UiParts.icon(reward.icon, 24))
			var value := UiParts.label("", 14)
			value.clip_text = true
			value.size_flags_horizontal = SIZE_EXPAND_FILL
			value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			value.add_theme_color_override(&"font_color", Color("#c8f584"))
			cell.add_child(value)
			value.resized.connect(func() -> void: _fit(value, String(reward.key)))
			values.append(value)
		_entries = rewards.duplicate(true)
		grid.queue_redraw()
	for index: int in rewards.size():
		values[index].text = "+" + String(rewards[index].amount)
		_fit(values[index], String(rewards[index].key))


func _divider_segments() -> PackedVector2Array:
	var segments := PackedVector2Array()
	for index: int in range(1, grid.get_child_count(), 2):
		var left := grid.get_child(index - 1) as Control
		var right := grid.get_child(index) as Control
		var x := (left.position.x + left.size.x + right.position.x) * 0.5
		var top := maxf(left.position.y, right.position.y) + 3.0
		var bottom := minf(left.position.y + left.size.y, right.position.y + right.size.y) - 3.0
		if bottom > top:
			segments.append(Vector2(x, top))
			segments.append(Vector2(x, bottom))
	return segments


func _draw_dividers() -> void:
	var segments := _divider_segments()
	for index: int in range(0, segments.size(), 2):
		grid.draw_line(segments[index], segments[index + 1], Color("#674b7d"), 1.0, true)


func _fit(value: Label, key: String) -> void:
	UiParts.fit_text(value, value.text, 14)
	value.accessibility_name = tr(key) + " · " + value.text
	value.tooltip_text = value.accessibility_name
