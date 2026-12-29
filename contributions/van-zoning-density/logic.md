# Vancouver zoning · C-2A density and placement · Logic

`c2aFsr` captures the selected section 3.1.1 ceilings in hundredths and the 0.35 front-facing commercial threshold for mixed residential. `cornerCondition` captures corner status, 45,700 mm frontage and 1,672 m² area. `heightLimitMm` chooses 23,000 or 27,500 mm using an externally established transit-oriented-area status. `withinFsr` checks the resulting ratio without floating-point arithmetic.

The project input `streetFsr` is the qualifying first-storey street-facing non-dwelling ratio; it must be derived from the code-defined area and building geometry. `Use` is a simplified category and cannot settle all permitted-use or mixed-use classifications. The model does not calculate exclusions, gross-floor-area definitions, yards, overlays, general regulations, the schedule’s 0.05 circulation treatment, discretionary relaxation, or every conditional approval. It cannot determine parcel zoning.
