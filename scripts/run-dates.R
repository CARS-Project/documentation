# Summarise the date columns of the vehicle table for the date pattern charts
# on the dates page of the data dictionary (date_plot() in R/book.R). Saves the
# results to data/dates/, where the book reads them.
#
# Usage, from the book's root folder:
#   Rscript scripts/run-dates.R
#
# The vehicle table is CARS_PARQUET, or
# <MOT_PIPELINE_DIR>/outputs/vehicles_enhanced_maximal.parquet. DuckDB's memory
# limit is DUCKDB_MEMORY_LIMIT (default 16GB). Every row is used.
#
# For each column in date_partners (R/book.R):
#   date_calendar.csv  vehicles by day of week (0 = Sunday), day of month and
#     month, for dates from 1990 to the extract date
#   date_spikes.csv    the days with most vehicles relative to an average day
#     of their year (ratio), among days with at least min_spike vehicles,
#     plus any common placeholder date that occurs
#   date_range.csv     vehicles with a date before 1900, 1900-1989, 1990 to the
#     extract date, after the extract date, and with no date
#   date_diffs.csv     vehicles by the signed difference from the partner
#     column (date_bins), or "Partner missing"
# The extract date is the latest final MOT test date not in the future.

source("R/book.R")
n_spikes <- 15
min_spike <- 50

pipeline_dir <- Sys.getenv("MOT_PIPELINE_DIR", "../MOT-pipline")
parquet <- Sys.getenv(
  "CARS_PARQUET",
  file.path(pipeline_dir, "outputs", "vehicles_enhanced_maximal.parquet")
)
if (!file.exists(parquet)) stop("Vehicle table not found: ", parquet)
parquet <- normalizePath(parquet, winslash = "/")

con <- DBI::dbConnect(duckdb::duckdb())
on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
invisible(DBI::dbExecute(con, sprintf("SET memory_limit = '%s'",
                            Sys.getenv("DUCKDB_MEMORY_LIMIT", "16GB"))))
out_dir <- "data/dates"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
src <- sprintf("read_parquet('%s')", parquet)

timed <- function(label, expr) {
  t0 <- Sys.time()
  res <- expr
  message(sprintf("%s: %.0f s", label,
                  as.numeric(difftime(Sys.time(), t0, units = "secs"))))
  res
}
q <- function(sql) DBI::dbGetQuery(con, sql)

extract <- as.Date(q(sprintf(
  "SELECT max(final_test_date_DVSA) AS d FROM %s
   WHERE final_test_date_DVSA <= DATE '%s'", src, Sys.Date()))$d)
message("Extract date: ", extract)
ph <- paste(sprintf("DATE '%s'", date_placeholders), collapse = ", ")

calendar <- list(); spikes <- list(); ranges <- list(); diffs <- list()

for (i in seq_len(nrow(date_partners))) {
  k <- date_partners$column_name[i]
  p <- date_partners$partner[i]
  month <- date_partners$month[i]

  # Daily counts, from one scan of the column
  timed(paste(k, "daily"), invisible(DBI::dbExecute(con, sprintf(
    "CREATE OR REPLACE TEMP TABLE daily AS
     SELECT CAST(\"%s\" AS DATE) AS d, count(*) AS n FROM %s GROUP BY 1",
    k, src))))

  calendar[[k]] <- cbind(column_name = k, q(sprintf(
    "WITH x AS (SELECT * FROM daily
                WHERE d BETWEEN DATE '1990-01-01' AND DATE '%s')
     SELECT 'weekday' AS unit, dayofweek(d) AS key, sum(n) AS n_vehicles
       FROM x GROUP BY 2
     UNION ALL SELECT 'mday', day(d), sum(n) FROM x GROUP BY 2
     UNION ALL SELECT 'month', month(d), sum(n) FROM x GROUP BY 2
     ORDER BY 1, 2", extract)))

  # Ratio to an average day of the year, counting days with no vehicles
  spikes[[k]] <- cbind(column_name = k, q(sprintf(
    "WITH y AS (SELECT d, n,
                  sum(n) OVER (PARTITION BY year(d)) /
                    (CASE WHEN year(d) %% 4 = 0 THEN 366 ELSE 365 END)
                    AS avg_day
                FROM daily WHERE d IS NOT NULL),
          r AS (SELECT d AS date, n AS n_vehicles, n / avg_day AS ratio,
                  d IN (%s) AS placeholder
                FROM y)
     (SELECT * FROM r WHERE n_vehicles >= %d ORDER BY ratio DESC LIMIT %d)
     UNION
     (SELECT * FROM r WHERE placeholder)
     ORDER BY ratio DESC", ph, min_spike, n_spikes)))

  ranges[[k]] <- cbind(column_name = k, extract_date = format(extract), q(sprintf(
    "SELECT
       coalesce(sum(n) FILTER (WHERE d < DATE '1900-01-01'), 0) AS n_before_1900,
       coalesce(sum(n) FILTER (WHERE d >= DATE '1900-01-01'
                               AND d < DATE '1990-01-01'), 0) AS n_1900_1989,
       coalesce(sum(n) FILTER (WHERE d >= DATE '1990-01-01'
                               AND d <= DATE '%s'), 0) AS n_1990_extract,
       coalesce(sum(n) FILTER (WHERE d > DATE '%s'), 0) AS n_future,
       coalesce(sum(n) FILTER (WHERE d IS NULL), 0) AS n_missing
     FROM daily", extract, extract)))

  a <- sprintf("CAST(\"%s\" AS DATE)", k)
  b <- sprintf("CAST(\"%s\" AS DATE)", p)
  if (month) {
    a <- sprintf("date_trunc('month', %s)", a)
    b <- sprintf("date_trunc('month', %s)", b)
  }
  diffs[[k]] <- cbind(column_name = k, partner = p, timed(paste(k, "diffs"),
    q(sprintf(
    "WITH x AS (SELECT date_diff('day', %s, %s) AS dd FROM %s
                WHERE \"%s\" IS NOT NULL)
     SELECT CASE
         WHEN dd IS NULL THEN 'Partner missing'
         WHEN dd < -1826 THEN '%s' WHEN dd < -365 THEN '%s'
         WHEN dd < -31 THEN '%s' WHEN dd < 0 THEN '%s'
         WHEN dd = 0 THEN '%s' WHEN dd <= 31 THEN '%s'
         WHEN dd <= 365 THEN '%s' WHEN dd <= 1826 THEN '%s'
         ELSE '%s' END AS bin,
       count(*) AS n_vehicles
     FROM x GROUP BY 1", b, a, src, k,
    date_bins[1], date_bins[2], date_bins[3], date_bins[4], date_bins[5],
    date_bins[6], date_bins[7], date_bins[8], date_bins[9]))))
}

write_out <- function(x, name) {
  write.csv(do.call(rbind, unname(x)), file.path(out_dir, paste0(name, ".csv")),
            row.names = FALSE, na = "")
}
write_out(calendar, "date_calendar")
write_out(spikes, "date_spikes")
write_out(ranges, "date_range")
write_out(diffs, "date_diffs")

writeLines(c(
  paste("parquet:", parquet),
  paste("parquet_modified:", format(file.mtime(parquet), "%Y-%m-%d %H:%M", tz = "UTC")),
  paste("extract_date:", format(extract)),
  paste("run_at:", format(Sys.time(), "%Y-%m-%d %H:%M"))
), file.path(out_dir, "provenance.txt"))
