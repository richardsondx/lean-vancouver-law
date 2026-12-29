"""Render review drafts from the source notes and the checked Lean model."""
from pathlib import Path
import json
import re

root = Path(__file__).resolve().parent
model = (root / "VancouverReview.lean").read_text()
items = {
"bc-building-code-2024": dict(
 title="BC Building Code 2024 applicability",
 sources="[Building Act, s. 2](https://www.bclaws.gov.bc.ca/civix/document/id/complete/statreg/15002) · [Vancouver Charter, s. 306](https://www.bclaws.gov.bc.ca/civix/document/id/complete/statreg/vanch_00_multi) · [BC 2024 code transition notice](https://news.gov.bc.ca/releases/2024HOUS0174-001510)",
 text="Building Act s. 2 excludes the City of Vancouver and specified mine buildings. Charter s. 306 authorizes city building bylaws. The provincial code and national model are distinct instruments. The City adopted the 2024 BC code with local provisions in VBBL 14343, generally effective 2025-09-15. Establish the permit date and transition facts before choosing an edition.",
 rules="Separate territorial applicability from technical content. For Vancouver, route building regulation to the applicable municipal bylaw. For other BC locations, establish whether the provincial regulation applies, then evaluate its transition provisions. Do not infer a national rule has direct legal force.",
 logic="Represent jurisdiction and edition selection separately. The date predicates in VancouverReview.lean model the general VBBL commencement and the seismic deferral window only. An in-stream extension requires a separate decision by the Chief Building Official.",
 code="def general2025Date", tests="20250914 precedes the general date and 20250915 reaches it. A 20260914 application falls in the seismic date window; 20260915 does not. These results alone do not select a legally applicable edition.",
 limits="No blanket determination for federal lands, mines, permit transitions or discretionary deferrals. The provincial code is a comparison baseline for Vancouver."),
"van-vbbl-egress": dict(
 title="Egress and fire separation changes",
 sources="[VBBL 2025, Book I, Volume 1](https://vancouver.ca/files/cov/vbbl-2025-volume-1-v2-01.pdf#page=286) · [NBC 2020 first printing](https://nrc-publications.canada.ca/eng/view/ft/?id=515340b5-f4e0-4798-be69-692e4ec423e8#page=290) · [City edition notice](https://vancouver.ca/your-government/vancouver-building-bylaw.aspx) · [Amendment 14576](https://bylaws.vancouver.ca/consolidated/14576.pdf)",
 text="Compare Division B 3.4.2.1 and 3.4.4.1 against NBC 2020 first printing, and check the 2025 local amendments. Both baseline and VBBL normally require two exits. The VBBL dwelling-unit waiver in 3.4.2.1.(4) references 3.3.4.4.(7) in addition to (1)–(4), whereas the 2020 NBC references (1)–(4). Amendment 14576, enacted 2026-01-20, adds 3.2.10 and changes the default two-exit rule in 3.4.2.1.(1). It also changes scissor-stair separation under 3.4.2.3.",
 rules="3.4.2.1.(3) adds an exterior doorway and 1.5 m maximum elevation condition for a B/C floor area using the single-exit permission, subject to (4). Test the preceding (2) conditions independently, including load, height, sprinkler status, area and travel distance. Under 3.4.4.1.(1)–(2), the exit separation normally follows the applicable floor assembly rating with a 45-minute minimum and need not exceed 120 minutes. Check the referenced exceptions first. Under 3.2.10, the single exterior exit route is limited to qualifying residential buildings of at most six storeys and 18 m, with per-floor unit, load and travel limits. Excluded uses and house forms remain outside this route. It requires NFPA 13 sprinklers throughout including balconies and decks, a fire alarm, and the specified exterior passageway and stair construction, separation, openness, weather protection and discharge. The 4.5 m scissor-stair separation permission in 3.4.2.3.(5) applies to wholly residential buildings up to six storeys and 600 m² in building area. Sentence (6) requires a barrier to continuous air leakage between the stairs.",
 logic="Use integer millimetres for the exterior doorway elevation and minutes for the separation rating. The rating function assumes the floor-assembly rating has been established and none of the exceptions in 3.4.4.1.(1) applies. The doorway predicate checks only the extra B/C condition. The ordinary exit separation rating in 3.4.4.1 is the same in the 2020 NBC and the 2025 VBBL passages reviewed. The table route includes the load, height, area and travel checks. The 14576 scope predicate checks the stated limits for 3.2.10.1. It does not establish construction compliance under 3.2.10.2 or permission to omit a second exit.",
 code="def exitSeparationMinutes", tests="Floor ratings of 30, 90 and 180 minutes yield 45, 90 and 120. An exterior doorway at 1500 mm passes the extra test, at 1501 mm it fails. A non-exterior doorway fails at either height.",
 limits="The model covers selected clauses. It does not encode all exit tables, the 2026 amendments or a full NBC-to-VBBL change inventory. The amendment’s full construction conditions and remaining clause comparison require review."),
"van-zoning-density": dict(
 title="Density, floor space ratio and height",
 sources="[By-law 3575 consolidated](https://bylaws.vancouver.ca/zoning/zoning-by-law-consolidated.pdf) · [C-2A district schedule, October 2026](https://bylaws.vancouver.ca/Zoning/zoning-by-law-district-schedule-c-2a.pdf#page=8) · [City zoning index](https://vancouver.ca/home-property-development/zoning-and-development-bylaw.aspx)",
 text="By-law 3575 operates through district schedules and general provisions. The selected C-2A schedule is dated October 2026. Section 3.1.1 distinguishes mixed-use tenure, hotel and other uses. Section 3.1.2 sets form and placement, including height measured from an established front property-line grade plane. Establish the actual district and applicable exceptions first.",
 rules="C-2A 3.1.1.1 uses 3.50 for secured rental and 2.50 for other tenure when street-facing first-storey non-dwelling FSR is at least 0.35. Section 3.1.1.2 uses 3.50 for hotel and 2.50 for other uses. Section 3.1.1.3 permits 3.70 for qualifying corner sites in the specified rental and hotel branches, with frontage at least 45.7 m and area at least 1672 m². Height under 3.1.2.1 is 23 m, with 27.5 m under 3.1.2.6 for a transit-oriented site. Other schedule rules and relaxations remain separate.",
 logic="Compare floor area and site area in the same units by cross multiplication. A zero-area site is invalid. The corner predicate checks only the three physical conditions; the use and tenure branch must still be established. The height function assumes C-2A and the resolved transit designation.",
 code="def cornerCondition", tests="A corner at 45700 mm and 1672 m² meets the physical condition. One millimetre below fails. FSR 3.50 admits 350 units of floor area on 100 units of site area, while 351 fails. Transit designation selects 27500 mm instead of 23000 mm.",
 limits="C-2A is an illustrative district, not a citywide maximum. General definitions, excluded floor area, other districts, discretionary relaxations and use permissions need separate assessment."),
"van-trees-9958": dict(
 title="Protection of Trees By-law 9958",
 sources="[By-law 9958, consolidated through 14546 effective 2026-01-01](https://bylaws.vancouver.ca/9958c.pdf#page=7)",
 text="Sections 2.1–2.4 govern hedge trees, small trees, utility work and Park Board exemptions. Section 4 governs permits and section 6 governs replacement. Section 2.2 uses the diameter of one stem or the combined diameters of the two or three largest stems, measured 1.4 m above adjoining existing grade. Replacement trees and hedge trees are excluded from the small-tree exemption.",
 rules="Under 4.1, removal, killing, relocation and replacement must comply with the bylaw and permit. Under 4.5 the Director may issue a permit only on a specified ground. Section 4.6 also requires an approved plan, inclusion of recommended construction practices, an engineer’s soil-stability certification for a sloping site, and compliance with other applicable bylaws. Meeting these conditions does not compel issuance. Section 9 provides an emergency natural-damage route with a subsequent application deadline. Section 6.1 requires replacement for unlawful removal or as required by permit. Section 6.2 provides a conditional cash-in-lieu election when the Schedule C count remains. Section 6.3 allows one Schedule D Part 1 tree, two Part 2 trees, or Director-accepted trees, with a one-tree Part 2 option on a sloping site. Sections 6.4–6.6 add size, location and timing requirements.",
 logic="The size predicate evaluates only the section 2.2 exemption. The replacement predicate checks the number/type alternatives under 6.3, taking Director acceptance as an external fact. It does not grant a permit or establish Schedule D size. Other exemptions and the cash-in-lieu election must be evaluated separately.",
 code="def smallTreeExemption", tests="199 mm qualifies only when neither a replacement nor hedge tree. At 200 mm the size exemption fails. One Part 2 tree qualifies on a sloping site and fails that option on a non-sloping site. Check 6.2 before requiring planting.",
 limits="No arborist judgment, permit issuance, complete Schedule B/C/D calculation or emergency determination is automated."),
"van-energy-step": dict(
 title="Zero emissions and energy steps",
 sources="[VBBL 2025, Part 10](https://vancouver.ca/files/cov/vbbl-2025-volume-1-v2-01.pdf#page=806) · [City home energy guidance](https://vancouver.ca/home-property-development/energy-efficiency-requirements-and-resources-for-homes.aspx) · [City energy requirements](https://vancouver.ca/home-property-development/large-building-energy-requirements-forms-checklists.aspx)",
 text="Part 10 separates building archetypes and compliance paths in 10.2.1 and 10.2.2. City guidance identifies 2025-03-01 for the low-rise residential performance-path emissions targets and 2025-09-15 for the general 2025 bylaw and updated ASHRAE 90.1-2019 or NECB 2020 references. The City identifies 2023-10-01 for full embodied-carbon submission requirements. Establish the application date and applicable transition before selecting a path.",
 rules="Determine building classification and applicable path under 10.2.1. The City describes the low-rise performance route as requiring one of three emissions targets from 2025-03-01. Larger-building paths include ASHRAE, NECB and ZEBP, subject to eligibility. City guidance excludes temporary buildings and multifamily buildings of three storeys or less from the ASHRAE route. The NECB 2020 route is for new Part 3 construction. Its Vancouver conditions include climate zone 4 and a vertical glazing SHGC maximum of 0.36. For skylight ratios up to 3%, the stated SHGC maximum is 0.40. Article 10.2.2.21 Table B specifies tested leakage limits for the buildings to which that table applies. Article 10.2.2.22 addresses commissioning. Separate zoning rezoning policies from bylaw duties.",
 logic="The path predicates check only the listed eligibility conditions. The period selector identifies historical milestones. For Table B, compare the tested rate in hundredths of L/s·m² at the prescribed pressure. The suite row uses 1.23 at 50 Pa and the whole-building row 1.50 at 75 Pa. A pressure mismatch leaves the table test unsatisfied. March 1 and September 15, 2025 select their respective date periods. The NECB glazing example checks the vertical limit and the stated low-skylight-ratio condition. This predicate assumes the table route is applicable.",
 code="def leakageTableB", tests="A suite at 1.23 and 50 Pa meets the table limit; 1.24 fails. A whole building at 1.50 and 75 Pa meets the limit. A 50 Pa test does not satisfy the whole-building table row.",
 limits="This is one test within the energy rules. The three emissions targets, alternative sealing route, path eligibility, carbon limits and amendments need further detailed encoding."),
"van-heritage": dict(
 title="Heritage designation and alteration permits",
 sources="[Heritage By-law 4837, consolidated through 11353 effective 2015-09-29](https://bylaws.vancouver.ca/4837c.PDF#page=2) · [City heritage bylaw index](https://vancouver.ca/your-government/heritage-bylaw-4837.aspx)",
 text="By-law 4837 sections 2.1–2.2 designate the buildings, structures, lands or parts identified in Schedules A and B. The City indicates that designations after 2003 are made by separate bylaws. The index also identifies the Heritage Procedure and property maintenance bylaws. Establish designation and the affected part from the relevant instrument.",
 rules="Section 3.1 requires heritage alteration authorization for demolition of designated buildings or structures, building on designated land and alteration of designated exterior or facade. Section 3.2 separately addresses protected property and conservation areas. Under 4.1 the Director may issue or refuse permits and set conditions. Under 4.2–4.3 the Director may withhold development approval in specified circumstances. Section 5.1 provides a reconsideration route for the delegated permit decision.",
 logic="The selected predicate covers the three kinds of action under 3.1 only after designation of the relevant object is established. A permit requirement does not establish issuance or compliance with its conditions. Section 3.2 requires its own protected-property or conservation-area facts.",
 code="inductive HeritageAction", tests="An exterior alteration of the designated object triggers the selected requirement. An unrelated action does not. Lack of designation defeats this specific predicate but does not rule out protection under another instrument.",
 limits="No complete property register, separate designating bylaws, temporary protection, conservation area or permit discretion is encoded."),
}

