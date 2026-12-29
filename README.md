# Vancouver review work

Lean Canadian Law Vancouver source and rule review artifacts for the registered Vancouver blocks and their national prerequisites. The source notes and selected Lean predicates were refreshed, including the provincial/municipal building-code date split, VBBL 14576, energy paths, tree law amendment, heritage procedure, and C-2A schedule. The central task ledger controls acceptance and site publication; this repository does not claim an accepted layer until the matching central record exists.

## Review order

The [captured catalog](docs/claim-catalog.json) and [review ledger](docs/regional-reviews.json) come from the central repository at the commit recorded in [snapshot.json](docs/snapshot.json). Run `python3 status.py` to inspect the dependency graph.

1. Complete both national blocks, `nbc-part9-spatial-separation` and `nbc-part3-fire-protection`.
2. Complete `bc-building-code-2024` and `van-vbbl-egress` after the national blocks.
3. Complete `van-zoning-density` after BC applicability and egress.
4. Complete `van-trees-9958`, `van-energy-step` and `van-heritage` after zoning and the earlier prerequisites.

Each block requires Text, Rules, Logic and Meaning in order. The snapshot records one accepted layer for national Part 9 and no accepted layers for the other seven blocks. The website and central ledger remain unchanged.

## Files and checks

Each `contributions/<id>/` directory contains four Markdown drafts. The national drafts were copied from the existing municipal prerequisite work at `municipal-prerequisites-work/contributions/` and retain their original qualifications. Vancouver and BC drafts are hand-maintained against the cited official sources and `VancouverReview.lean`.

Run `python3 check_reviews.py` in this directory to compile any embedded Lean examples and build the standalone model with Lean 4.23.0. The integrated predicates and boundary examples are in `VancouverReview.lean`.

## Acceptance and limitations

The local models check selected provisions and boundary cases. They do not establish complete code, citywide zoning or permit compliance. The C-2A model is limited to that district; the egress, energy, tree and heritage models do not encode every provision/schedule or every discretionary decision. The City source pages and linked PDFs are identified in the Text drafts. Municipal PDF downloads were blocked by the host, so no local byte fingerprints are asserted.

The central workflow requires a matching claim, the correct artifact, review of the final PR head and an accepted merge. Existing drafts may require the independent Review track. The national drafts still call for comparison with pinned implementations. No independent approval or accepted merge is represented by these local files. The site cannot show completion until its review ledger records the required approvals.
