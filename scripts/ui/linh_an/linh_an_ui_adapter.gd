class_name LinhAnUIAdapter
extends RefCounted

## Inject read-only view of the domain and dispatch intents. In production R4
## owns the mutations and atomic save; the view has no direct apply_* calls.
var config: LinhAnConfig
var _snapshot: Callable
var _quote: Callable
var _intent: Callable
var _mode := 1
var _quoted_seal := 0


func _init(definitions: LinhAnConfig, snapshot_provider: Callable,
		quote_provider: Callable, intent_sink: Callable) -> void:
	config = definitions
	_snapshot = snapshot_provider
	_quote = quote_provider
	_intent = intent_sink


func snapshot() -> LinhAnState:
	var state := _snapshot.call() as LinhAnState
	if state != null:
		_mode = state.buy_mode
	return state


func mode() -> int:
	return _mode


func quote(action: String, id: String = "", selection: int = 1) -> LinhAnQuote:
	var result := _quote.call(action, id, selection) as LinhAnQuote
	if action == "unlock" and result != null:
		_quoted_seal = result.seal
	return result


func dispatch(action: String, id: String = "", selection: int = 0) -> bool:
	# Existing rows send the buy mode. Unlock instead needs the displayed seal.
	if action == "unlock":
		selection = _quoted_seal
	return bool(_intent.call(action, id, selection))


## Exclude phase from the quote-refresh key. A progress bar tick is not an
## economic change and must not invalidate MAX or exchange quote computation.
func fingerprint(state: LinhAnState) -> String:
	var keys := PackedStringArray([state.essence.serialize(), str(mode()), str(state.percent), str(state.keep)])
	keys.append(state.focused_id)
	keys.append(str(state.broken_seals))
	for definition in config.sigils:
		var row := state.sigils[definition.id]
		keys.append(str(row.level))
		keys.append(str(row.claimed))
		keys.append(str(row.ascensions))
		keys.append(row.stones.serialize())
	return "|".join(keys)
