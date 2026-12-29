# Vancouver energy and emissions requirements · Logic

`VancouverReview.lean` separates three concepts that should not be collapsed: the application-date period; eligibility for an ASHRAE, NECB, or ZEBP path; and numerical compliance within one low-rise GHG/performance path. The low-rise GHG options are disjunctive alternatives. The second option is conjunctive: both its intensity and annual cap must hold. The all-electric option is a separate energy-source test.

MEUI cutoffs use conditioned floor area, with boundary values 50, 75, 120, 165, and 210 m². Values are scaled by 100 to avoid floating-point comparisons. TEDI is likewise represented in hundredths. The current simplified function uses the ordinary 20 kWh/m²/year TEDI limit; the adjusted-TEDI equation and its inputs are not in the function. Do not infer coverage of the entire Article from these checked subrules.

Path classification, model output, occupancy mixes, City acceptance of alternative solutions, Passive House qualification, and all separate prescriptive measures remain externally supplied or outside this model. See the source and boundary cases in `VancouverReview.lean`.
