# Impossible vehicle-type combinations {#sec-impossible-combinations .unnumbered}

::: {.callout-note title="One-off analysis"}
This appendix is `analysis/impossible_combinations/impossible_combinations_report.md` from the MOT-pipline repository, copied into the book by `scripts/sync-pipeline.R`. Paths such as `outputs/...` refer to that repository. See @sec-maintaining. It was run by hand on the build it names, and is not yet rebuilt automatically with the pipeline.
:::


*Vehicle table built 17 November 2026. Tables in `tables/`, made by
`impossible_combinations.R`.*

> **Update:** the pipeline now cleans the DVLA type approval before filling
> from it (`R/type_approval.R`, `type_approval_check`).
>
> - Option 1 is implemented as a correction to L3, or L1 up to 50cc.
> - Option 4 is covered by blanking any category that two or more of the
>   vehicle's other records contradict.
> - Option 2 is left as is: the vans stay as recorded.
>
> Run on this build, the cleaning corrects 32,390 values and blanks 2,732
> contradicted ones and 20,862 invalid codes. That cuts the type approval and
> test class conflicts from 38,487 to 8,368 (7,179 of them van-based
> minibuses), and the wheel plan and type approval conflicts from 35,744 to
> 1,176.

## Summary

49,241 vehicles (0.05%) have a type approval category, MOT test class or wheel
plan that breaks one of the pipeline's enforced consistency rules
(R/consistency.R). **None of them was created by the backfill**: in every case
the conflicting values are the vehicle's own records, the DVLA type approval
and wheel plan against the DVSA test class. The backfill only adds missing
values, never one that breaks a rule. Where a conflict leaves nothing to
borrow, it leaves the value blank (`_src = 'conflict'`); 6,134 of these
vehicles have one value left blank this way.

They are not random errors. Five groups cover almost all of them:

| Group | Vehicles | Which source looks wrong |
|---|---:|---|
| Motorcycles recorded by the DVLA as M1 or N1 (mostly BMW, 2001-2009) | 29,100 | DVLA type approval |
| Van-based minibuses: N1 or M1 vans in test class 5 | 8,100 | Probably neither: conversions |
| Cars with a DVLA wheel plan of `2 WHEEL` (mostly Honda Civic, 1990s) | 3,600 | DVLA wheel plan |
| Three-wheelers and trikes approved as L3 in class 3 or 4 | 700 | Unclear: definitions differ |
| Quad bikes (Polaris) recorded as L1 mopeds, in class 4 | 370 | DVLA type approval |

Most are old: 92% of the type approval / test class conflicts are vehicles
first used from 2001 to 2009, and most have since stopped taking MOT tests.

## Type approval against test class: 38,487 vehicles

The rule: the test class must be one the type approval category allows (M1
cars in class 4 or 7, L3 motorcycles in 1 or 2, and so on).

| Type approval | Test class | Vehicles | Median first use | Body type (DfT model) | Wheel plan | Median engine | Stopped testing |
|---|---|---:|---:|---|---|---:|---:|
| M1 (car) | 2 (motorcycle) | 26,302 | 2006 | 99.9% motorcycles | 99.9% 2 WHEEL | 1,170cc | 69% |
| N1 (van) | 5 (large passenger) | 7,193 | 2007 | 90% vans | 100% 2-axle | 2,400cc | 71% |
| M1 (car) | 1 (motorcycle up to 200cc) | 2,109 | 2005 | 99.8% motorcycles | 99.9% 2 WHEEL | 124cc | 97% |
| M1 (car) | 5 (large passenger) | 907 | 2008 | 80% vans | 100% 2-axle | 2,300cc | 58% |
| L3 (motorcycle) | 3 (three-wheeler) | 542 | 2011 | 47% motorcycles, 53% other | 89% 3 WHEEL | 883cc | 56% |
| N1 (van) | 2 (motorcycle) | 391 | 2005 | 99% motorcycles | 99% 2 WHEEL | 953cc | 70% |
| L1 (moped) | 4 (car) | 367 | 2007 | 78% other vehicles | 94% 2-axle | 498cc | 93% |
| N1 (van) | 1 (motorcycle up to 200cc) | 265 | 2005 | 100% motorcycles | 100% 2 WHEEL | 123cc | 96% |
| L3 (motorcycle) | 4 (car) | 162 | 2016 | mixed | mixed | 802cc | 62% |
| M1 (car) | 3 (three-wheeler) | 112 | 2005 | 65% other vehicles | 82% 3 WHEEL | 1,196cc | 76% |
| other pairs | | 137 | | | | | |

*Stopped testing* is the share with a `last_mot_year`.

### Motorcycles recorded as cars or vans

The largest group, and the source of the "2,109 M1 cars in class 1" in the
documentation. Everything except the DVLA type approval says these are
motorcycles: the DfT model they match, the DVLA's own wheel plan (2 WHEEL), the
engine size and the DVSA test class. So the DVLA type approval is the wrong value.

- **BMW motorcycles are 24,128 vehicles, 63% of all type approval / test class
  conflicts.** They are almost all M1 in class 2: the R series (14,171), K
  series (3,958), F 800 (2,769), F 650 GS (1,981) and G 650 (369). It is a
  period effect in the DVLA register, not scattered errors. Of the BMW
  motorcycles first used in each year, the DVLA records M1 for:

  | First used | 2002 | 2003 | 2004 | 2005 | 2006 | 2007 | 2008 | 2009 | 2010 | 2011 |
  |---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
  | Recorded M1 | 9 | 28 | 2,589 | 5,015 | 4,844 | 4,565 | 5,144 | 5,285 | 4 | 6 |
  | All BMW motorcycles | 4,610 | 4,615 | 4,651 | 5,645 | 5,382 | 5,165 | 5,832 | 5,881 | 6,635 | 5,932 |
  | Share | 0.2% | 0.6% | 56% | 89% | 90% | 88% | 88% | 90% | 0.1% | 0.1% |

  Why is not known. One possibility is that BMW motorcycles were registered
  under BMW's car approval coding in those years, as the make is shared.
