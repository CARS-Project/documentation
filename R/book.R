# Helpers shared by every chapter. Each chapter that uses data starts with
#   source("R/book.R")
# (chunks run from the project root: execute-dir is set in _quarto.yml).
#
# Chapters read pipeline outputs only through read_pipeline() and
# read_example(), never from ../MOT-pipline directly, so the book can be
# rebuilt from the snapshot committed in data/. See chapters/maintaining.qmd.

suppressPackageStartupMessages({
  library(ggplot2)
})

knitr::opts_chunk$set(fig.width = 7, fig.height = 4.2, dpi = 150,
                      fig.align = "center")

# ---- Reading data ----------------------------------------------------------

pipeline_path <- function(...) {
  p <- file.path("data", "pipeline", ...)
  if (!file.exists(p)) {
    stop("Pipeline file missing: ", p, ". Add it to data/manifest.yml and ",
         "run scripts/sync-pipeline.R")
  }
  p
}

read_pipeline <- function(...) {
  utils::read.csv(pipeline_path(...), stringsAsFactors = FALSE,
                  check.names = FALSE, na.strings = c("", "NA"))
}

read_example <- function(name) {
  p <- file.path("data", "examples", paste0(name, ".csv"))
  if (!file.exists(p)) {
    stop("Example result missing: ", p, ". Run scripts/run-examples.R")
  }
  utils::read.csv(p, stringsAsFactors = FALSE, check.names = FALSE,
                  na.strings = "")
}

provenance <- function(item) {
  p <- read_pipeline("provenance.csv")
  p$value[p$item == item]
}

# ---- Formatting numbers for the text ---------------------------------------

fmt_n <- function(x, digits = 0) {
  formatC(round(x, digits), format = "f", digits = digits, big.mark = ",")
}
fmt_pct <- function(x, digits = 1) {
  paste0(formatC(100 * x, format = "f", digits = digits), "%")
}
fmt_m <- function(x, digits = 1) {
  paste0(formatC(x / 1e6, format = "f", digits = digits), " million")
}

kable <- function(x, ...) {
  knitr::kable(x, format.args = list(big.mark = ","), ...)
}

# ---- Charts ----------------------------------------------------------------
# Categorical slots in fixed order (validated reference palette); use at most
# four series per chart, folding the rest into "Other" or small multiples.

cars_cols <- c("#2a78d6", "#eb6834", "#1baf7a", "#eda100")
cars_seq <- c("#cde2fb", "#86b6ef", "#3987e5", "#1c5cab", "#0d366b")
ink <- "#0b0b0b"
ink_muted <- "#52514e"

theme_cars <- function(base_size = 11) {
  theme_minimal(base_size = base_size) +
    theme(
      plot.background = element_rect(fill = "white", colour = NA),
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(colour = "#e6e5e1", linewidth = 0.3),
      axis.text = element_text(colour = ink_muted),
      axis.title = element_text(colour = ink_muted),
      plot.title = element_text(colour = ink, face = "bold"),
      plot.title.position = "plot",
      legend.position = "top",
      legend.justification = "left",
      legend.title = element_blank(),
      strip.text = element_text(colour = ink, face = "bold", hjust = 0)
    )
}

scale_y_count <- function(...) {
  scale_y_continuous(labels = scales::label_number(scale_cut =
                                                     scales::cut_short_scale()),
                     ...)
}

# ---- Postcode areas --------------------------------------------------------

read_pca_boundaries <- function() {
  sf::st_read(pipeline_path("inputs", "postcode_areas_100m.gpkg"),
              quiet = TRUE)
}

# Codes in pca_YYYY that are not postcode areas
pca_statuses <- c("unborn", "dead", "unknown")

# ---- Data dictionary -------------------------------------------------------
# The chapters of the Data dictionary part each describe one group of columns
# of the vehicle table: the maximal table, vehicles_enhanced_maximal.parquet,
# of which the simplified table is a strict subset (in_simplified in the data
# dictionary). The groups are defined here, once, so the part's introduction
# can check that every column belongs to exactly one of them. Year-by-year
# columns are named with YYYY for the year.

# Size of one of the two vehicle table files, such as "16 GB", as
# scripts/sync-pipeline.R recorded it
table_gb <- function(which = c("maximal", "simplified")) {
  which <- match.arg(which)
  p <- read_pipeline("provenance.csv")
  v <- p$value[p$item == paste0(which, "_size_gb")]
  if (length(v) == 0 || is.na(v)) {
    stop("No ", which, " table size in data/pipeline/provenance.csv. ",
         "Run scripts/sync-pipeline.R")
  }
  sprintf("%.0f GB", as.numeric(v))
}

