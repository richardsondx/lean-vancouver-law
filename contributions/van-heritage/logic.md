# Vancouver heritage designation and permits · Logic

`permitRequired` models the selected 4837 s. 3.1 route: a proven designated status plus a listed action. `protectedActionRequiresPermit` models the separate s. 3.2 route for proven conservation-area or protected-property status. The status flags are evidence supplied from the governing instrument, not inferred from a Register listing.

The model’s `other` constructor represents actions outside this selected enumeration; it does not assert that no other permit or approval can be required. `mayWithholdDemolitionApproval` is only a selected necessary/discretionary condition and is not a permit issuance function. Full status lookup, schedules, individual designation bylaws, Procedure By-law, maintenance standards, and temporary protection are outside the encoded predicates.
