"""Compile embedded review examples using the pinned Lean toolchain."""
from pathlib import Path
import re
import subprocess
import tempfile

root = Path(__file__).resolve().parent
contributions = root / "Contributions"
for folder in sorted(contributions.iterdir()):
    chunks = []
    for stage in ("logic", "meaning"):
        body = (folder / (stage + ".md")).read_text()
        chunks.extend(re.findall(r"^```lean\s*\n(.*?)^```\s*$", body, re.M | re.S))
    if not chunks:
        continue
    with tempfile.TemporaryDirectory() as temp:
        path = Path(temp) / "Review.lean"
        path.write_text("import Lean\n\n" + "\n\n".join(chunks))
        subprocess.run(["lean", str(path)], cwd=root, check=True)
    print("Checked", folder.name, flush=True)
subprocess.run(["lake", "build", "VancouverReview"], cwd=root, check=True)