dict_groups <- list(
  identifiers = c("vehicle_id", "dup_vrm", "scope_mileage", "scope_pca",
                  "scope_born", "scope_dvla_activity"),
  registration = c("registration_DVSA", "registration_DVLA",
                   "registration_clean", "registration_at_first_test",
                   "plate_type", "plate_date",
                   "plate_date_from", "plate_date_to", "plate_location",
                   "vanity_plate", "plate_ever_changed_VES"),
  make_model = c("make_final", "model_final", "derivative_final",
                 "dft_genmodel", "dft_model", "make_method", "model_method",
                 "model_confidence", "make_DVSA", "model_DVSA", "make_DVLA",
                 "racf_link_level", "vca_link_level", "vca_guide_year",
                 "vca_n_listings"),
  vehicle_type = c("body_type", "body_type_src", "test_class",
                   "test_class_src", "test_class_ANON", "type_approval",
                   "type_approval_src", "type_approval_check", "typeApproval_DVLA",
                   "automatedVehicle_DVLA", "smmt_type"),
  colour = c("primaryColour_DVSA", "secondaryColour_DVSA", "colour_DVLA"),
  wheelplan = c("wheelplan", "wheelplan_src", "wheelplan_DVLA"),
  mass = c("revenue_weight", "revenue_weight_src", "revenueWeight_DVLA",
           "mass_kg", "kerb_weight_kg", "length_mm", "width_mm", "height_mm",
           "wheelbase_mm", "footprint_m2"),
  fuel_engine = c("fuel", "fuel_src", "fuel_check", "fuel_simple", "fuel_DFT",
                  "fuel_DFT_src", "fuel_DVSA", "fuelType_DVLA", "engine_cc",
                  "engine_cc_src", "engine_check", "engineSize_DVSA",
                  "engineCapacity_DVLA", "vca_powertrain", "vca_engine_kw",
                  "vca_gearbox", "vca_share_automatic", "vca_share_awd",
                  "vca_nedc_urban_l_100km", "vca_nedc_extra_urban_l_100km",
                  "vca_nedc_comb_l_100km", "vca_wltp_low_l_100km",
                  "vca_wltp_medium_l_100km", "vca_wltp_high_l_100km",
                  "vca_wltp_extra_high_l_100km", "vca_wltp_comb_l_100km",
                  "vca_wltp_comb_weighted_l_100km"),
  emissions = c("co2", "co2_src", "co2_check", "co2Emissions_DVLA",
                "euro_status", "euro_status_src", "euro_standard",
                "euro_check", "euroStatus_DVLA", "realDrivingEmissions_DVLA",
                "co2_nedc", "co2_wltp", "e_consumption_wh_km", "e_range_km",
                "vca_euro_substandard", "vca_nox_mg_km", "vca_nox_from",
                "vca_nox_iqr_mg_km", "vca_co_mg_km", "vca_thc_mg_km",
                "vca_thc_nox_mg_km", "vca_pm_mg_km", "vca_rde_nox_mg_km",
                "vca_rde_nox_urban_mg_km", "vca_noise_db"),
  dates = c("birth_date", "birth_date_source", "first_use_date",
            "first_use_source",
            "firstUsedDate_DVSA", "registrationDate_DVSA",
            "manufactureDate_DVSA", "monthOfFirstRegistration_DVLA",
            "monthOfFirstDvlaRegistration_DVLA", "yearOfManufacture_DVLA",
            "first_test_date_DVSA", "first_test_year_DVSA",
            "final_test_date_DVSA", "lastMotTestDate_DVSA",
            "final_test_year_DVSA", "last_mot_year"),
  mileage = c("mileage_YYYY", "legit_mileage_YYYY", "total_mileage",
              "odometer_est_YYYY"),
  location = c("pca_YYYY", "is_new_vehicle_YYYY", "is_intertest_YYYY",
               "is_end_use_YYYY"),
  dvla_status = c("taxStatus_DVLA", "taxDueDate_DVLA", "motStatus_DVLA",
                  "motExpiryDate_DVLA", "markedForExport_DVLA",
                  "ever_export_marked", "ever_SORN", "artEndDate_DVLA",
                  "dateOfLastV5CIssued_DVLA", "v5C_issue_date_ever_changed",
                  "change_in_other_VES_field", "dvla_match", "dvla_evidence",
                  "collectionDate_DVLA", "is_error", "error",
                  "n_VES_checks_to_linked_DVSA_regs",
                  "n_VES_checks_for_DVLA_reg", "n_VES_returns",
                  "first_VES_check", "first_VES_return", "last_VES_check",
                  "last_VES_return", "n_DVLA_makes")
)

# How a column's values are summarised over time: "numeric" and "date" by
# their quartiles, "categorical" by the share of each value, and "id" (unique
# to each vehicle) not at all. Used by scripts/run-values.R and the Values
# sections of the data dictionary chapters.
dict_ids <- c("vehicle_id", "registration_DVSA", "registration_DVLA",
              "registration_clean", "registration_at_first_test")
dict_coded <- c("test_class", "test_class_ANON", "euro_standard",
                "dvla_evidence", "ever_export_marked")

dict_kind <- function(column_name, column_type) {
  ifelse(column_name %in% dict_ids, "id",
  ifelse(column_name %in% dict_coded, "categorical",
  ifelse(column_type %in% c("DATE", "TIMESTAMP"), "date",
  ifelse(column_type %in% c("INTEGER", "BIGINT", "DOUBLE"), "numeric",
  "categorical"))))
}

