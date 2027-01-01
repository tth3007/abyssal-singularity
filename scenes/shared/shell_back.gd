class_name ShellBack
extends RefCounted
## Keep auto-quit disabled while a subpage is open, even when a dialog is dismissed.
var _locked := false
var _previous := true


func sync(shell: Variant) -> void:
	var lock: bool = shell._section in ["settings", "soul_shop", "awakening", "singularity"]
	if lock == _locked or (not lock and shell._dialog.is_open()):
		return
	_locked = lock
	if lock:
		_previous = shell.get_tree().is_quit_on_go_back()
		shell.get_tree().set_quit_on_go_back(false)
	else:
		shell.get_tree().set_quit_on_go_back(_previous)


func close(shell: Variant) -> bool:
	# StatPopover owns Back when open; also avoid consuming the same native Back
	# via the deferred SessionDialogs callback after the popover closes.
	if shell._stat_popover.visible or shell._stat_popover._back_frame == Engine.get_process_frames():
		return false
	if shell._close_talent():
		return true
	if shell._section in ["settings", "soul_shop", "awakening", "singularity"]:
		shell._open("runes")
		return true
	return false
