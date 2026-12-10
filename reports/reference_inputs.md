# Reference inputs {#sec-reference-inputs .unnumbered}

::: {.callout-note title="From the pipeline repository"}
This appendix is `inputs/README.md` from the MOT-pipline repository, copied into the book by `scripts/sync-pipeline.R`. Paths such as `outputs/...` refer to that repository. See @sec-maintaining. It is written by hand, not generated.
:::


Small reference files the pipeline reads. They are tracked by `targets`, so
editing one rebuilds everything downstream of it.

**Edit the CSV files in R or a text editor, not a spreadsheet.** A spreadsheet
re-saves numbers in its own format (`45.160` becomes `45.16`, `130E18` becomes
`1.3E+020`), which silently changes raw make/model keys.

| File | Source | Used for |
|---|---|---|
| `df_VEH0220.csv` | DfT vehicle licensing statistics, [VEH0220](https://www.gov.uk/government/statistical-data-sets/vehicle-licensing-statistics-data-files) (Open Government Licence v3.0) | The make / generic model / model naming scheme, body types, and fuel and engine size profiles of each generic model. Also the fuel as DfT records it, which is the only source here that separates plug-in hybrids from other hybrids (`fuel_DFT`) |
| `df_VEH0124_AM.csv`, `df_VEH0124_NZ.csv` | DfT vehicle licensing statistics, VEH0124 (Open Government Licence v3.0) | Year-of-first-use profiles of each generic model, and the fleet counts compared with the MOT data (`outputs/quality/dft_stock_*.csv`) |
| `make_aliases.csv` | Written for this pipeline | Make spellings that belong to another DfT make |
| `make_model_overrides.csv` | Written for this pipeline | Reviewed corrections to raw make/model spellings, applied after the matching |
| `fuel_dvla_to_dvsa.csv` | Written for this pipeline | Maps DVLA `fuelType` values onto the DVSA fuel vocabulary |
| `postcode_areas_100m.gpkg` | Built by `data-raw/build_postcode_area_boundaries.R` from the PlaceBasedCarbonCalculator postcode areas and the ONS Countries (December 2024) boundary | Maps in the mileage report |
| `postcode_area_names.csv` | [List of postcode areas in the United Kingdom](https://en.wikipedia.org/wiki/List_of_postcode_areas_in_the_United_Kingdom) (Wikipedia, CC BY-SA) | The name of each postcode area, for the life path chart titles |
| `dft_lsoa_vehicles_by_pca.csv` | Built by `data-raw/build_dft_lsoa_vehicles_by_pca.R` from DfT VEH0125, VEH0135 and VEH0145 as prepared by the PlaceBasedCarbonCalculator build (Open Government Licence v3.0) | Small-area vehicle counts by postcode area, compared with the MOT data in the registration report |
| `vca_harmonised_2026-12-01.Rds` | Vehicle Certification Agency car fuel and emissions data (Open Government Licence), harmonised by [PublicHealthDataGeek/VCA_fuel_CO2](https://github.com/PublicHealthDataGeek/VCA_fuel_CO2) commit `568060a` (`tidy_data/`) | The VCA link (`R/vca.R`): type-approval fuel use, pollutants, engine and gearbox of each car's model variant. Named in `config.yml` (`vca.file`) |
| `vca_make_aliases.csv` | Written for this pipeline | VCA manufacturer names that belong to DfT makes (MG Rover, SsangYong (KGM), the London taxi makers), in the format of `make_aliases.csv` |
| `vca_model_overrides.csv` | Written for this pipeline | Reviewed DfT make and generic model for VCA model names the matcher gets wrong or cannot match: `manufacturer`, `model` (exactly as in the VCA file), `make_final`, `model_final` (a DfT generic model of the make) and `reason`. Candidates are in `outputs/quality/vca_name_review.csv` |
| `approved_makes_at_ai_filled.csv`, `approved_models_at.csv` | `CARS-Project/MOT-data-analysis` `data/`, commit `19052fe` | Retired rule-based cleaning. Read only by the make/model cleaning audit |
| `mot_make_model_cleaned_final_lookup.csv`, `mot_make_model_cleaned_final_lookup_v2.csv` (+ `_changes.csv`) | Versions 1 and 2 of the retired AI lookup (see below) | Read only by the make/model cleaning audit |

## The DfT tables

The DfT files are used as downloaded. They are Latin-1 encoded, with one
column of vehicle counts per year (licensed and SORN vehicles at the end of the
year, from 2014). To refresh them, download the latest `df_VEH0220.csv` and
`df_VEH0124_AM.csv` / `df_VEH0124_NZ.csv` from the page above into this folder;
new year columns are picked up automatically.

Makes and models in the pipeline use DfT's names: `make_final` is the DfT make
and `model_final` the generic model without the make (`FORD` / `FIESTA`). See
`methodology.md`, Section 4.

## Postcode area names

`postcode_area_names.csv` (`pca`, `area_name`) names each postcode area for the
titles of the life path charts, for example `LS` is Leeds, and `BT` is Northern
Ireland. Bristol also supplies the code `XX` for a small number of vehicles recorded
with no postcode area; the pipeline recodes it to `unknown`, so it needs no name.
(Until October 2026 the pipeline coded Northern Ireland `NI`; it now uses `BT`
throughout.) The pipeline
stops if the data holds a postcode area this file does not name.

## Postcode area boundaries

`postcode_areas_100m.gpkg` (layer `postcode_areas`, column `pca`, British
National Grid) has one polygon for each of the 120 Great Britain postcode areas,
from the PlaceBasedCarbonCalculator build (unit postcode polygons dissolved by
area; the boundaries the MOT-data-analysis maps used), and one for Northern
Ireland, coded `BT` as in the MOT data, from the ONS Countries (December 2024)
UK boundary. It is a copy, so this repo does not need the other project.

The source boundaries are far more detailed than a map needs, so the copy is
simplified to 100 m (Douglas-Peucker, 100 m tolerance). The script prints this
precision check:

| Measure | Full precision | 100 m |
|---|---:|---:|
| Vertices | 3,760,570 | 67,319 |
| Polygon parts (islands) | 3,003 | 2,983 |
| GeoPackage size | 60.5 MB | 1.3 MB |
| Time to draw the UK map (ggplot2, PNG) | 6.8 s | 0.4 s |

- **Coordinates:** the source has sub-metre coordinates (only 4% are whole
  metres). Most vertices are on the Scottish island coasts: HS, PA, IV, KW and
  ZE alone have 2.1 million.
- **Area:** the total land area changes by -0.008%. The two smallest areas
  change most: EC (5.6 km²) by 1.3% and WC (3.6 km²) by 1.1%. Every other area
  changes by under 0.5%.
  The 20 parts lost are islets.
- **Slivers:** each area is simplified on its own, so a shared border can move
  differently on each side. That leaves about 20 km² of overlap and 18 km² of
  new gaps across the UK (under 0.02% of the land), too thin to see on a map.
  Use the full boundaries for spatial analysis, not these.

To rebuild it, run `Rscript data-raw/build_postcode_area_boundaries.R` from the
repo root with the PlaceBasedCarbonCalculator repo alongside this one.

## DfT small-area vehicle counts

`dft_lsoa_vehicles_by_pca.csv` has the DfT vehicle licensing statistics for
small areas, added up to postcode areas:

| Table | Contents | `category` |
|---|---|---|
| VEH0125 | All vehicles by keepership and licence status (Licensed / SORN) | Body type: Cars, Motorcycles, Other vehicles |
| VEH0135 | Licensed ultra low emission vehicles by keepership | Fuel |
| VEH0145 | Licensed plug-in vehicles by keepership | Fuel |

Columns: `table`, `year`, `quarter` (always Q1: counts at the end of March),
`pca`, `category`, `keepership` (Company, Private, Disposal),
`licence_status` and `n`.

- **Source:** the LSOA-level tables as prepared by the PlaceBasedCarbonCalculator
  build (targets `vehicle_registrations`, `ulev_registrations`,
  `ev_registrations`). DfT suppresses counts of 1 to 4 vehicles; that build
  reconstructs them from the row and column totals, so `n` can be fractional.
- **Small areas to postcode areas:** 2021 LSOAs (England and Wales) and 2021
  Super Data Zones (Northern Ireland) are split by the share of their postcodes
  in each postcode area (ONS postcode to 2021 LSOA lookup; 1,917 areas span more
  than one postcode area). 2022 Scottish Data Zones go wholly to the postcode
  area containing their centroid. Northern Ireland is `BT`. DfT's
  `Miscellaneous` row (no usable address) is kept as its own `pca`.
- **Checks:** the script stops if a small area has no postcode area, or if the
  postcode area totals differ from the small-area totals by more than rounding.

To rebuild it, run `Rscript data-raw/build_dft_lsoa_vehicles_by_pca.R` from the
repo root with a built PlaceBasedCarbonCalculator repo alongside this one.

## Make aliases

`make_aliases.csv` lists make spellings, raw or DfT, that belong to another DfT
make: for example MERCEDES-BENZ (DfT's make for recent registrations) belongs to
MERCEDES.

| Column | Meaning |
|---|---|
| `name` | The spelling, compared in upper case with single spaces |
| `make` | The DfT make it belongs to. Must be a DfT make |
| `reason` | Why. Required |

A name may appear more than once, for a raw make that covers two DfT makes
(CHRYSLER-JEEP): models are looked for under each, and the best match wins.

## Overrides

`make_model_overrides.csv` is the record of reviewed decisions. It is applied
last, so it wins over every matching step, and it survives a refresh of the DfT
tables.

| Column | Meaning |
|---|---|
| `make`, `model` | The raw DVSA spelling, matched exactly. Leave blank for a missing value |
| `make_final` | The make to use, in DfT's upper-case spelling. Required |
| `model_final` | The DfT generic model without the make (`TRANSIT`, `911`). Blank means the raw text names no model, so the model is deliberately left missing |
| `derivative_final` | Trim or variant text, or blank |
| `reason` | Why, with the evidence. Not used by the pipeline, but required |

Vehicles fixed this way get `make_method` and `model_method` `override`. The
file is checked when it is read: `make_final` must be present, each raw pair may
appear once, every row must give a reason, and a `model_final` must be a DfT
generic model of the make.

Candidates for new rows are in `outputs/quality/make_model_review.csv`: the raw
pairs matched by spelling fixes, word sets or vehicle attributes, or not at all,
ordered by vehicles, with the nearest DfT generic models. The fuel checks find
others: `fuel_engine_issues.csv` rows marked `implausible_for_model` are fuels
with an engine on a make/model that is otherwise entirely electric, which
usually means a wrong model. The first rows of the file came from those checks
(`PORSCHE TARGA` had become a Taycan, `FORD TRANSIST` an E-Transit).

## The retired AI lookup

Version 1 came from the LM Studio AI passes in `MOT-data-analysis`
(qwen2.5-14b-instruct, prompt v4, finalised 7 July 2026). It was audited in
[`../make_model_cleaning_audit.md`](make_model_cleaning_audit.md). Version 2
was built from it by `data-raw/build_ai_lookup_v2.R`, which adds the Pass 2 rows
that the finalise scoring accepts and applies deterministic corrections, listed
in `mot_make_model_cleaned_final_lookup_v2_changes.csv`.

The pipeline no longer uses either version; the audit rebuilds both to report
on them. `build_ai_lookup_v2.R` needs `../MOT-data-analysis` and `../AT-Analysis`
alongside this repo.