# The data dictionary with year-by-year columns folded into one row each
# (column_name ending _YYYY), their missing share given as a range.
# in_simplified is TRUE for the columns also in the simplified table.
dict_columns <- function() {
  dd <- read_pipeline("outputs", "data_dictionary.csv")
  dd$stem <- sub("_[0-9]{4}$", "_YYYY", dd$column_name)
  do.call(rbind, lapply(split(dd, factor(dd$stem, unique(dd$stem))),
                        function(x) {
    rng <- range(x$pct_missing)
    data.frame(column_name = x$stem[1], column_type = x$column_type[1],
               source = x$source[1], description = x$description[1],
               in_simplified = x$in_simplified[1],
               missing = if (rng[1] == rng[2]) paste0(rng[1], "%")
                         else paste0(rng[1], "–", rng[2], "%"))
  }))
}

# Table of a group's columns, in the group's order
dict_table <- function(group) {
  cols <- dict_groups[[group]]
  d <- dict_columns()
  gone <- setdiff(cols, d$column_name)
  if (length(gone) > 0) {
    stop("Not in the data dictionary: ", paste(gone, collapse = ", "),
         ". Update dict_groups in R/book.R")
  }
  d <- d[match(cols, d$column_name), ]
  d$see <- see_links(cols)
  d$column_name <- paste0("`", d$column_name, "`")
  d$in_simplified <- ifelse(d$in_simplified, "Yes", "No")
  d <- d[c("column_name", "in_simplified", "column_type", "source",
           "description", "missing", "see")]
  kable(d, row.names = FALSE,
        col.names = c("Column", "Simplified", "Type", "Source", "Description",
                      "Missing", "See"))
}

# ---- Links from the dictionary to the topic chapters ----------------------
# data/variable_links.csv gives each dictionary column its topic chapter
# (chapters/topics/<topic>.qmd) and the anchors of the sections that explain
# how it is made (method_anchor) and how good it is (quality_anchor). The
# anchors are the pipeline's (`<a id="method-fuel"></a>`), so the links
# survive sections being renumbered or moved.

variable_links <- function() {
  utils::read.csv("data/variable_links.csv", stringsAsFactors = FALSE,
                  colClasses = "character", na.strings = character())
}

topic_chapter <- function(topic) {
  file.path("chapters", "topics", paste0(topic, ".qmd"))
}

# Every section anchor and the book page that holds it: the topic chapter
# that includes the section, else the stage-ordered pipeline report
anchor_pages <- function() {
  ids_in <- function(f) {
    x <- readLines(f, warn = FALSE, encoding = "UTF-8")
    sub('^<a id="([^"]+)"></a>$', "\\1", grep('^<a id="[^"]+"></a>$', x, value = TRUE))
  }
  pages <- character()
  for (f in list.files("chapters/topics/_synced", "\\.md$", full.names = TRUE)) {
    chapter <- topic_chapter(sub("\\.md$", "", basename(f)))
    if (file.exists(chapter)) pages[ids_in(f)] <- chapter
  }
  for (f in c("reports/methodology.md", "reports/data_quality_report.md")) {
    ids <- setdiff(ids_in(f), names(pages))
    pages[ids] <- f
  }
  pages
}

# Path of `page` from the folder `from` (both relative to the book's root)
page_link <- function(page, from) {
  a <- strsplit(page, "/")[[1]]
  b <- strsplit(from, "/")[[1]]
  n <- 0
  while (n < min(length(a) - 1, length(b)) && a[n + 1] == b[n + 1]) n <- n + 1
  paste(c(rep("..", length(b) - n), a[(n + 1):length(a)]), collapse = "/")
}

# The "See" cell for each column: Method and Quality links, or a link to the
# topic chapter for a column with neither. Stops when a column has no row in
# variable_links.csv or names an anchor the book does not have, so a new
# pipeline column cannot go unlinked.
see_links <- function(cols, from = "chapters/dictionary") {
  links <- variable_links()
  missing <- setdiff(cols, links$column_name)
  if (length(missing) > 0) {
    stop("No row in data/variable_links.csv for: ", paste(missing, collapse = ", "))
  }
  pages <- anchor_pages()
  vapply(cols, function(k) {
    l <- links[links$column_name == k, ]
    out <- character()
    for (kind in c("method", "quality")) {
      a <- l[[paste0(kind, "_anchor")]]
      if (!nzchar(a)) next
      if (!a %in% names(pages)) {
        stop("data/variable_links.csv: ", k, " names the anchor ", a,
             ", which no topic chapter or pipeline report has")
      }
      label <- if (kind == "method") "Method" else "Quality"
      out <- c(out, paste0("[", label, "](", page_link(pages[[a]], from), "#", a, ")"))
    }
    if (length(out) == 0) {
      chapter <- topic_chapter(l$topic)
      if (!file.exists(chapter)) stop("No topic chapter ", chapter, " for ", k)
      out <- paste0("[Topic](", page_link(chapter, from), ")")
    }
    paste(out, collapse = " · ")
  }, character(1), USE.NAMES = FALSE)
}

# A topic chapter's title, from its first heading
topic_title <- function(topic) {
  h <- grep("^# ", readLines(topic_chapter(topic), warn = FALSE, encoding = "UTF-8"),
            value = TRUE)[1]
  trimws(sub("\\{.*\\}\\s*$", "", sub("^# ", "", h)))
}

