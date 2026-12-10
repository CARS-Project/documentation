

# How long do cars stay registered after their last MOT test? {#sec-eol-report .unnumbered}

::: {.callout-note title="One-off analysis"}
This appendix is `analysis/end_of_life/eol_report.md` from the MOT-pipline repository, copied into the book by `scripts/sync-pipeline.R`. Paths such as `outputs/...` refer to that repository. See @sec-maintaining. It was run by hand on the build it names, and is not yet rebuilt automatically with the pipeline.
:::


*A side investigation for the CARS project and the linkage team, October
2026. Code: `analysis/end_of_life/eol_analysis.R` (tables in `tables/`);
this report: `eol_report.qmd`. Aggregate counts only: no vehicle
details.*

## Summary

The annualisation keeps a vehicle in its postcode area for two
years after its last MOT year. We asked how long after the last MOT test
the MOT data needs to keep a car for its counts to match DfT’s licensing
statistics (licensed and SORN cars, VEH0124), and compared that with the
current rule.

- **The current rule keeps cars about a year too long.** It is
  equivalent to keeping a car for 34 months after its last test (cars
  aged 4-39, end of 2024). The MOT data matches DfT’s licensed and SORN
  count at 18-21 months in the three latest years. Under the current
  rule the MOT data counts 5.2% more cars aged 4-39 than DfT in 2024;
  with about 21 months it would match.
- **The right period depends strongly on age.** Cars under 13 years old
  almost never stay registered once they stop being tested (best fit 0-1
  months: they keep being tested until they leave). The period lengthens
  with age: about 10 months at 13-15 years, 20 at 16-19, 48 at 20-29,
  and more than 10 years for cars over 30, many of which are kept on
  SORN as classics. The current rule is too long for every age under 20
  and too short for older cars.
- **The MOT data cannot be matched to licensed cars alone.** Even
  counting only cars tested again after the snapshot, the MOT data holds
  more cars than DfT counts as licensed. Some cars that will be tested
  again are on SORN, in the motor trade or simply unlicensed at the
  time. Any rule based on the last test describes the *registered* fleet
  (licensed or SORN), not the licensed one.
- **Recommendation for the linkage stage.** Replace the fixed two-year
  carry-forward with an age-dependent period after the last test date
  (not the last test year): roughly 0-3 months under 13 years, 10 months
  at 13-15, 20 at 16-19, and about 4 years from 20. If one period is
  needed, about 21 months reproduces DfT’s count of registered cars aged
  4-39. Better still, use each vehicle’s full test history, which would
  also catch cars that leave and come back (Section 5).

## 1. Method

**The MOT side.** For a snapshot date D (31 December of each year, and
the end of each quarter), a car counts when it was first used by D and
either was tested again after D, or its last MOT test was no more than X
months before D. X runs from 0 (only cars tested again) to 120 months.
The MOT test dates run to 2026-09-27; only snapshots at least 12 months
earlier are used, so a car still in use always has a later test in the
data. A car’s last test is `final_test_date_DVSA` in the pipeline’s
enhanced table; the car counts by its `first_use_date`.

**The DfT side.** VEH0124 gives licensed and SORN cars at the end of
each year by year of first use (about 0.8M cars a year have no year of
first use; their year of manufacture stands in).

**Keeping out cars too young for a test.** A car has its first MOT at
three years (four in Northern Ireland), so younger cars are missing from
the MOT data for a reason that has nothing to do with leaving. The
annual comparison uses cohorts first used 4 to 39 years before D; at 40
years cars become exempt from the MOT. The quarterly comparison
(VEH0120, which has no year of first use) uses only generic models whose
last car was first used at least four years before D, so every car of
them has had a first test.

**The best X** is the X at which the MOT count equals the DfT count,
interpolated between whole months. The current rule’s equivalent X is
the X at which the MOT count equals the number of cars the annualisation places in
a real postcode area that year.

## 2. The overall fit

### Cars aged 4-39 at the end of each year: MOT counts against DfT

The best X (`x_total`) rises over the years: the earlier the snapshot,
the longer the time to the end of the MOT data, and the more cars that
were off the register at the snapshot but tested again later are counted
as present (Section 5). The latest years are the least affected.
`x_licensed` is 0 in every year (not shown): the cars tested again alone
outnumber DfT’s licensed cars.

