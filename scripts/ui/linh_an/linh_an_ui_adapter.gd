class_name LinhAnUIAdapter
extends RefCounted

## Inject read-only view of the domain and dispatch intents. In production R4
## owns the mutations and atomic save; the view has no direct apply_* calls.
var config: LinhAnConfig
var _snapshot: Callable
var _quote: Callable
var _intent: Callable
var _read_mode: Callable


func _init(definitions: LinhAnConfig, snapshot_provider: Callable,
		quote_provider: Callable, intent_sink: Callable, mode_provider: Callable) -> void:
	config = definitions
	_snapshot = snapshot_provider
	_quote = quote_provider
	_intent = intent_sink
	_read_mode = mode_provider


func snapshot() -> LinhAnState:
	return _snapshot.call() as LinhAnState


func mode() -> int:
	return int(_read_mode.call())


func quote(action: String, id: String = "", selection: int = 1) -> LinhAnQuote:
	return _quote.call(action, id, selection) as LinhAnQuote


func dispatch(action: String, id: String = "", selection: int = 0) -> bool:
	return bool(_intent.call(action, id, selection))


## Exclude phase from the quote-refresh key. A progress bar tick is not an
## economic change and must not invalidate MAX or exchange quote computation.
func fingerprint(state: LinhAnState) -> String:
	var keys := PackedStringArray([state.essence.serialize(), str(mode()), str(state.percent), str(state.keep)])
	for definition in config.sigils:
		var row := state.sigils[definition.id]
		keys.append(str(row.level))
		keys.append(str(row.ascensions))
		keys.append(row.stones.serialize())
	return "|".join(keys)
