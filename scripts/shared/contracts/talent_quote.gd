class_name TalentQuote
extends ProgressionResult

var action: String
var id: String
var ts: int
var revision: int


func _init(code: Code, command: String = "", target: String = "", cycle: int = 0, rev: int = 0) -> void:
	super(code)
	action = command
	id = target
	ts = cycle
	revision = rev


func matches(other: TalentQuote) -> bool:
	return ok and other.ok and action == other.action and id == other.id \
		and ts == other.ts and revision == other.revision