# Each report carries the definitions it needs so it can be reviewed in isolation.
definitions = {
    "bc-building-code-2024": ["general2025Date", "seismicDeferralWindow", "BuildingRoute", "buildingRoute"],
    "van-vbbl-egress": ["exitSeparationMinutes", "exteriorDoorCondition", "Occupancy",
                        "unsprinkleredLimits", "sprinkleredLimit", "singleExitTableRoute", "singleExteriorScope", "exteriorGeometry", "glazingSprinklerDistance"],
    "van-zoning-density": ["cornerCondition", "heightLimitMm", "withinFsr", "Use", "c2aFsr"],
    "van-trees-9958": ["smallTreeExemption", "replacementOption", "replacementDeadline", "treeIssuanceConditions"],
    "van-energy-step": ["leakageTableB", "ashraePath", "necbPath", "necbGlazing", "EnergyPeriod", "energyPeriod"],
    "van-heritage": ["HeritageAction", "permitRequired", "protectedActionRequiresPermit", "mayWithholdDemolitionApproval"],
}

def declaration(name):
    match = re.search(r"^(?:def|inductive) " + re.escape(name) + r"\b[^\n]*(?:\n[ \t|][^\n]*)*", model, re.M)
    if not match:
        raise ValueError(name)
    return match[0]

