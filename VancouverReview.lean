import Lean

/- Selected source predicates. Inputs are validated observations in the units
   stated below. These predicates do not determine permit eligibility. -/
namespace VancouverReview

-- VBBL 2025, Division B 3.4.4.1.(1)-(2).
-- Apply only after establishing that no listed exception applies.
def exitSeparationMinutes (floorRating : Nat) : Nat :=
  min 120 (max 45 floorRating)

-- VBBL 2025, 3.4.2.1.(3). Other single-exit requirements remain separate.
def exteriorDoorCondition (isExterior : Bool) (heightMm : Nat) : Bool :=
  isExterior && heightMm ≤ 1500

-- Zoning C-2A 3.1.1.3 and 3.1.2.1, .5, .6.
-- Frontage and height in mm, site area in square metres.
def cornerCondition (corner : Bool) (frontageMm areaM2 : Nat) : Bool :=
  corner && frontageMm ≥ 45700 && areaM2 ≥ 1672

def heightLimitMm (transitOriented : Bool) : Nat :=
  if transitOriented then 27500 else 23000

-- Ratios in hundredths. The caller resolves use and any other applicable rules.
def withinFsr (floorArea siteArea fsrHundredths : Nat) : Bool :=
  siteArea > 0 && 100 * floorArea ≤ fsrHundredths * siteArea

-- Trees 9958, 2.2. Diameter is the sum of the two or three largest
-- stems when applicable, measured at 1.4 m above grade, in mm.
def smallTreeExemption (diameterMm : Nat) (replacement hedge : Bool) : Bool :=
  diameterMm < 200 && !replacement && !hedge

-- 9958, 6.3. Alternative accepted by Director is supplied as a fact.
def replacementOption (sloping : Bool) (count : Nat)
    (part1 part2 directorAccepted : Bool) : Bool :=
  (count == 1 && part1) || (count == 2 && part2) ||
  (sloping && count == 1 && part2) || directorAccepted

-- VBBL 10.2.2.21, Table B. Caller establishes applicability and
-- supplies the test at the specified pressure. Rate in hundredths L/s m².
def leakageTableB (suite : Bool) (pressurePa rateHundredths : Nat) : Bool :=
  if suite then pressurePa == 50 && rateHundredths ≤ 123
  else pressurePa == 75 && rateHundredths ≤ 150

-- Heritage 4837, 3.1. Designation must be established for the affected
-- building, structure, land or facade, as relevant to the action.
inductive HeritageAction where
  | demolishBuilding | buildOnLand | alterExterior | other
  deriving DecidableEq

def permitRequired (designated : Bool) (action : HeritageAction) : Bool :=
  designated && action != .other

-- BCBC 2024 and VBBL 2025 commencement are different legal events.
-- Dates are valid YYYYMMDD values. Project classification and permit facts
-- must be established from the applicable official transition instrument.
def bcCode2024Effective (permitDate : Nat) : Bool := permitDate ≥ 20240308

-- For provincial seismic/adaptability transition, the 2018 BCBC provisions
-- remain applicable to permits before March 10, 2025, subject to the
-- province's qualifying in-stream transition process.
def bcLegacySeismicAdaptability (permitDate : Nat) : Bool := permitDate < 20250310

-- B24-10-R2's three alternative in-stream paths for retaining the 2018
-- seismic/adaptable provisions. `hasRequiredDrawingDetail` means drawings
-- show dwelling-unit count or dimensions, or structural component/assembly
-- dimensions. The caller supplies evidence-backed facts for the relevant
-- route; this predicate does not infer them from dates alone.
inductive BcInStreamBasis where
  | developmentPermit (hasRequiredDrawingDetail professionalPrepared
      applicationInSatisfactoryForm submittedBeforeCutoff : Bool)
  | rezoning (hasRequiredDrawingDetail professionalPrepared
      applicationInSatisfactoryForm submittedBeforeCutoff : Bool)
  | preparedDrawings (hasRequiredDrawingDetail professionalPrepared
      preparedBeforeCutoff : Bool)
  deriving DecidableEq

