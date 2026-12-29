"""Show acceptance and prerequisite status from the captured central ledger."""
from pathlib import Path
import json

root = Path(__file__).resolve().parent / "docs"
catalog = json.loads((root / "claim-catalog.json").read_text())
reviews = json.loads((root / "regional-reviews.json").read_text())
levels = ("text", "rules", "logic", "meaning")
seen, visiting, ordered = set(), set(), []

def visit(key):
    if key in visiting:
        raise ValueError(f"Dependency cycle at {key}")
    if key in seen:
        return
    visiting.add(key)
    for dep in catalog[key]["requires"]:
        visit(dep)
    visiting.remove(key)
    seen.add(key)
    ordered.append(key)

for key in ("van-vbbl-egress", "van-zoning-density", "van-trees-9958",
            "van-energy-step", "van-heritage"):
    visit(key)
for key in ordered:
    accepted = reviews.get(key, {})
    count = 0
    for level in levels:
        if not accepted.get(level):
            break
        count += 1
    blockers = [d for d in catalog[key]["requires"]
                if not all(reviews.get(d, {}).get(l) for l in levels)]
    next_step = "complete" if count == 4 else levels[count]
    print(f"{key}: {count}/4, next {next_step}" +
          (f", blocked by {', '.join(blockers)}" if blockers else ""))