for key, item in items.items():
    folder = root / "contributions" / key
    folder.mkdir(parents=True, exist_ok=True)
    def write(name, body):
        (folder / (name + ".md")).write_text("# " + item["title"] + " · " + name.title() + "\n\n" + body + "\n\nReview draft. Independent acceptance remains pending.\n")
    write("text", "**Sources** " + item["sources"] + "\n\n" + item["text"] + "\n\n" + item["limits"])
    write("rules", item["rules"] + "\n\n**Source** " + item["sources"] + "\n\n**Limits** " + item["limits"])
    write("logic", item["logic"] + "\n\nThe executable definitions and proofs are in [VancouverReview.lean](../../VancouverReview.lean), starting at `" + item["code"] + "`. Run `lake build VancouverReview` from the project root.\n\n**Source** " + item["sources"])
    write("meaning", item["tests"] + "\n\n**Interpretation** " + item["limits"] + "\n\nThe checked examples are in [VancouverReview.lean](../../VancouverReview.lean). These are English-source checks. Vancouver municipal bylaws do not acquire an equally authoritative French version merely from a translation.")
    names = definitions[key]
    code = "import Lean\n\n" + "\n\n".join(declaration(name) for name in names)
    examples = [line for line in model.splitlines()
                if line.startswith("example :") and any(re.search(r"\b" + name + r"\b", line) for name in names)]
    with (folder / "logic.md").open("a") as out:
        out.write("\n```lean\n" + code + "\n```\n")
    with (folder / "meaning.md").open("a") as out:
        out.write("\n```lean\n" + "\n".join(examples) + "\n```\n")
print("Rendered", len(items), "review sets")