def bcInStreamBasisQualifies : BcInStreamBasis → Bool
  | .developmentPermit detail professional satisfactory timely =>
      detail && professional && satisfactory && timely
  | .rezoning detail professional satisfactory timely =>
      detail && professional && satisfactory && timely
  | .preparedDrawings detail professional timely => detail && professional && timely

-- The extended 2018 route requires a building permit application strictly
-- before March 8, 2027 and work continuing to completion without interruption
-- other than stoppages reasonable to the industry.
def bcExtendedLegacyTransition (basis : BcInStreamBasis)
    (permitDate : Nat) (continuousToCompletion : Bool) : Bool :=
  bcInStreamBasisQualifies basis && permitDate < 20270308 && continuousToCompletion

-- Where no building permit is required, the ordinary transition turns on
-- whether work substantially began before March 10, 2025.
def bcNoPermitLegacyTransition (workSubstantiallyBeganBeforeCutoff : Bool) : Bool :=
  workSubstantiallyBeganBeforeCutoff

def vancouverBylaw2025Effective (permitDate : Nat) : Bool := permitDate ≥ 20250915

-- The 2025 VBBL seismic provisions need not apply to permits submitted
-- before September 15, 2026. A qualifying in-stream project may receive a
-- further CBO deferral through March 8, 2027; the decision is an input fact.
def vancouverOrdinarySeismicTransition (permitDate : Nat) : Bool := permitDate < 20260915
def vancouverQualifyingSeismicDeferral (inStream cboaAccepted : Bool)
    (permitDate : Nat) : Bool :=
  inStream && cboaAccepted && permitDate ≤ 20270308

def vancouverUses2025Seismic (permitDate : Nat) (inStream cboaAccepted : Bool) : Bool :=
  vancouverBylaw2025Effective permitDate &&
  !(vancouverOrdinarySeismicTransition permitDate ||
    vancouverQualifyingSeismicDeferral inStream cboaAccepted permitDate)

example : bcCode2024Effective 20240307 = false := by decide
example : bcCode2024Effective 20240308 = true := by decide
example : bcLegacySeismicAdaptability 20250309 = true := by decide
example : bcLegacySeismicAdaptability 20250310 = false := by decide
example : bcInStreamBasisQualifies (.developmentPermit true true true true) = true := by decide
example : bcInStreamBasisQualifies (.developmentPermit true true false true) = false := by decide
example : bcExtendedLegacyTransition (.rezoning true true true true) 20270307 true = true := by decide
example : bcExtendedLegacyTransition (.rezoning true true true true) 20270308 true = false := by decide
example : bcExtendedLegacyTransition (.preparedDrawings true true true) 20270307 false = false := by decide
example : bcNoPermitLegacyTransition true = true := by decide
example : vancouverBylaw2025Effective 20250914 = false := by decide
example : vancouverBylaw2025Effective 20250915 = true := by decide
example : vancouverOrdinarySeismicTransition 20260914 = true := by decide
example : vancouverOrdinarySeismicTransition 20260915 = false := by decide
example : vancouverQualifyingSeismicDeferral true true 20270308 = true := by decide
example : vancouverQualifyingSeismicDeferral false true 20270308 = false := by decide
example : vancouverUses2025Seismic 20260915 false false = true := by decide
example : vancouverUses2025Seismic 20270308 true true = false := by decide

example : exitSeparationMinutes 30 = 45 := by decide
example : exitSeparationMinutes 90 = 90 := by decide
example : exitSeparationMinutes 180 = 120 := by decide
example : exteriorDoorCondition true 1500 = true := by decide
example : exteriorDoorCondition true 1501 = false := by decide
example : exteriorDoorCondition false 1200 = false := by decide
example : cornerCondition true 45700 1672 = true := by decide
example : cornerCondition true 45699 1672 = false := by decide
example : cornerCondition false 50000 2000 = false := by decide
example : heightLimitMm true = 27500 := by decide
example : heightLimitMm false = 23000 := by decide
example : withinFsr 350 100 350 = true := by decide
example : withinFsr 351 100 350 = false := by decide
example : withinFsr 0 0 350 = false := by decide
example : smallTreeExemption 199 false false = true := by decide
example : smallTreeExemption 200 false false = false := by decide
example : smallTreeExemption 199 true false = false := by decide
example : smallTreeExemption 199 false true = false := by decide
example : replacementOption true 1 false true false = true := by decide
example : replacementOption false 1 false true false = false := by decide
example : leakageTableB true 50 123 = true := by decide
example : leakageTableB true 50 124 = false := by decide
example : leakageTableB false 75 150 = true := by decide
example : leakageTableB false 50 150 = false := by decide
example : permitRequired true .alterExterior = true := by decide
example : permitRequired false .alterExterior = false := by decide
example : permitRequired true .other = false := by decide
example : vancouverBylaw2025Effective 20250914 = false := by decide
example : vancouverBylaw2025Effective 20250915 = true := by decide
example : vancouverOrdinarySeismicTransition 20260914 = true := by decide
example : vancouverOrdinarySeismicTransition 20260915 = false := by decide