# The "Variables" list of a topic chapter: its columns, by dictionary chapter
# (in an `output: asis` chunk)
topic_variables <- function(topic) {
  links <- variable_links()
  cols <- links$column_name[links$topic == topic]
  if (length(cols) == 0) {
    cat("No column of the vehicle table belongs to this topic.\n")
    return(invisible(NULL))
  }
  for (g in names(dict_groups)) {
    mine <- intersect(dict_groups[[g]], cols)
    if (length(mine) == 0) next
    page <- file.path("chapters", "dictionary", paste0(gsub("_", "-", g), ".qmd"))
    title <- grep("^# ", readLines(page, warn = FALSE, encoding = "UTF-8"), value = TRUE)[1]
    title <- trimws(sub("\\{.*\\}\\s*$", "", sub("^# ", "", title)))
    cat("- [", title, "](", page_link(page, "chapters/topics"), "): ",
        paste0("`", mine, "`", collapse = ", "), "\n", sep = "")
  }
  cat("\n")
  invisible(NULL)
}

# The "Read more" box of a dictionary chapter: the topic chapters that
# explain its columns (in an `output: asis` chunk)
read_more <- function(group, from = "chapters/dictionary") {
  links <- variable_links()
  topics <- unique(links$topic[match(dict_groups[[group]], links$column_name)])
  topics <- topics[file.exists(topic_chapter(topics))]
  refs <- vapply(topics, function(t) {
    paste0("[", topic_title(t), "](", page_link(topic_chapter(t), from), ")")
  }, character(1))
  cat("::: {.callout-tip title=\"Read more\"}\n",
      "How these columns are made, how good they are and what to be careful ",
      "about, with the evidence: ",
      if (length(refs) > 1) paste0(paste(refs[-length(refs)], collapse = ", "), " and ",
                                   refs[length(refs)]) else refs,
      ". The *See* column of the table below links each column to its own ",
      "sections.\n:::\n\n", sep = "")
  invisible(NULL)
}

read_coverage <- function(name) {
  p <- file.path("data", "coverage", paste0(name, ".csv"))
  if (!file.exists(p)) {
    stop("Coverage table missing: ", p, ". Run scripts/run-coverage.R")
  }
  utils::read.csv(p, stringsAsFactors = FALSE, check.names = FALSE,
                  na.strings = "")
}

# Share of vehicles with a value, for each column, overall and by when the
# vehicles were first used
coverage_bands <- c("Before 2000" = -Inf, "2000–09" = 2000,
                    "2010–19" = 2010, "2020 on" = 2020)

coverage_share <- function(cols) {
  cv <- read_coverage("coverage_by_first_use_year")
  cv <- cv[cv$column_name %in% cols, ]
  cv$band <- cut(cv$first_use_year, c(coverage_bands, Inf), right = FALSE,
                 labels = names(coverage_bands))
  share <- function(x) sum(x$n_present) / sum(x$n_vehicles)
  out <- do.call(rbind, lapply(cols, function(k) {
    x <- cv[cv$column_name == k, ]
    by_band <- vapply(names(coverage_bands), function(b) {
      share(x[!is.na(x$band) & x$band == b, ])
    }, numeric(1))
    data.frame(column_name = k, all = share(x), t(by_band), check.names = FALSE)
  }))
  rownames(out) <- NULL
  out
}

coverage_table <- function(cols) {
  out <- coverage_share(cols)
  out[-1] <- lapply(out[-1], fmt_pct)
  out$column_name <- paste0("`", out$column_name, "`")
  kable(out, row.names = FALSE,
        col.names = c("Column", "All vehicles", names(coverage_bands)),
        align = c("l", rep("r", length(coverage_bands) + 1)))
}

# Long column names wrapped at underscores so they fit a narrow panel
wrap_name <- function(x, width = 21) {
  vapply(x, function(k) {
    parts <- strsplit(k, "(?<=_)", perl = TRUE)[[1]]
    lines <- parts[1]
    for (p in parts[-1]) {
      n <- length(lines)
      if (nchar(lines[n]) + nchar(p) > width) lines <- c(lines, p)
      else lines[n] <- paste0(lines[n], p)
    }
    paste(lines, collapse = "\n")
  }, character(1), USE.NAMES = FALSE)
}

# Height in inches of a coverage_plot(), for fig-height: !expr
coverage_height <- function(cols, ncol = 4) {
  0.7 + 1.45 * ceiling(length(cols) / ncol)
}

