class_name LinhAnStatusView
extends Control

## Real session's non-dismissable offline receipt or recovery screen.
signal retry_requested
signal exit_requested
signal acknowledged

const S = preload("res://scripts/ui/linh_an/linh_an_ui_skin.gd")
var _surface: Control
var _panel: Panel
var _dim: ColorRect
var _height := 0.0
var _generation := 0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_surface = Control.new()
	_surface.theme = preload("res://resources/themes/dark_fantasy.tres")
	add_child(_surface)
	_surface.clip_contents = true
	_dim = S.fill(_surface, Rect2(0, 0, 320, 568), Color(0.025, 0.014, 0.045, 0.88))
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(_layout)
	_layout()
	hide()


func _reset(height: float) -> Panel:
	_generation += 1
	if _panel != null:
		_panel.free()
	_height = height
	_panel = S.panel(_surface, Rect2(10, 0, 300, height))
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	show()
	_layout()
	return _panel


func _layout() -> void:
	if _surface == null or size.x <= 0 or size.y <= 0:
		return
	var scale_factor := size.x / 320.0
	_surface.scale = Vector2.ONE * scale_factor
	_surface.size = Vector2(320, size.y / scale_factor)
	_dim.size = _surface.size
	if _panel != null:
		_panel.position = Vector2(10, maxf(8, (_surface.size.y - _height) / 2))


func show_offline(result: LinhAnOfflineResult, config: LinhAnConfig) -> void:
	var height := minf(450, 133 + 32 * result.stones.size())
	var p := _reset(height)
	S.picture(p, preload("res://assets/ui/icons/offline_reward.svg"), Rect2(12, 10, 28, 28))
	S.label(p, "Thưởng offline", Rect2(48, 5, 204, 38), 15, S.INK, HORIZONTAL_ALIGNMENT_CENTER)
	S.rule(p, 43, 280, 10)
	@warning_ignore("integer_division")
	var seconds := result.elapsed_ms / 1000
	@warning_ignore("integer_division")
	var hours := seconds / 3600
	@warning_ignore("integer_division")
	var minutes := (seconds % 3600) / 60
	var elapsed := "%d giờ %d phút %d giây" % [hours, minutes, seconds % 60]
	S.label(p, elapsed, Rect2(12, 48, 276, 22), 11, S.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	var y := 72
	for definition in config.sigils:
		if not result.stones.has(definition.id):
			continue
		S.picture(p, S.texture("stones", definition.id), Rect2(23, y, 24, 27))
		S.label(p, definition.stone_short_vi, Rect2(54, y, 126, 28), 11)
		var amount := S.label(p, "+" + S.format_amount(result.stones[definition.id]),
			Rect2(181, y, 95, 28), 12, S.GREEN, HORIZONTAL_ALIGNMENT_RIGHT)
		amount.tooltip_text = result.stones[definition.id].serialize()
		S.rule(p, y + 30, 260, 20, false)
		y += 32
	var confirm := S.button(p, Rect2(73, height - 51, 154, 44), "Nhận thưởng", false, true)
	_connect_action(confirm, acknowledged)
	confirm.grab_focus()


func show_recovery(message: String, title := "Không thể mở game") -> void:
	var p := _reset(190)
	S.label(p, title, Rect2(15, 7, 270, 34), 15, S.RED, HORIZONTAL_ALIGNMENT_CENTER)
	S.rule(p, 44, 280, 10)
	var lines := message.split("\n")
	for i in range(lines.size()):
		S.label(p, lines[i], Rect2(12, 53 + i * 22, 276, 22), 11, S.INK, HORIZONTAL_ALIGNMENT_CENTER)
	S.label(p, "Dữ liệu đã lưu được giữ nguyên.", Rect2(12, 108, 276, 22), 10, S.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	var retry := S.button(p, Rect2(18, 138, 128, 44), "Thử lại", false, true)
	var exit := S.button(p, Rect2(154, 138, 128, 44), "Thoát", false, false)
	_connect_action(retry, retry_requested)
	_connect_action(exit, exit_requested)
	retry.grab_focus()


func _connect_action(button: Button, action: Signal) -> void:
	# Godot must finish the input event before changing/freeing the panel.
	# Stale queued taps from the retired panel must not acknowledge another receipt.
	var generation := _generation
	button.pressed.connect(func() -> void:
		if visible and generation == _generation:
			action.emit(), CONNECT_DEFERRED)