theorem smallTreeAtThreshold (r h : Bool) :
    smallTreeExemption 200 r h = false := by
  simp [smallTreeExemption]

theorem cornerNeedsFrontage (c : Bool) (a : Nat) (h : Nat) (hh : h < 45700) :
    cornerCondition c h a = false := by
  simp [cornerCondition, Nat.not_le.mpr hh]

theorem exteriorDoorNeedsHeight (h : Nat) (hh : 1500 < h) :
    exteriorDoorCondition true h = false := by
  simp [exteriorDoorCondition, Nat.not_le.mpr hh]

-- 3.4.2.1.(2), common 2020 NBC / 2025 VBBL table values.
inductive Occupancy where
  | a | b | c | d | e | f2 | f3
  deriving DecidableEq

def unsprinkleredLimits : Occupancy → Nat × Nat
  | .a => (150, 15)
  | .b => (75, 10)
  | .c => (100, 15)
  | .d => (200, 25)
  | .e => (150, 15)
  | .f2 => (150, 10)
  | .f3 => (200, 15)

def sprinkleredLimit : Occupancy → Nat
  | .a => 200
  | .b => 100
  | .c => 150
  | .d => 300
  | .e => 200
  | .f2 => 200
  | .f3 => 300

-- Area in m², distance in m, load in persons. This is the (2) route
-- before the separate (3) doorway condition and (4) waiver.
def singleExitTableRoute (group : Occupancy) (storeys load area travel : Nat)
    (sprinklered : Bool) : Bool :=
  storeys ≤ 2 && load ≤ 60 &&
    (if sprinklered then area ≤ sprinkleredLimit group && travel ≤ 25
     else area ≤ (unsprinkleredLimits group).1 &&
          travel ≤ (unsprinkleredLimits group).2)

inductive Use where
  | mixedRental | mixedOther | hotel | other
  deriving DecidableEq

-- C-2A 3.1.1.1–.3. streetFsr is in hundredths. The caller
-- establishes secured tenure and the relevant non-dwelling uses.
def c2aFsr (use : Use) (streetFsr : Nat) (corner : Bool)
    (frontageMm siteM2 : Nat) : Option Nat :=
  match use with
  | .mixedRental =>
    if streetFsr < 35 then none
    else if cornerCondition corner frontageMm siteM2 then some 370 else some 350
  | .mixedOther => if streetFsr < 35 then none else some 250
  | .hotel => if cornerCondition corner frontageMm siteM2 then some 370 else some 350
  | .other => some 250

-- 9958, 6.6. Dates supplied as validated calendar dates.
-- The Director's alternate deadline overrides the default.
def replacementDeadline (development : Bool) (occupancyDate permitDatePlusSixMonths : Nat)
    (alternate : Option Nat) : Nat :=
  match alternate with
  | some d => d
  | none => if development then occupancyDate else permitDatePlusSixMonths

-- 4837, 3.2. A separate route from designation under 3.1.
def protectedActionRequiresPermit (conservationArea protectedProperty : Bool)
    (action : HeritageAction) : Bool :=
  (conservationArea || protectedProperty) && action != .other