# Small multiples, one panel per column, by year of first use: the share of
# vehicles with a value or, with flags = TRUE, the share with the flag TRUE
coverage_plot <- function(cols, from = 1990, ncol = 4, flags = FALSE) {
  if (flags) {
    cv <- read_coverage("true_by_first_use_year")
    cv$n_present <- cv$n_true
  } else {
    cv <- read_coverage("coverage_by_first_use_year")
  }
  cv <- cv[cv$column_name %in% cols & !is.na(cv$first_use_year) &
             cv$first_use_year >= from &
             cv$first_use_year <= as.integer(format(Sys.Date(), "%Y")), ]
  cv$share <- cv$n_present / cv$n_vehicles
  cv$column_name <- factor(cv$column_name, cols)
  ggplot(cv, aes(first_use_year, share)) +
    geom_line(colour = cars_cols[1], linewidth = 0.7) +
    facet_wrap(~column_name, ncol = ncol,
               labeller = as_labeller(function(x) wrap_name(x))) +
    scale_y_continuous(labels = scales::label_percent(), limits = c(0, 1),
                       breaks = c(0, 0.5, 1)) +
    scale_x_continuous(breaks = seq(1990, 2020, 15)) +
    labs(x = "Year of first use",
         y = if (flags) "Vehicles with TRUE" else "Vehicles with a value") +
    theme_cars(base_size = 8) +
    theme(panel.spacing.x = grid::unit(1, "lines"),
          strip.text = element_text(colour = ink, face = "bold", hjust = 0,
                                    vjust = 0, lineheight = 0.9))
}

# Share with a value as text, for one column of coverage_share() output
cov_pct <- function(cs, col, band = "all", digits = 0) {
  fmt_pct(cs[[band]][cs$column_name == col], digits)
}

# Share with a value as text, for one column and year of first use
cov_year <- function(col, year, digits = 0) {
  cv <- read_coverage("coverage_by_first_use_year")
  x <- cv[cv$column_name == col & cv$first_use_year %in% year, ]
  fmt_pct(sum(x$n_present) / sum(x$n_vehicles), digits)
}

# ---- Values over time ------------------------------------------------------
# Charts of each column's values by year of first use (or by year, for the
# year-by-year columns), from the summaries made by scripts/run-values.R.

read_values <- function(name) {
  p <- file.path("data", "values", paste0(name, ".csv"))
  if (!file.exists(p)) {
    stop("Values table missing: ", p, ". Run scripts/run-values.R")
  }
  utils::read.csv(p, stringsAsFactors = FALSE, check.names = FALSE,
                  na.strings = "")
}

# Validated categorical order (slots 1-8), four more for the 12 values kept by
# scripts/run-values.R, then neutrals for Other and Blank
values_cols <- c(cars_cols, "#e87ba4", "#008300", "#6250d6", "#e34948",
                 "#0aa2c0", "#8f5a2b", "#23346e", "#a7a82a")
other_col <- "#a3a29b"
blank_col <- "#dddcd6"

# Vehicle colours are drawn in their own colour; values that are not a colour
# (such as "Not Stated") get muted violets, kept apart from the greys
vehicle_colours <- c(
  BLACK = "#1f1f1f", BLUE = "#2a5fb0", BROWN = "#7b4a24", GREEN = "#2e7d32",
  GREY = "#808080", GOLD = "#c9a227", MAROON = "#7a1f2b", ORANGE = "#ef7d1a",
  PINK = "#e889b4", PURPLE = "#6a3d9a", RED = "#c62828", SILVER = "#c4c4c4",
  TURQUOISE = "#1aa6a6", WHITE = "#ffffff", YELLOW = "#f2c500",
  BRONZE = "#9c6b30", BEIGE = "#d9c7a3", CREAM = "#f3e7c4"
)

colour_fills <- function(values) {
  key <- toupper(trimws(values))
  out <- unname(vehicle_colours[key])
  not_colour <- is.na(out)
  out[not_colour] <- rep_len(c("#9b8fc0", "#c8bfe0", "#6e6496"),
                             sum(not_colour))
  setNames(out, values)
}

values_data <- function(col) {
  by_year <- grepl("_YYYY$", col)
  d <- dict_columns()
  kind <- dict_kind(col, d$column_type[d$column_name == col])
  file <- paste0(if (kind %in% c("numeric", "date")) "numeric" else "categorical",
                 if (by_year) "_by_year" else "_by_first_use_year")
  v <- read_values(file)
  v <- v[v$column_name == col, ]
  v$period <- if (by_year) v$year else v$first_use_year
  list(v = v, kind = kind,
       x_lab = if (by_year) "Year" else "Year of first use",
       when = if (by_year) "by year" else "by year of first use")
}

# A log scale is used where the maximum dwarfs the upper quartile
values_log <- function(v) {
  all(v$min >= 0) && max(v$max) > 20 * max(v$q3, 1)
}

values_caption <- function(col) {
  x <- values_data(col)
  if (x$kind == "categorical") {
    return(sprintf("Share of vehicles by value of %s, %s.", col, x$when))
  }
  cap <- sprintf(
    "Minimum, quartiles and maximum of %s, %s, among vehicles with a value.",
    col, x$when)
  if (x$kind == "numeric" && values_log(x$v)) cap <- paste(cap, "Log scale.")
  if (x$kind == "date") {
    cap <- paste(cap, "Extreme minimums and maximums run off the chart.")
  }
  cap
}

