# Vancouver review work

Lean Canadian Law Vancouver source and rule review artifacts for the registered Vancouver blocks and their national prerequisites. The source notes and selected Lean predicates were refreshed, including the provincial/municipal building-code date split, VBBL 14576, energy paths, tree law amendment, heritage procedure, and C-2A schedule. The central task ledger controls acceptance and site publication; this repository does not claim an accepted layer until the matching central record exists.

## Review order

The [captured catalog](docs/claim-catalog.json) is from central `main`; the [accepted review ledger](docs/regional-reviews.json) is from the trusted `regional-approvals` branch. Their exact revisions are recorded separately in [snapshot.json](docs/snapshot.json). Run `python3 status.py` to inspect the dependency graph.

1. Both national blocks, `nbc-part9-spatial-separation` and `nbc-part3-fire-protection`, are accepted through all four layers.
2. Complete `bc-building-code-2024` and `van-vbbl-egress`; their Text work is now in progress.
3. Complete `van-zoning-density` after BC applicability and egress.
4. Complete `van-trees-9958`, `van-energy-step` and `van-heritage` after zoning and the earlier prerequisites.

Each block requires Text, Rules, Logic and Meaning in order. The snapshot now records the complete accepted national prerequisites and leaves BC Building Code and the four Vancouver municipal blocks at their actual incomplete state.

## Files and checks

Each `contributions/<id>/` directory contains four Markdown drafts. The national drafts were copied from the existing municipal prerequisite work at `municipal-prerequisites-work/contributions/` and retain their original qualifications. Vancouver and BC drafts are hand-maintained against the cited official sources and `VancouverReview.lean`.

Run `python3 check_reviews.py` in this directory to compile any embedded Lean examples and build the standalone model with Lean 4.23.0. The integrated predicates and boundary examples are in `VancouverReview.lean`.

## Acceptance and limitations

The local models check selected provisions and boundary cases. They do not establish complete code, citywide zoning or permit compliance. The C-2A model is limited to that district; the egress, energy, tree and heritage models do not encode every provision/schedule or every discretionary decision. The City source pages and linked PDFs are identified in the Text drafts. Municipal PDF downloads were blocked by the host, so no local byte fingerprints are asserted.

The central workflow requires a matching claim, the correct artifact, an accepted merge and a receipt in its live ledger. The project owner has waived the separate reviewer for the scoped work; that waiver does not remove source, sequencing or exact-revision checks. The site reads the published site-data branch, so local edits do not claim completion there.
