@abstract
class_name TimeSource
extends RefCounted

## Monotonic milliseconds within this process. Never persist this value.
@abstract func ticks_ms() -> int

## Unix time in whole UTC seconds. May jump forwards or backwards.
@abstract func utc_seconds() -> int

## UTC boundary for saves, independent from foreground ticks.
@abstract func utc_ms() -> int