values_plot <- function(col) {
  x <- values_data(col)
  v <- x$v
  if (x$kind == "categorical") {
    # Named so as not to clash with real values such as fuel "Other"
    grouped <- c(other = "All other values", blank = "Blank")
    v$label <- ifelse(v$group == "value", v$value, grouped[v$group])
    top <- unique(v[v$group == "value", c("label", "rank")])
    levs <- c(top$label[order(top$rank)], intersect(grouped, v$label))
    s <- aggregate(n_vehicles ~ period + label, data = v, FUN = sum)
    s <- merge(expand.grid(period = sort(unique(v$period)), label = levs,
                           stringsAsFactors = FALSE), s, all.x = TRUE)
    s$n_vehicles[is.na(s$n_vehicles)] <- 0
    s$share <- s$n_vehicles / ave(s$n_vehicles, s$period, FUN = sum)
    s$label <- factor(s$label, levs)
    is_colour <- col %in% dict_groups$colour
    if (is_colour) {
      fills <- c(colour_fills(top$label[order(top$rank)]),
                 setNames(c("#cdbb94", "#ece4d2"), grouped)[
                   setdiff(levs, top$label)])
      names(fills) <- levs
    } else {
      fills <- setNames(c(values_cols[seq_len(nrow(top))],
                          setNames(c(other_col, blank_col), grouped)[
                            setdiff(levs, top$label)]), levs)
    }
    return(
      ggplot(s, aes(period, share, fill = label)) +
        # Colour charts need a dark edge so that white and silver show
        geom_area(colour = if (is_colour) ink_muted else "white",
                  linewidth = 0.25) +
        scale_fill_manual(values = fills) +
        scale_y_continuous(labels = scales::label_percent(),
                           expand = c(0, 0)) +
        scale_x_continuous(expand = c(0, 0)) +
        labs(x = x$x_lab, y = "Share of vehicles") +
        theme_cars() +
        theme(legend.position = "right", legend.justification = "top",
              legend.key.size = grid::unit(0.8, "lines"))
    )
  }
  q <- c("min", "q1", "median", "q3", "max")
  if (x$kind == "date") {
    v[q] <- lapply(v[q], function(d) as.Date(d, origin = "1970-01-01"))
  }
  p <- ggplot(v, aes(period)) +
    geom_ribbon(aes(ymin = q1, ymax = q3, fill = "Q1 to Q3")) +
    geom_line(aes(y = min, linetype = "Minimum and maximum"),
              colour = ink_muted, linewidth = 0.4) +
    geom_line(aes(y = max, linetype = "Minimum and maximum"),
              colour = ink_muted, linewidth = 0.4) +
    geom_line(aes(y = median, colour = "Median"), linewidth = 0.7) +
    scale_fill_manual(values = c("Q1 to Q3" = cars_seq[2])) +
    scale_colour_manual(values = c("Median" = cars_cols[1])) +
    scale_linetype_manual(values = c("Minimum and maximum" = "22")) +
    labs(x = x$x_lab, y = NULL) +
    theme_cars()
  if (x$kind == "date") {
    span <- range(c(v$q1, v$q3))
    pad <- max(as.numeric(diff(span)) * 0.5, 5 * 365)
    p + scale_y_date() +
      coord_cartesian(ylim = c(span[1] - pad, span[2] + pad))
  } else if (values_log(v)) {
    p + scale_y_continuous(
      trans = scales::pseudo_log_trans(sigma = 1, base = 10),
      breaks = c(0, 10^(0:9)),
      labels = scales::label_number(scale_cut = scales::cut_short_scale()))
  } else {
    p + scale_y_continuous(
      labels = scales::label_number(scale_cut = scales::cut_short_scale()))
  }
}

# ---- Date patterns ---------------------------------------------------------
# Charts of the date columns on the dates page, from the summaries made by
# scripts/run-dates.R: agreement with a related date, the commonest single
# days (possible placeholders), and the spread over the week, month and year.

# Each date column is compared with a partner that it should equal or follow.
# expect: "same", "after" (col >= partner) or "before" (col <= partner).
# month: compare at month level, as one side is recorded to the month only.
date_partners <- data.frame(
  column_name = c("birth_date", "first_use_date", "firstUsedDate_DVSA",
                  "registrationDate_DVSA", "manufactureDate_DVSA",
                  "monthOfFirstRegistration_DVLA",
                  "monthOfFirstDvlaRegistration_DVLA",
                  "first_test_date_DVSA", "final_test_date_DVSA",
                  "lastMotTestDate_DVSA"),
  partner = c("first_use_date", "registrationDate_DVSA",
              "registrationDate_DVSA", "manufactureDate_DVSA",
              "firstUsedDate_DVSA", "firstUsedDate_DVSA",
              "monthOfFirstRegistration_DVLA", "first_use_date",
              "first_test_date_DVSA", "final_test_date_DVSA"),
  expect = c("before", "same", "same", "after", "before", "same", "after",
             "after", "after", "same"),
  month = c(FALSE, FALSE, FALSE, FALSE, FALSE, TRUE, TRUE, FALSE, FALSE,
            FALSE),
  stringsAsFactors = FALSE
)

# Signed bins of the difference column - partner, in days
date_bins <- c("> 5 years earlier", "1-5 years earlier",
               "1 month-1 year earlier", "1 day-1 month earlier", "Same day",
               "1 day-1 month later", "1 month-1 year later",
               "1-5 years later", "> 5 years later")