- `dft_licensed`: DfT licensed cars
- `dft_total`: DfT licensed + SORN cars
- `mot_tested_after`: MOT cars tested again after the snapshot (X = 0)
- `mot_x12`: MOT cars with X = 12 months
- `mot_x24`: MOT cars with X = 24 months
- `mot_current_rule`: cars the annualisation places in a real postcode area (the
  current rule)
- `x_total`: months after the last test at which the MOT count equals
  DfT licensed + SORN
- `x_current_rule`: the current rule as months after the last test

| year | dft_licensed | dft_total | mot_tested_after | mot_x12 | mot_x24 | mot_current_rule | x_total | x_current_rule |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|
| 2014 | 21,834,269 | 23,273,991 | 22,487,163 | 24,151,765 | 25,877,480 | 27,064,255 | 5.84 | 32.17 |
| 2015 | 21,847,631 | 23,616,075 | 22,595,911 | 24,373,866 | 26,059,839 | 27,260,154 | 6.82 | 32.39 |
| 2016 | 21,992,232 | 24,094,531 | 22,628,065 | 24,598,480 | 26,396,931 | 27,608,779 | 8.88 | 32.66 |
| 2017 | 22,143,709 | 24,485,552 | 22,820,978 | 24,860,980 | 26,859,600 | 28,226,959 | 9.76 | 33.03 |
| 2018 | 22,550,397 | 25,076,725 | 23,337,649 | 25,255,971 | 27,329,987 | 28,937,777 | 10.84 | 33.53 |
| 2019 | 23,229,276 | 25,972,730 | 23,926,851 | 25,912,805 | 27,864,777 | 29,588,164 | 12.55 | 33.91 |
| 2020 | 24,116,932 | 27,115,540 | 25,080,321 | 26,542,783 | 28,564,085 | 30,211,298 | 16.17 | 34.12 |
| 2021 | 25,029,225 | 28,100,313 | 26,061,124 | 27,541,594 | 29,061,040 | 30,763,977 | 15.08 | 34.05 |
| 2022 | 25,978,874 | 29,150,315 | 26,913,249 | 28,367,341 | 29,863,307 | 31,030,663 | 18.00 | 33.25 |
| 2023 | 26,763,335 | 30,133,009 | 27,599,936 | 29,176,775 | 30,645,270 | 31,831,661 | 19.86 | 34.02 |
| 2024 | 26,836,398 | 30,347,092 | 27,448,434 | 29,193,306 | 30,780,199 | 31,919,384 | 20.96 | 33.63 |

![](eol_report_figures/curves-1.png)

**Figure 1.** How many cars aged 4-39 the MOT data holds at the end of
2019 and 2024 (blue) as X, the months a car is kept after its last MOT
test, runs from 0 to 60. The dashed red line is DfT’s licensed + SORN
count and the dotted orange line its licensed count (VEH0124); the red
vertical line is the best X, where blue meets dashed red, and the grey
one the current two-year rule expressed as months. The MOT count for
each X is the cars first used by the year end that were either tested
again afterwards or last tested no more than X months before it
(`curve_annual.csv`).

![](eol_report_figures/trend-1.png)

**Figure 2.** The best X for cars aged 4-39 at each year end (red),
against the current rule expressed as months after the last test (grey):
the `x_total` and `x_current_rule` columns of the table above
(`fit_annual.csv`). Each best X is interpolated between whole months. It
rises towards the latest years because cars that leave and come back
inflate the early snapshots (Section 5), so the latest values are the
most reliable.

## 3. By age

### Best X by age, 2022-2024

The median over the three latest year ends, and its range. Young cars
keep being tested until they leave the register, so almost none of them
is registered without a recent test; old cars are often kept on SORN
(`sorn_share`) without being tested. For cars aged 30-39 no X up to 120
months reaches DfT’s count. For cars under 10 the MOT count exceeds
DfT’s even at X = 0, which is why the best X is 0: cars in the motor
trade or unlicensed at the snapshot are tested again later.

- `age_band`: years since first use at the snapshot
- `dft_total`: DfT licensed + SORN cars (mean)
- `sorn_share`: share on SORN
- `best_x`: best X (months)
- `best_x_range`: its range over the three years
- `current_rule_x`: the current rule as months after the last test