- **The M1 and N1 vehicles in class 1** are small scooters and 125cc
  motorcycles from many makers (Piaggio Vespa and Zip, Peugeot Speedfight,
  Aprilia SR 50, LML Star and Chinese makes such as Baotian and Jinlun), with
  a median engine of 124cc.
- **The N1 vehicles in class 2** are larger motorcycles from many makers
  (Suzuki GSXR, Yamaha YZF, Kawasaki ZX).

### Van-based minibuses in class 5

Class 5 is for passenger vehicles with more than 12 passenger seats. These
are large vans (Mercedes Sprinter 1,385, Peugeot Boxer 1,120, Citroen Relay,
Ford Transit, Renault Master, VW LT and Crafter, Vauxhall Movano, LDV), with
the DVLA type approval of the van they were built from. A minibus converted
from an N1 van keeps its original approval on the register while DVSA tests it
as what it now is. **Both values are probably right**, and the rule is
stricter than the vehicles.

### Smaller groups

- **L3 in class 3 or 4: three-wheelers.** Trikes (Harley-Davidson, Suzuki,
  Honda and Yamaha with no model matched, so DfT body type Other vehicles) and
  tilting three-wheel scooters such as the Gilera Fuoco and Piaggio MP3. 89% have a
  `3 WHEEL` wheel plan. Their approval category and the MOT class definitions
  treat three-wheelers differently, so this may not be an error at all.
- **L1 in class 4: quad bikes.** Almost all Polaris quads and ATVs
  (Sportsman, Predator, Phoenix, Outlaw, Scrambler, RZR). Quads take class 4,
  so the test class is right and the DVLA's moped category is wrong.
- **M1 in class 3: trikes and three-wheelers** (Boom, BMW trike conversions,
  Grinnall, the Piaggio Ape), with a `3 WHEEL` wheel plan.

### When they were first used

| First used | Vehicles with both values | Conflicts | Rate |
|---|---:|---:|---:|
| before 1995 | | 34 | |
| 1995-2000 | 6.8m | 100 | 0.001% |
| 2001-2003 | 8.6m | 2,543 | 0.03% |
| **2004-2009** | **16.3m** | **32,806** | **0.20%** |
| 2010-2026 | 41.7m | 3,004 | 0.01% |

The conflicts are concentrated in vehicles first used from 2004 to 2009,
where the rate is about 20 times that of the years either side: largely the
BMW period above. The small rise for 2023 first use (552) is van-based
minibuses (533 N1 in class 5, mostly Peugeot Boxer and Citroen Relay).

## Wheel plan against type approval: 35,744 vehicles

These are almost all the same motorcycles: 33,823 have a `2 WHEEL` wheel plan
with an M1 type approval (BMW R series 16,251, K series 4,376, F 800 3,202, F
650 GS 2,209), and 935 more with N1. Correcting the type approval of the
motorcycles above would clear nearly all of this rule too.

## Wheel plan against test class: 4,951 vehicles

- **Cars with a `2 WHEEL` wheel plan in class 4: 3,604**, median first use
  1995. Honda Civic (1,738) and Accord (375) dominate, then Mazda MX-5, Toyota
  Estima and Prius. The DfT body type is Cars for 86%. Here the DVLA wheel plan
  is the wrong value.
- **Motorcycles with a `2 AXLE RIGID BODY` wheel plan in class 1 or 2: 747**,
  median first use 1966-1968, including Lambrettas. Again the wheel plan is
  wrong: old records with the car-style default.
- **`2 WHEEL` in class 3: 528**, including the Piaggio Ape, a three-wheeled
  van.

## What could be done

The groups are distinct enough to be handled by rules, each backed by
evidence the pipeline already has: the DfT body type of the matched model,
the wheel plan, the engine size and the test class.

1. **Motorcycles with an M1, M2, N1, N2 or N3 type approval**
   (~29,100 vehicles). Where the test class is 1 or 2, the wheel plan is
   `2 WHEEL` and the DfT body type is Motorcycles, treat the DVLA type approval
   as wrong. Blank it with `type_approval_src = 'conflict'`, or fill it as L3
   from similar vehicles. Three sources agreeing against one is strong evidence.
2. **Van-based minibuses** (~8,100). Allow N1 and M1 in class 5 when the body
   type is a van or bus, or record them as a known exception, so they are no
   longer counted as violations. They are conversions, not errors.
3. **Cars with a `2 WHEEL` wheel plan** (~3,600) and **motorcycles with a
   2-axle wheel plan** (~750). Where the test class and DfT body type agree
   with each other, blank the DVLA wheel plan (`wheelplan_src = 'conflict'`).
4. **Quads recorded as L1** (~370). Blank the type approval where the test
   class is 4 and the wheel plan has axles.
5. **Three-wheelers** (~700). Leave as they are, but note them in the
   documentation: the categories genuinely overlap.

Options 1 and 4 would remove about 29,500 of the 38,487 type approval / test
class conflicts, and option 2 most of the rest. Options 1 and 3 would clear
nearly all of the wheel plan conflicts. They go against the
pipeline's rule of never overwriting a recorded value. The alternative is to
keep the value and add a flag, so users can exclude these vehicles.
Either way, they are mostly vehicles that have already stopped testing, so
the effect on the current fleet is small.