# Dates often used as placeholders
date_placeholders <- as.Date(c("1900-01-01", "1970-01-01", "2000-01-01",
                               "1899-12-30", "1901-01-01", "9999-12-31"))

read_dates <- function(name) {
  p <- file.path("data", "dates", paste0(name, ".csv"))
  if (!file.exists(p)) {
    stop("Dates table missing: ", p, ". Run scripts/run-dates.R")
  }
  utils::read.csv(p, stringsAsFactors = FALSE, check.names = FALSE,
                  na.strings = "")
}

date_panel_theme <- function() {
  theme_cars(base_size = 9) +
    theme(plot.title = element_text(size = 9.5),
          plot.subtitle = element_text(size = 8, colour = ink_muted),
          panel.grid.major.y = element_blank(),
          legend.position = "none")
}

date_diff_panel <- function(col) {
  pt <- date_partners[date_partners$column_name == col, ]
  d <- read_dates("date_diffs")
  d <- d[d$column_name == col, ]
  both <- d[d$bin %in% date_bins, ]
  n_both <- sum(both$n_vehicles)
  n_missing <- sum(d$n_vehicles[d$bin == "Partner missing"])
  n_col <- n_both + n_missing
  same <- if (pt$month) "Same month" else "Same day"
  labs_bins <- sub("Same day", same, date_bins)
  if (pt$month) labs_bins <- sub("1 day-1 month", "1 month", labs_bins)
  s <- data.frame(bin = date_bins, label = labs_bins)
  s$n <- both$n_vehicles[match(s$bin, both$bin)]
  s$n[is.na(s$n)] <- 0
  s$share <- s$n / max(n_both, 1)
  i <- seq_along(date_bins)
  s$fill <- ifelse(s$bin == "Same day", "same",
            ifelse((pt$expect == "after" & i < 5) |
                     (pt$expect == "before" & i > 5), "wrong", "other"))
  s$label <- factor(s$label, rev(labs_bins))
  s$text <- ifelse(s$share >= 0.0005, fmt_pct(s$share, 1),
                   ifelse(s$n > 0, "<0.1%", ""))
  rule <- switch(pt$expect, same = "expected to match",
                 after = "expected on or after",
                 before = "expected on or before")
  ggplot(s, aes(share, label, fill = fill)) +
    geom_col(width = 0.75) +
    geom_text(aes(label = text), hjust = -0.1, size = 2.6, colour = ink_muted) +
    scale_fill_manual(values = c(same = cars_cols[1], wrong = cars_cols[2],
                                 other = cars_seq[2])) +
    scale_x_continuous(labels = scales::label_percent(),
                       expand = expansion(mult = c(0, 0.25))) +
    labs(x = NULL, y = NULL,
         title = sprintf("Compared with %s", pt$partner),
         subtitle = sprintf("%s; orange is out of order. Partner missing for %s.",
                            paste0(toupper(substr(rule, 1, 1)),
                                   substring(rule, 2)),
                            fmt_pct(n_missing / max(n_col, 1), 1))) +
    date_panel_theme()
}

# The n_top days with the highest ratio, plus any placeholder date present
date_spike_panel <- function(col, n_top = 6) {
  sp <- read_dates("date_spikes")
  sp <- sp[sp$column_name == col, ]
  sp$date <- as.Date(sp$date)
  sp <- sp[order(-sp$ratio), ]
  sp <- sp[seq_len(nrow(sp)) <= n_top | sp$date %in% date_placeholders, ]
  # A month-only column puts a whole month on one day: compare with a month
  month <- date_month_only(col)
  if (month) sp$ratio <- sp$ratio / (365.25 / 12)
  rg <- read_dates("date_range")
  rg <- rg[rg$column_name == col, ]
  sp$fill <- ifelse(sp$date %in% date_placeholders, "placeholder",
             ifelse(format(sp$date, "%m-%d") %in% c("01-01", "12-31"),
                    "jan1", "other"))
  sp$label <- factor(format(sp$date), rev(format(sp$date)))
  sp$text <- sprintf("%s (%s)", fmt_n(sp$n_vehicles),
                     formatC(sp$ratio, format = "f", digits = 0, big.mark = ","))
  ggplot(sp, aes(ratio, label, fill = fill)) +
    geom_col(width = 0.75) +
    geom_text(aes(label = text), hjust = -0.05, size = 2.4, colour = ink_muted) +
    scale_fill_manual(values = c(placeholder = cars_cols[2],
                                 jan1 = cars_cols[4], other = cars_seq[3])) +
    scale_x_continuous(trans = "log10", breaks = 10^(0:3),
                       labels = scales::label_number(suffix = "x"),
                       expand = expansion(mult = c(0, 0.6))) +
    labs(x = sprintf("Times an average %s in that year",
                     if (month) "month" else "day"), y = NULL,
         title = "Most over-represented days",
         subtitle = sprintf("Vehicles (ratio). Before 1900: %s; after %s: %s.",
                            fmt_n(rg$n_before_1900), rg$extract_date,
                            fmt_n(rg$n_future))) +
    date_panel_theme()
}