| age_band | dft_total | sorn_share | best_x | best_x_range | current_rule_x |
|:---------|----------:|-----------:|-------:|:-------------|---------------:|
| 4-6      | 6,590,683 |       0.01 |    0.0 | 0.0 - 0.0    |           26.4 |
| 7-9      | 7,016,475 |       0.01 |    0.0 | 0.0 - 0.0    |           25.5 |
| 10-12    | 5,415,859 |       0.03 |    1.1 | 0.9 - 1.9    |           29.2 |
| 13-15    | 4,271,607 |       0.08 |   10.1 | 9.8 - 10.3   |           34.2 |
| 16-19    | 3,719,467 |       0.23 |   19.5 | 17.1 - 21.1  |           34.9 |
| 20-29    | 2,424,501 |       0.58 |   48.1 | 46.0 - 49.5  |           34.1 |
| 30-39    |   438,213 |       0.80 |     NA | over 120     |           21.8 |

![](eol_report_figures/age-1.png)

**Figure 3.** The best X for each age band (red dots, one for each of
the year ends 2022-2024) against the current rule expressed as months
after the last test (grey crosses), from `fit_annual.csv`. Each best X
is found as in the figures of Section 2, but counting only the cars of
that age band on both sides. A dot at 120 means no X up to ten years
reaches DfT’s count, as for every car aged 30-39.

## 4. Checks

### Quarterly check: generic models no longer sold (VEH0120)

Generic models whose last car was first used at least four years
earlier, so every car of them has had a first MOT. Their cars are older
than the fleet’s (the set grows each first quarter as more models
qualify, which causes the steps), so the best X is longer, in line with
the age gradient of Section 3, and it rises through each year as the
same cars age.

- `quarter`: end of quarter
- `n_models`: generic models in the set
- `dft_total`: DfT licensed + SORN cars
- `mot_tested_after`: MOT cars tested again after the quarter end
- `x_total`: best X (months)

| quarter | n_models | dft_total | mot_tested_after | x_total |
|:--------|---------:|----------:|-----------------:|--------:|
| 2015 Q4 |      775 | 1,118,986 |        1,032,407 |    7.42 |
| 2016 Q1 |      802 | 1,232,346 |        1,128,399 |    8.48 |
| 2016 Q2 |      802 | 1,198,484 |        1,087,616 |    8.88 |
| 2016 Q3 |      802 | 1,167,064 |        1,048,499 |    9.14 |
| 2016 Q4 |      802 | 1,150,326 |        1,015,218 |   10.63 |
| 2017 Q1 |      834 | 1,243,856 |        1,075,076 |   12.53 |
| 2017 Q2 |      834 | 1,220,063 |        1,034,425 |   13.92 |
| 2017 Q3 |      834 | 1,188,366 |          995,564 |   14.72 |
| 2017 Q4 |      834 | 1,159,982 |          963,373 |   15.67 |
| 2018 Q1 |      869 | 2,194,905 |        1,941,457 |   12.40 |
| 2018 Q2 |      869 | 2,146,373 |        1,880,824 |   13.23 |
| 2018 Q3 |      869 | 2,101,600 |        1,825,095 |   14.22 |
| 2018 Q4 |      869 | 2,063,159 |        1,774,880 |   15.44 |
| 2019 Q1 |      886 | 2,429,268 |        2,116,285 |   13.90 |
| 2019 Q2 |      886 | 2,378,882 |        2,034,489 |   14.82 |
| 2019 Q3 |      886 | 2,330,687 |        1,970,992 |   15.87 |
| 2019 Q4 |      886 | 2,284,626 |        1,919,510 |   16.87 |
| 2020 Q1 |      900 | 2,510,176 |        2,136,591 |   16.96 |
| 2020 Q2 |      900 | 2,463,782 |        2,113,095 |   17.62 |
| 2020 Q3 |      900 | 2,423,982 |        2,059,077 |   18.89 |
| 2020 Q4 |      900 | 2,377,209 |        1,984,664 |   20.25 |
| 2021 Q1 |      917 | 2,675,284 |        2,293,083 |   20.19 |
| 2021 Q2 |      917 | 2,629,133 |        2,256,079 |   21.06 |
| 2021 Q3 |      917 | 2,573,396 |        2,206,243 |   21.24 |
| 2021 Q4 |      917 | 2,534,157 |        2,145,862 |   22.00 |
| 2022 Q1 |      921 | 3,063,446 |        2,666,223 |   17.59 |
| 2022 Q2 |      921 | 3,015,234 |        2,622,555 |   19.17 |
| 2022 Q3 |      921 | 2,966,238 |        2,567,376 |   20.38 |
| 2022 Q4 |      921 | 2,928,280 |        2,500,988 |   21.91 |
| 2023 Q1 |      951 | 3,884,308 |        3,399,213 |   18.73 |
| 2023 Q2 |      951 | 3,839,188 |        3,338,219 |   20.27 |
| 2023 Q3 |      951 | 3,781,848 |        3,263,898 |   21.38 |
| 2023 Q4 |      951 | 3,730,834 |        3,179,457 |   22.53 |
| 2024 Q1 |      958 | 3,916,107 |        3,277,468 |   24.34 |
| 2024 Q2 |      958 | 3,859,562 |        3,208,235 |   24.58 |
| 2024 Q3 |      958 | 3,790,611 |        3,127,649 |   24.65 |
| 2024 Q4 |      958 | 3,711,774 |        3,036,391 |   25.20 |
| 2025 Q1 |      978 | 4,037,909 |        3,364,100 |   23.22 |
| 2025 Q2 |      978 | 3,972,071 |        3,270,969 |   23.43 |