example : singleExitTableRoute .b 2 60 75 10 false = true := by decide
example : singleExitTableRoute .b 2 60 76 10 false = false := by decide
example : singleExitTableRoute .c 2 60 150 25 true = true := by decide
example : singleExitTableRoute .c 3 60 150 25 true = false := by decide
example : c2aFsr .mixedRental 35 true 45700 1672 = some 370 := by decide
example : c2aFsr .mixedOther 35 true 45700 1672 = some 250 := by decide
example : c2aFsr .mixedRental 34 true 45700 1672 = none := by decide
example : c2aFsr .hotel 0 true 45699 1672 = some 350 := by decide
example : replacementDeadline true 20280101 20271201 (some 20271101) = 20271101 := by decide
example : replacementDeadline false 20280101 20271201 none = 20271201 := by decide
example : protectedActionRequiresPermit true false .alterExterior = true := by decide
example : protectedActionRequiresPermit false false .alterExterior = false := by decide

-- 14576, 3.2.10.1. The caller has classified the building and excluded
-- the listed uses and house forms. Each floor is checked independently.
def singleExteriorScope (onlyResidential excludedUse excludedHouse
    ordinaryOneExit : Bool) (storeys heightMm maxUnitsLower maxUnitsUpper
    maxLoad maxTravelMm maxUnitTravelMm : Nat) : Bool :=
  onlyResidential && !excludedUse && !excludedHouse && !ordinaryOneExit &&
  storeys > 0 && storeys ≤ 6 && heightMm ≤ 18000 &&
  maxUnitsLower ≤ 6 && maxUnitsUpper ≤ 4 && maxLoad ≤ 24 &&
  maxTravelMm ≤ 25000 && maxUnitTravelMm ≤ 6000

-- 3.2.10.2.(3)(a)(iii), (4) and (5). Openness in percent,
-- horizontal sprinkler distance and discharge distances in mm.
def exteriorGeometry (openPercent dischargeMm : Nat) : Bool :=
  openPercent ≥ 50 && dischargeMm ≥ 3000 && dischargeMm ≤ 15000

def glazingSprinklerDistance (distanceMm : Nat) : Bool := distanceMm ≤ 300

example : singleExteriorScope true false false false 6 18000 6 4 24 25000 6000 = true := by decide
example : singleExteriorScope true false false false 6 18001 6 4 24 25000 6000 = false := by decide
example : singleExteriorScope true false true false 6 18000 6 4 24 25000 6000 = false := by decide
example : singleExteriorScope true false false true 2 6000 2 0 4 10000 5000 = false := by decide
example : exteriorGeometry 50 3000 = true := by decide
example : exteriorGeometry 49 15000 = false := by decide
example : exteriorGeometry 50 15001 = false := by decide
example : glazingSprinklerDistance 300 = true := by decide
example : glazingSprinklerDistance 301 = false := by decide

-- Building Act s. 2 and the Vancouver Charter. This selects the
-- territorial route only; project-specific exclusions remain separate.
inductive BuildingRoute where
  | vancouverBylaw | provincialAssessment
  deriving DecidableEq

def buildingRoute (inVancouver : Bool) : BuildingRoute :=
  if inVancouver then .vancouverBylaw else .provincialAssessment

example : buildingRoute true = .vancouverBylaw := rfl
example : buildingRoute false = .provincialAssessment := rfl

-- 9958, 4.6. A necessary set of conditions for ordinary issuance.
-- The Director retains discretion even when all conditions hold.
def treeIssuanceConditions (groundUnderSection45 planApproved practicesIncluded
    sloping engineerCertified otherBylawsMet : Bool) : Bool :=
  groundUnderSection45 && planApproved && practicesIncluded &&
  (!sloping || engineerCertified) && otherBylawsMet

example : treeIssuanceConditions true true true true false true = false := by decide
example : treeIssuanceConditions true true true false false true = true := by decide

-- 4837, 4.1–4.3. The output identifies a discretionary power.
def mayWithholdDemolitionApproval (protectedCategory requiredApprovalsMissing : Bool) : Bool :=
  protectedCategory && requiredApprovalsMissing

example : mayWithholdDemolitionApproval true true = true := by decide

-- City Part 10 guidance for the 2025 edition. Eligibility checks only.
def ashraePath (subjectTo10212 multifamilyUpTo3 temporary : Bool) : Bool :=
  subjectTo10212 && !multifamilyUpTo3 && !temporary