date_calendar_panel <- function(col, unit) {
  cal <- read_dates("date_calendar")
  cal <- cal[cal$column_name == col & cal$unit == unit, ]
  keys <- switch(unit, weekday = 0:6, mday = 1:31, month = 1:12)
  s <- data.frame(key = keys)
  s$n <- cal$n_vehicles[match(s$key, cal$key)]
  s$n[is.na(s$n)] <- 0
  s$share <- s$n / sum(s$n)
  # Even spread; for day of month, days 29-31 occur in fewer months
  s$expected <- switch(unit,
    weekday = rep(1 / 7, 7),
    mday = c(rep(12, 28), 11.25, 11, 7) / 365.25,
    month = c(31, 28.25, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31) / 365.25)
  lab <- switch(unit,
    weekday = c("Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"),
    mday = ifelse(keys %in% c(1, 10, 20, 31), keys, ""),
    month = substr(month.abb, 1, 1))
  title <- switch(unit, weekday = "Day of week", mday = "Day of month",
                  month = "Month")
  ggplot(s, aes(factor(key), share)) +
    geom_col(fill = cars_cols[1], width = 0.8) +
    geom_errorbar(aes(ymin = expected, ymax = expected), width = 1,
                  linetype = "22", colour = ink, linewidth = 0.35) +
    scale_x_discrete(labels = lab) +
    scale_y_continuous(labels = scales::label_percent(accuracy = 1),
                       expand = expansion(mult = c(0, 0.05))) +
    labs(x = NULL, y = NULL, title = title) +
    date_panel_theme() +
    theme(panel.grid.major.x = element_blank(),
          panel.grid.major.y = element_line(colour = "#e6e5e1",
                                            linewidth = 0.3))
}

# Whether a column is recorded to the month only (nearly every date a 1st)
date_month_only <- function(col) {
  cal <- read_dates("date_calendar")
  cal <- cal[cal$column_name == col & cal$unit == "mday", ]
  sum(cal$n_vehicles[cal$key == 1]) >= 0.99 * sum(cal$n_vehicles)
}

date_plot <- function(col) {
  top <- patchwork::wrap_plots(date_diff_panel(col), date_spike_panel(col),
                               widths = c(1, 1))
  bottom <- if (date_month_only(col)) {
    patchwork::wrap_plots(date_calendar_panel(col, "month"),
                          patchwork::plot_spacer(), widths = c(1, 1))
  } else {
    patchwork::wrap_plots(date_calendar_panel(col, "weekday"),
                          date_calendar_panel(col, "mday"),
                          date_calendar_panel(col, "month"),
                          widths = c(0.8, 1.6, 1))
  }
  patchwork::wrap_plots(top, bottom, ncol = 1, heights = c(1.15, 1))
}

date_caption <- function(col) {
  pt <- date_partners[date_partners$column_name == col, ]
  month <- date_month_only(col)
  sprintf(paste0(
    "Patterns in %s. Top left: difference from %s%s. Top right: the single ",
    "days with most vehicles relative to an average day of their year; ",
    "orange marks common placeholder dates, yellow 1 January or 31 December (often a year recorded without a day). Bottom: share ",
    "of dates %s from 1990, with an even spread dashed.%s"),
    col, pt$partner, if (pt$month) ", by month" else "",
    if (month) "by month" else "by day of week, day of month and month",
    if (month) " Recorded to the month only." else "")
}

# The Values section of a dictionary chapter: one subsection per column, with
# its description and a chart of its values. Use in an `output: asis` chunk.
# With dates = TRUE, date columns get date_plot() instead of values_plot().
dict_values <- function(group, dates = FALSE) {
  d <- dict_columns()
  parts <- vapply(dict_groups[[group]], function(k) {
    row <- d[d$column_name == k, ]
    kind <- dict_kind(k, row$column_type)
    head <- sprintf("### `%s`\n\n%s.\n\n", k, sub("\\.$", "", row$description))
    if (kind == "id") {
      return(paste0(head, "Each value belongs to one vehicle, so the values ",
                    "are not summarised.\n\n"))
    }
    if (dates && kind == "date") {
      return(paste0(head, sprintf(
        "```{r}\n#| label: fig-dd-v-%s\n#| fig-cap: \"%s\"\n#| fig-height: 5.2\ndate_plot(\"%s\")\n```\n\n",
        gsub("[^a-z0-9]+", "-", tolower(k)), date_caption(k), k)))
    }
    if (nrow(values_data(k)$v) == 0) {
      return(paste0(head, "Blank for every vehicle in this build, so there ",
                    "are no values to show.\n\n"))
    }
    paste0(head, sprintf(
      "```{r}\n#| label: fig-dd-v-%s\n#| fig-cap: \"%s\"\n#| fig-height: %s\nvalues_plot(\"%s\")\n```\n\n",
      gsub("[^a-z0-9]+", "-", tolower(k)), values_caption(k),
      if (kind == "categorical") 3 else 2.8, k))
  }, character(1))
  knitr::knit_child(text = paste(parts, collapse = ""), quiet = TRUE,
                    envir = globalenv())
}
