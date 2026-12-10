# Rebuild the whole book from the data snapshot in data/.
#
# Usage, from the book's root folder:
#   Rscript scripts/sync-pipeline.R   # 1. copy the latest pipeline outputs
#   Rscript scripts/run-examples.R    # 2. rerun the example queries (needs the parquet)
#   Rscript scripts/run-coverage.R    # 3. recount column coverage (needs the parquet)
#   Rscript scripts/run-values.R      # 4. resummarise column values (needs the parquet)
#   Rscript scripts/run-dates.R       #    and date patterns (needs the parquet)
#   Rscript scripts/rebuild.R         # 5. re-execute every chapter and render
#
# The pipeline's tools/update_book.R runs all of these in order.
#
# Before rendering, this checks that steps 1 to 4 describe the same build: the
# vehicle table's modification time recorded by the sync
# (data/pipeline/provenance.csv) must equal the one each parquet script wrote
# to its provenance.txt. Otherwise the topic chapters would describe one build
# and the dictionary's figures another. Set CARS_ALLOW_MIXED_BUILDS=1 to render
# anyway.
#
# The book uses Quarto's freeze, so a normal `quarto render` only re-executes
# chapters whose source changed. New data does not change the source, so this
# script clears the frozen results first and every chapter runs again.
# Commit _freeze/ afterwards: GitHub Actions renders from it without R.

prov <- utils::read.csv("data/pipeline/provenance.csv", stringsAsFactors = FALSE)
synced <- prov$value[prov$item == "parquet_modified"]
parquet_time <- function(f) {
  if (!file.exists(f)) return(NA_character_)
  x <- grep("^parquet_modified:", readLines(f), value = TRUE)
  if (length(x)) trimws(sub("^parquet_modified:", "", x[1])) else NA_character_
}
runs <- c(examples = "data/examples/provenance.txt",
          coverage = "data/coverage/provenance.txt",
          values = "data/values/provenance.txt",
          dates = "data/dates/provenance.txt")
seen <- vapply(runs, parquet_time, character(1))
no_sync <- length(synced) != 1 || is.na(synced)
bad <- no_sync | is.na(seen) | seen != (if (no_sync) "" else synced)
if (any(bad)) {
  msg <- paste0(
    "The book's data come from different builds. The sync (data/pipeline/provenance.csv) has the ",
    "vehicle table modified at ", if (length(synced)) synced[1] else "(no record)", " UTC; ",
    paste0("run-", names(seen)[bad], ".R has ", ifelse(is.na(seen[bad]), "no record", seen[bad]),
           collapse = "; "),
    ". Run the sync and those scripts on the same build (the pipeline's tools/update_book.R runs them all), ",
    "or set CARS_ALLOW_MIXED_BUILDS=1 to render anyway.")
  if (nzchar(Sys.getenv("CARS_ALLOW_MIXED_BUILDS"))) warning(msg, call. = FALSE) else stop(msg, call. = FALSE)
}

unlink("_freeze", recursive = TRUE)
status <- system2("quarto", "render")
if (status != 0) stop("quarto render failed")
message("Rendered to _book/. Commit data/, reports/ and _freeze/, then push.")