def necbPath (part3 newConstruction : Bool) : Bool :=
  part3 && newConstruction

-- NECB city-specific glazing conditions, with SHGC in thousandths
-- and area ratios in basis points. This is not a complete NECB check.
def necbGlazing (verticalShgc skylightShgc skylightRatioBp : Nat) : Bool :=
  verticalShgc ≤ 360 && skylightRatioBp ≤ 300 && skylightShgc ≤ 400

example : ashraePath true true false = false := by decide
example : ashraePath true false false = true := by decide
example : necbPath true false = false := by decide
example : necbGlazing 360 400 300 = true := by decide
example : necbGlazing 361 400 300 = false := by decide
example : necbGlazing 360 401 300 = false := by decide

inductive EnergyPeriod where
  | beforeCarbonSubmission | carbonSubmission | march2025 | september2025
  deriving DecidableEq

-- Historical milestones, using valid application dates and subject to
-- separate in-stream and project classification decisions.
def energyPeriod (date : Nat) : EnergyPeriod :=
  if date ≥ 20250915 then .september2025
  else if date ≥ 20250301 then .march2025
  else if date ≥ 20231001 then .carbonSubmission
  else .beforeCarbonSubmission

example : energyPeriod 20250228 = .carbonSubmission := rfl
example : energyPeriod 20250301 = .march2025 := rfl
example : energyPeriod 20250914 = .march2025 := rfl
example : energyPeriod 20250915 = .september2025 := rfl

-- VBBL Part 10, 10.2.2.4, September 15, 2025 wording. The three
-- alternatives are distinct compliance paths; emissions are kgCO2e/year,
-- floor area m², and GHGI is represented in hundredths kgCO2e/m²/year.
inductive LowRiseGhgPath where
  | annualCap265 | intensityAndCap | allElectric
  deriving DecidableEq

def lowRiseGhgPathComplies (path : LowRiseGhgPath)
    (annualEmissions areaM2 ghgiHundredths : Nat)
    (allSystemsElectric : Bool) : Bool :=
  match path with
  | .annualCap265 => annualEmissions ≤ 265
  | .intensityAndCap => areaM2 > 0 && ghgiHundredths ≤ 150 && annualEmissions ≤ 500
  | .allElectric => allSystemsElectric

-- Performance path for covered one-to-three-storey Group C buildings:
-- conditioned floor area in m², MEUI and TEDI in kWh/m²/year multiplied by 100.
def lowRiseMeuiLimitHundredths (conditionedAreaM2 : Nat) : Nat :=
  if conditionedAreaM2 ≤ 50 then 12500
  else if conditionedAreaM2 ≤ 75 then 10800
  else if conditionedAreaM2 ≤ 120 then 7800
  else if conditionedAreaM2 ≤ 165 then 5800
  else if conditionedAreaM2 ≤ 210 then 4800
  else 4500

def lowRisePerformanceEnergyComplies (conditionedAreaM2 meuiHundredths tediHundredths : Nat) : Bool :=
  conditionedAreaM2 > 0 && meuiHundredths ≤ lowRiseMeuiLimitHundredths conditionedAreaM2 &&
    tediHundredths ≤ 2000

example : lowRiseGhgPathComplies .annualCap265 265 100 200 false = true := by decide
example : lowRiseGhgPathComplies .annualCap265 266 100 200 true = false := by decide
example : lowRiseGhgPathComplies .intensityAndCap 500 300 150 false = true := by decide
example : lowRiseGhgPathComplies .intensityAndCap 501 300 150 false = false := by decide
example : lowRiseGhgPathComplies .allElectric 900 100 500 true = true := by decide
example : lowRiseGhgPathComplies .allElectric 0 100 0 false = false := by decide
example : lowRiseMeuiLimitHundredths 50 = 12500 := by decide
example : lowRiseMeuiLimitHundredths 51 = 10800 := by decide
example : lowRiseMeuiLimitHundredths 210 = 4800 := by decide
example : lowRiseMeuiLimitHundredths 211 = 4500 := by decide
example : lowRisePerformanceEnergyComplies 120 7800 2000 = true := by decide
example : lowRisePerformanceEnergyComplies 120 7801 2000 = false := by decide

end VancouverReview
