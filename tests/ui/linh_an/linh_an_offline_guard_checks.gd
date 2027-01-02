extends RefCounted

## H5: the actual receipt button overlaps purchase rows at its right edge.
const Guard = preload("res://tests/ui/linh_an/linh_an_popup_guard_checks.gd")


func run(tree: SceneTree, check: Callable) -> void:
	var h := Guard.new()
	Input.emulate_touch_from_mouse = true
	Input.emulate_mouse_from_touch = true
	for dimensions: Vector2i in [Vector2i(720, 1280), Vector2i(720, 1600)]:
		tree.root.size = dimensions
		await tree.process_frame
		for offset: float in [0.0, 72.0]:
			for opened in range(1, 10):
				var label := "%s %d sigils offset %.0f" % [dimensions, opened, offset]
				var save := SaveFixture.new()
				var state := save.player()
				state.essence = BigDecimal.parse("100000000")
				for i in opened:
					state.sigils[save.config.sigils[i].id].level = 20
				check.call(save.seed_save(state), "H5 seed " + label)
				save.clock.wall += 3_600_000
				var main := await h._main(tree, save)
				var b := h._button(main.status._panel, "Nhận thưởng")
				check.call(main._waiting_offline and b != null and b.is_visible_in_tree(), "H5 receipt visible " + label)
				if b == null:
					main.free()
					save.cleanup()
					continue
				var point := tree.root.get_stretch_transform() * (b.get_global_rect().get_center()
					+ Vector2(offset, 0) * b.get_global_transform().get_scale())
				var credited := save.bytes()
				var writes := save.store.writes
				await h._tap(tree, point)
				check.call(not main._waiting_offline and not main.status.visible and save.bytes() == credited,
					"H5 acknowledge is display-only " + label)
				await h._tap(tree, point)
				check.call(save.bytes() == credited and save.store.writes == writes and not main.view._overlay.visible,
					"H5 second tap no purchase/save/reopen " + label)
				main.free()
				check.call(save.cleanup(), "H5 cleanup " + label)

		# Two receipts, both immediately acknowledgeable, then delayed purchase and modal open.
		var save := SaveFixture.new()
		var state := save.player()
		state.essence = BigDecimal.parse("10000")
		check.call(save.seed_save(state), "H5 queued receipt seed")
		save.clock.wall += 60_000
		var main := await h._main(tree, save)
		var first: LinhAnOfflineResult = main._current_receipt
		main.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		save.clock.wall += 60_000
		main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		await tree.process_frame
		await tree.process_frame
		check.call(main._current_receipt == first and main._receipt_queue.size() == 1, "H5 two receipts queued")
		var credited := save.bytes()
		var b := h._button(main.status._panel, "Nhận thưởng")
		await h._tap(tree, h._point(tree, b))
		check.call(main._waiting_offline and main._current_receipt != first and
			not main.view._close_guarded() and save.bytes() == credited, "H5 first receipt advances without close guard")
		b = h._button(main.status._panel, "Nhận thưởng")
		await h._tap(tree, h._point(tree, b))
		check.call(not main._waiting_offline and not main.status.visible and
			main.view._close_guarded() and save.bytes() == credited, "H5 final receipt arms guard without re-credit")
		OS.delay_msec(400)
		var q: LinhAnQuote = main.session.quote("upgrade", "kim", 1)
		await h._tap(tree, h._point(tree, main.view._rows[0]._button))
		check.call(save.committed().state.sigils.kim.level == 2 and
			save.committed().state.essence.compare(state.essence.subtract(q.cost)) == 0,
			"H5 deliberate purchase after guard")
		await h._tap(tree, h._point(tree, main.view._wallet_grid))
		check.call(main.view._exchange.visible, "H5 deliberate open after guard")
		main.free()
		check.call(save.cleanup(), "H5 queued receipt cleanup")