![](eol_report_figures/quarterly-1.png)

**Figure 4.** The best X at the end of each quarter, for the cars of
generic models whose last car was first used at least four years
earlier, matched to DfT’s quarterly licensed + SORN counts (VEH0120) by
generic model (`fit_quarterly.csv`; the `x_total` column of the table
above). The steps at each first quarter are models joining the set as
they pass the four-year mark.

### Best X by make, cars aged 4-39, 2022-2024

The twelve makes with most cars. Audi, Volkswagen and Toyota have the
shortest periods, Renault, Peugeot and Citroen the longest; the spread
(about 12 to 25 months) shows that a single X is a compromise across
makes as well as across ages.

- `make`: make
- `dft_total`: DfT licensed + SORN cars aged 4-39 (median)
- `x_total`: best X (months, median)

| make       | dft_total | x_total |
|:-----------|----------:|--------:|
| AUDI       | 1,663,775 |   12.47 |
| VOLKSWAGEN | 2,628,049 |   15.37 |
| TOYOTA     | 1,510,551 |   16.22 |
| HONDA      |   961,532 |   16.27 |
| VAUXHALL   | 2,803,686 |   16.82 |
| MERCEDES   | 1,549,687 |   17.77 |
| BMW        | 1,844,184 |   18.03 |
| FORD       | 3,713,070 |   18.05 |
| NISSAN     | 1,494,858 |   18.66 |
| CITROEN    |   854,924 |   20.80 |
| PEUGEOT    | 1,262,452 |   23.55 |
| RENAULT    |   912,174 |   25.01 |

## 5. Limits

- **Cars that leave and come back.** Only each car’s last test date is
  available here, not its full history. A car off the register at a
  snapshot (SORN, unlicensed, in the trade, being restored) but tested
  again later counts as present at the snapshot. The earlier the
  snapshot, the longer the window for such returns, which is why the
  best X rises from 2014 to
  2024. The latest snapshots are the least affected, and even they are
        slightly biased towards a shorter X. The linkage team, who hold each
        test, could remove this by counting a car as present only
        between tests no more than a year or so apart.
- **Registered, not licensed.** DfT’s licensed + SORN count is the
  target because the MOT data cannot be matched to licensed cars alone
  (Section 2).
- **Unlicensed cars.** Cars that are neither licensed nor SORN (an
  expired licence with no declaration, or in the motor trade) are in
  neither DfT count, but many are tested again. This is why young
  cohorts’ MOT counts exceed DfT’s even at X = 0, and it pushes every
  best X slightly down.
- **Year of first use.** The MOT and DfT years of first use can differ
  for imports; aggregated over ages 4-39 this matters little, but it
  blurs the age bands’ edges.
- **Cars only.** Vans and motorcycles have different test and SORN
  patterns; the same method would work for them with VEH0124’s other
  body types.
- **Years and last test.** The current rule works on the last MOT
  *year*, so its period after the last test date is 24-35 months
  depending on the month of that test, about 33-34 months on average
  here.
