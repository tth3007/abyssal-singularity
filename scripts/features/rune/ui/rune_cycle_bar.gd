class_name RuneCycleBar
extends HBoxContainer

var bar: CosmicProgress
var remaining: Label
var read_remainder: Callable
var _phase := 0.0
var _period := INF
var _fill_rate := 0.0
var _seconds_at_commit := -1.0
var _reduced_motion := false
var _shown_tenths := -2


func _ready() -> void:
	# Read the clock after GameManager has drained and published the frame's commits.
	process_priority = 1
	set_process(false)
	visibility_changed.connect(_sync_processing)
	add_theme_constant_override(&"separation", 8)
	bar = CosmicProgress.new()
	bar.max_value = 1.0
	bar.custom_minimum_size.y = 8
	bar.size_flags_horizontal = SIZE_EXPAND_FILL
	bar.size_flags_vertical = SIZE_SHRINK_CENTER
	add_child(bar)
	remaining = UiParts.label("", 13)
	remaining.custom_minimum_size.x = 48
	remaining.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(remaining)


func refresh(phase: float, timing: Dictionary, tint: Color,
		active: bool, reduced_motion: bool) -> void:
	_phase = phase
	_period = timing.get("period", INF)
	_seconds_at_commit = timing.get("committed_remaining", -1.0) if active else -1.0
	_fill_rate = fill_rate(_phase, _period, _seconds_at_commit, timing.get("step", 0.0))
	_reduced_motion = reduced_motion
	if bar.tint != tint:
		bar.tint = tint
		bar.queue_redraw()
	bar.accessibility_name = tr("stat.cycle")
	# Refresh translated captions even when the displayed number stays the same.
	_shown_tenths = -2
	_sync_processing()
	if is_processing():
		_update_from_clock()
	else:
		var snapshot_remaining: float = timing.get("remaining", _seconds_at_commit)
		_render(_seconds_at_commit - snapshot_remaining)


func _sync_processing() -> void:
	var enabled := is_visible_in_tree() and _seconds_at_commit > 0.0 and read_remainder.is_valid()
	set_process(enabled)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		set_process(false)


func _process(_delta: float) -> void:
	_update_from_clock()


func _update_from_clock() -> void:
	var remainder: float = read_remainder.call()
	if remainder < 0.0:
		set_process(false)
		return
	_render(remainder)


func _render(remainder: float) -> void:
	var fraction := display_phase(_phase, _period, _seconds_at_commit, _fill_rate, remainder, _reduced_motion)
	if bar.value != fraction:
		bar.display_fraction(fraction)
	var tenths := -1
	if _seconds_at_commit >= 0.0:
		tenths = maxi(1, ceili((_seconds_at_commit - remainder) * 10.0 - 0.00000001))
	if tenths == _shown_tenths:
		return
	_shown_tenths = tenths
	var full := tr("status.not_producing")
	if tenths >= 0:
		var value := UiParts.localized_decimal("%.1f" % (tenths / 10.0))
		remaining.text = tr("rune.cycle_short") % value
		full = tr("rune.cycle_seconds") % value
	else:
		remaining.text = full
	bar.accessibility_description = full
	remaining.accessibility_name = full


static func fill_rate(phase: float, period: float, committed_remaining: float, step: float) -> float:
	var rate := 1.0 / period
	if committed_remaining > 0.0 and committed_remaining <= step:
		# Spread the final fractional step up to the authoritative wrap.
		rate = minf(rate, (1.0 - phase) / committed_remaining)
	return rate


static func display_phase(phase: float, period: float, committed_remaining: float,
		rate: float, remainder: float, reduced_motion: bool) -> float:
	if period <= 1.0:
		return 1.0
	if committed_remaining > 0.0 and not reduced_motion:
		return minf(0.9999999999999999, phase + remainder * rate)
	return phase
