# Using the CARS vehicle data

User documentation for the [CARS project](https://cars-project.github.io/):
a [Quarto](https://quarto.org) book explaining the CARS research-ready vehicle
dataset, the background needed to use it, its pitfalls, and worked examples.

Published at <https://cars-project.github.io/documentation/>.

## Structure

| Path | Contents |
|---|---|
| `index.qmd`, `chapters/` | The chapters |
| `chapters/topics/` | *The CARS data*: how the data is made and how good it is, one chapter per subject. Plain-language introductions written here, then the pipeline's sections, copied into `chapters/topics/_synced/` (do not edit) |
| `data/variable_links.csv` | Each dictionary column's topic chapter, and the sections that explain how it is made and how good it is |
| `reports/` | Reports, analyses and audits copied from MOT-pipline, shown in *The tables* and the appendices (do not edit) |
| `data/manifest.yml` | Which MOT-pipline files the book uses |
| `data/pipeline/` | Snapshot of those files (do not edit) |
| `sql/` | Worked-example queries, shown in the book and run by `scripts/run-examples.R` |
| `data/examples/` | Results of those queries |
| `R/book.R` | Helpers used by every chapter |
| `scripts/` | Sync, examples and rebuild scripts |
| `_freeze/` | Stored chapter results, so CI can render without R |

## Building

Requires Quarto and R with `ggplot2`, `scales`, `sf`, `knitr`, `rmarkdown`,
`yaml`, and, for the examples, `duckdb` and `DBI`.

```sh
quarto preview                    # preview while editing
```

After a new MOT-pipline build, its `run_pipeline.R` updates and renders the
book through `tools/update_book.R`, without committing. To do it by hand,
with MOT-pipline checked out alongside this repository (or
`MOT_PIPELINE_DIR` set):

```sh
Rscript scripts/sync-pipeline.R   # copy outputs into data/, reports/ and chapters/topics/_synced/
Rscript scripts/run-examples.R    # rerun the example queries (needs the parquet)
Rscript scripts/run-coverage.R    # and run-values.R, run-dates.R (need the parquet)
Rscript scripts/rebuild.R         # check every step used the same build, then render
python scripts/check-links.py     # every internal link and anchor resolves
```

Commit `data/`, `reports/` and `_freeze/`, then push. Pushing to `main`
publishes the book via GitHub Actions. See the *Maintaining this book*
appendix for details.

## Open issues

Notes from the first draft (October 2026), to come back to. Placeholders in
the text itself are callouts titled **To be written** or **To be confirmed**;
search the chapters for `.todo` to list them (28 in the first draft).

### Decisions

- [ ] **Publishing the repository publishes the data.** `data/pipeline/`
  (about 5.5 MB of aggregate tables and quality files) and `reports/` are
  committed copies of MOT-pipline outputs. A public repository releases them
  before MOT-pipline is public. The alternative is to keep this repository
  private until release, but GitHub Pages from a private repository needs a
  paid plan.
- [ ] **GitHub Pages set-up.** The `gh-pages` branch has been created. Still
  to do: in Settings › Pages, set the source to "Deploy from a branch",
  `gh-pages` / `(root)`. If the workflow fails on permissions, set Settings ›
  Actions › General › Workflow permissions to "Read and write".
- [ ] **Link from the project website.** Add the book to the navigation of
  [cars-project.github.io](https://github.com/CARS-Project/cars-project.github.io)
  (`mkdocs.yml`).
- [ ] **Licence and citation** for each data product, and the OGL attribution
  statement (placeholders in the preface and in *Data products and access*).
- [ ] **Registration numbers.** Whether `registration_DVSA` is published in
  the vehicle table, given that a registration number can be personal data in
  some circumstances.

### Things found in MOT-pipline

- [x] **Stale plate description in `methodology.md`.** Fixed in the
  pipeline; the 23 November 2026 sync brought the corrected periods into the
  appendix and the *Cleaning* chapter.
- [ ] **`quality/cross_checks.csv` now exists** (23 November 2026 build). It
  is not in `data/manifest.yml`, as no chapter uses it yet; add it if one
  does.
- [x] **Motorcycle coverage falls over time.** Explained by the pipeline's
  registration report (an appendix): comparing the MOT stock (vehicles with a
  later MOT) with DfT's licensed count gives 0.97 in 2022. The old ratio fell
  mainly because DfT's SORN motorcycles doubled and bikes over 40 became
  exempt in 2018; about one bike in nine (small scooters, enduro and trials
  bikes) never takes an MOT. *How good is the data?* now uses that comparison.
- [ ] **Impossible Euro 6 values.** Filled Euro statuses that name a standard
  newer than the vehicle (`euro_check = 'later_than_date'`) fell from about
  10.3 million to 2.8 million vehicles: `backfill.min_vehicles` is now 5, and
  the DVSA-DVLA match requires the years to agree, which removed the worst
  donors. The pipeline notes that a minimum share of the group, or capping
  backfilled statuses at the schedule, would reduce it further. The Euro 6
  cars in 2005 have gone, so spreadsheet Example 3 now makes its point with
  the share of assumed values instead.
- [x] **New output added to MOT-pipline:**
  `quality/type_approval_by_test_class.csv` is now built by the pipeline and
  synced normally.
- [ ] **L4 is not mapped to a body type.** The body type rules map type
  approval L1–L3 to Motorcycles and L5–L7 to Other vehicles; L4 (motorcycle
  with sidecar) is in neither. Probably tiny in practice.
- [ ] **Postcode areas are copied back and carried forward.** The pipeline
  notes (`R/report_quality.R`, `R/dft_compare.R`) say the annualisation copies a
  vehicle's first-test postcode area back to its first registration, and
  carries its postcode area forward for two years after its last MOT. The
  first draft of the book assumed the opposite; the affected passages
  (*The MOT test*, *The life of a vehicle*, *Concepts and pitfalls*, *How
  good is the data?* and two worked examples) were corrected. Confirm the
  exact rules for the linkage stage.
- [x] **`vca_nox_iqr_mg_km` was blank for every vehicle** in the 3 December
  2026 build: the pipeline computed it after the NOx medians had replaced
  the listings. Fixed in the pipeline (8 December 2026 build).
- [ ] **Stale Set 7 sentence in the churn report.** Section 2 of
  `churn_tables_report.md` still says the Set 7A, 7B and 7C totals
  reconcile, but 7B and 7C were dropped in the December 2026 redesign. Fix
  in the pipeline's template (`reports/churn_tables_report.qmd`).
- [x] **Example results come from the 13 October 2026 parquet.** Rerun on
  the 3 December 2026 parquet (pipeline commit c8f8453).

### Facts to check

These background facts were written from general knowledge, not project
sources. Each needs confirming against an authoritative source and, ideally,
a reference.

- [ ] MOT history: introduced in 1960 for vehicles ten years old and over;
  first test at three years since 1967 (*The MOT test*).
- [ ] About 23,000 MOT testing stations in Great Britain (*The MOT test*).
- [ ] COVID-19: six-month MOT extension from 30 March 2020; tests needed
  again for vehicles due from 1 August 2020 (*The MOT test*).
- [ ] Northern Ireland: lift faults at DVA test centres in early 2020 and the
  temporary exemption certificates; vehicle registration moved to the DVLA in
  2014 (*The MOT test*, *Who holds vehicle data*).
- [ ] Historic vehicle exemption: vehicles over 40 years old exempt from the
  MOT since May 2018; electric goods vehicles registered before March 2015
  exempt (*The MOT test*).
- [ ] First MOT at one year for taxis, ambulances and passenger vehicles with
  9 or more seats (*Classifying vehicles*, from GOV.UK).
- [ ] CO2-based vehicle tax for cars registered from March 2001; WLTP from
  September 2017 for new models and September 2018 for all new cars
  (*Fuels, emissions and Euro standards*).
- [ ] ULEV definition (under 75 g/km CO2) and the usual CAZ and ULEZ minimum
  standards: Euro 4 petrol, Euro 6 diesel, Euro VI buses and lorries
  (*Fuels, emissions and Euro standards*).
- [ ] L category limits (speed, engine size, power and mass for L1e–L7e,
  from EU Regulation 168/2013) and the examples given (microcars, Renault
  Twizy as L7) (*Classifying vehicles*).
- [ ] Number plate formats: prefix plates from August 1983, six-monthly
  changes from 1999, suffix plates from 1963 (*Number plates*).
- [ ] SORN history: when it was introduced, and when annual renewal ended
  (*The life of a vehicle*, already a placeholder).
- [ ] Postcode history and counts: London districts from the 1850s–60s,
  national roll-out 1950s–1970s; about 120 areas, 3,000 districts, 11,000
  sectors and 1.8 million unit postcodes; 228 travel to work areas
  (*Geography*).
- [ ] Linkage method details written from the early draft (*Source data and
  linkage*): how mileage is shared between years, the 1 July straddle date,
  and the `is_new_vehicle` / `is_intertest` / `is_end_use` definitions.
