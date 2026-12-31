"""Replay manual-buy policies on Core V2 JSON and emit checkpoints for Godot parity."""

import argparse
from dataclasses import dataclass
from decimal import Decimal, localcontext
import json
from pathlib import Path

MICROS = 1_000_000
HORIZON_SECONDS = 3600
POLICIES = {
    "active": 2,
    "check_in": 30,
    "blood_first": 5,
}
CANDIDATES = {
    "baseline": {},
    "lower_power_growth": {"economy": {"power_growth": "1.05"}},
    "higher_growth": {"economy": {"cost_growth": 1.17}},
    "later_rebirth": {"cycle_rebirth": {"first_threshold": "1e15"}},
}


def read_data(root, path, changes):
    data = json.loads((root / f"{path}.json").read_text())
    data.update(changes.get(Path(path).name, {}))
    return data


@dataclass
class Rune:
    id: str
    period_us: int
    unlock_cost: Decimal
    base_cost: Decimal
    base_power: Decimal
    level: int = 1
    ascension: int = 0
    phase_us: int = 0
    mastery: int = 0
    unlocked: bool = False
    power: Decimal = Decimal(1)

    @classmethod
    def from_json(cls, data):
        power = Decimal(data["base_power"])
        return cls(data["id"], int(Decimal(str(data["base_period"])) * MICROS),
                   Decimal(data["unlock_cost"]), Decimal(data["base_upgrade_cost"]),
                   power, unlocked=data["id"] == "blood", power=power)

    def checkpoint(self):
        return [self.unlocked, self.level, self.ascension, self.mastery,
                str(self.power), self.phase_us / self.period_us]


class Run:
    def __init__(self, root, candidate):
        changes = CANDIDATES[candidate]
        self.economy = read_data(root, "config/economy", changes)
        self.ascension = read_data(root, "progression/ascension", changes)
        gates = read_data(root, "progression/cycle_rebirth", changes)
        self.threshold = Decimal(gates.get("first_threshold", gates["gates"][0]["threshold"]))
        self.step = Decimal(str(read_data(root, "config/game_config", changes)["tick_seconds"]))
        self.speed_per_level = Decimal(str(self.economy["speed_per_level"]))
        self.growth = Decimal(str(self.economy["cost_growth"]))
        self.multiplier = Decimal(str(self.economy["base_multiplier"]))
        self.exponent = Decimal(str(self.economy["base_exponent"]))
        self.power_growth = Decimal(self.economy["power_growth"])
        self.ascension_gain = Decimal(self.ascension["ascension_gain_factor"])
        self.ascension_cost = Decimal(self.ascension["ascension_cost_factor"])
        definitions = read_data(root, "runes/runes", changes)["runes"]
        self.runes = [Rune.from_json(row) for row in definitions]
        assert self.runes[0].id == "blood", "Policies expect Blood first in the display order"
        self.balance = Decimal(0)
        self.milestones = {"blood": 0}

    def cap(self, rune):
        return self.ascension["max_level"] + self.ascension["ascension_level_bonus"] * rune.ascension

    def steps(self, rune):
        rank = rune.ascension
        return (rune.level - 1 + rank * (self.ascension["max_level"] - 1)
                + self.ascension["ascension_level_bonus"] * rank * (rank - 1) // 2)

    def buy_max(self, rune):
        first = rune.base_cost * self.growth ** self.steps(rune) * self.ascension_cost ** rune.ascension
        price, count = Decimal(0), 0
        maximum = self.cap(rune) - rune.level
        for _ in range(maximum):
            if price + first > self.balance:
                break
            price += first
            count += 1
            first *= self.growth
        if not count:
            return None
        self.balance -= price
        rune.level += count
        return ["buy", rune.id, "max", count]

    def decide(self, tick, policy):
        actions = []
        blood = self.runes[0]
        prioritize_blood = policy == "blood_first" and blood.ascension == 0
        if not prioritize_blood:
            for rune in self.runes[1:]:
                if not rune.unlocked and self.balance >= rune.unlock_cost:
                    self.balance -= rune.unlock_cost
                    rune.unlocked = True
                    self.milestones[rune.id] = tick
                    actions.append(["unlock", rune.id])
        for rune in self.runes:
            if not rune.unlocked:
                continue
            bought = self.buy_max(rune)
            if bought:
                actions.append(bought)
                self.milestones.setdefault("first_upgrade", tick)
        if blood.level == self.cap(blood) and blood.ascension == 0:
            self.milestones["blood_100"] = tick
            blood.level, blood.ascension, blood.phase_us = 1, 1, 0
            self.milestones["first_ascension"] = tick
            actions.append(["ascend", blood.id])
        for rune in self.runes:
            if rune.unlocked:
                rune.power = rune.base_power * self.power_growth ** self.steps(rune) * self.ascension_gain ** rune.ascension
        return actions

    def advance(self):
        unlocked = [rune for rune in self.runes if rune.unlocked]
        step_us = [self.step * MICROS * (1 + self.speed_per_level * self.steps(rune))
                   for rune in unlocked]
        raw = sum(rune.power * units / rune.period_us for rune, units in zip(unlocked, step_us)) / self.step
        self.balance += (raw * self.multiplier) ** self.exponent * self.step
        for rune, units in zip(unlocked, step_us):
            if units != int(units):
                raise ValueError("The simulator requires integral microsecond phase steps")
            cycles, rune.phase_us = divmod(rune.phase_us + int(units), rune.period_us)
            rune.mastery += cycles

    def trace(self, policy, seconds):
        interval = POLICIES[policy]
        steps_per_decision = int(Decimal(interval) / self.step)
        checkpoints = []
        last_tick = int(Decimal(seconds) / self.step)
        for tick in range(last_tick + 1):
            first_rebirth = (self.balance >= self.threshold and self.runes[0].ascension >= 1
                             and all(rune.unlocked for rune in self.runes) and "first_rebirth" not in self.milestones)
            if first_rebirth:
                self.milestones["first_rebirth"] = tick
            actions = self.decide(tick, policy) if tick % steps_per_decision == 0 else []
            if actions or first_rebirth or tick % int(Decimal(120) / self.step) == 0:
                checkpoints.append({
                    "tick": tick, "actions": actions, "balance": str(self.balance),
                    "runes": {rune.id: rune.checkpoint() for rune in self.runes},
                })
            if tick == last_tick or (self.runes[-1].unlocked and "first_rebirth" in self.milestones):
                break
            self.advance()
        return checkpoints


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--data", type=Path, default=Path("data"))
    parser.add_argument("--output", type=Path, help="Write the Godot parity trace to this path")
    parser.add_argument("--all-candidates", action="store_true", help="Measure hypothetical tuning too")
    args = parser.parse_args()
    traces = []
    with localcontext() as context:
        context.prec = 44
        candidates = CANDIDATES if args.all_candidates else ["baseline"]
        for candidate in candidates:
            for policy in POLICIES:
                run = Run(args.data, candidate)
                checkpoints = run.trace(policy, HORIZON_SECONDS)
                times = {name: float(ticks * run.step) for name, ticks in run.milestones.items()}
                print(candidate, policy, json.dumps(times), f"end Essence={run.balance:.3E}")
                traces.append({"candidate": candidate, "policy": policy,
                               "checkpoints": checkpoints, "milestones": run.milestones})
    if args.output:
        args.output.write_text(json.dumps(traces), encoding="utf-8")


if __name__ == "__main__":
    main()
