# =============================================================================
# R/utils_data.R -- reading, column standardisation, site harmonisation
# =============================================================================

normalise_names <- function(x) {
  x <- tolower(trimws(x))
  x <- gsub("[^a-z0-9]+", "_", x)
  gsub("^_+|_+$", "", x)
}

to_num <- function(x) suppressWarnings(as.numeric(gsub(",", ".", as.character(x), fixed = TRUE)))

# canonical name = c(accepted normalised spellings, in order of priority).
# The master table headers described in the README AND the older per-script
# workbook headers (Taxa, Sites, corrected_value_CL, BM_group, ...) are accepted.
col_aliases <- list(
  taxon        = c("taxon", "taxa"),
  origin       = c("origin"),
  site         = c("sites", "site"),
  co3_content  = c("co3_content", "co3"),
  d13c_enamel  = c("d13c_vpdb", "d13c", "d13c_enamel"),
  d18o         = c("d_18o_smow", "d18o_smow", "d_18o", "d18o"),
  mesowear     = c("mesowear"),
  tooth        = c("tooth"),
  bm_kg        = c("bm_estimates_kg", "bm_estimates", "bm_kg"),
  bm_min_kg    = c("bm_min_kg", "bm_min"),
  bm_max_kg    = c("bm_max_kg", "bm_max"),
  physiology   = c("physiology"),
  formula      = c("formula"),
  ln_tj        = c("ln_tj"),
  ln_tj_min    = c("ln_tj_min"),
  ln_tj_max    = c("ln_tj_max"),
  eps_tj       = c("tj"),
  eps_tj_min   = c("tj_min"),
  eps_tj_max   = c("tj_max"),
  d13c_tj      = c("d13c_tj", "corrected_value_tj"),
  d13c_tj_min  = c("d13c_tj_min"),
  d13c_tj_max  = c("d13c_tj_max"),
  eps_cl       = c("cl"),
  d13c_cl      = c("d13c_cl", "corrected_value_cl"),
  d13c_cl_min  = c("d13c_cl_min"),
  d13c_cl_max  = c("d13c_cl_max"),
  mass_zone    = c("mass_zone", "bm_group"),
  method_label = c("method"),
  final_value  = c("final_values", "final_value", "final_carbon_value")
)

numeric_cols <- c("co3_content", "d13c_enamel", "d18o", "bm_kg", "bm_min_kg", "bm_max_kg",
                  "ln_tj", "ln_tj_min", "ln_tj_max", "eps_tj", "eps_tj_min", "eps_tj_max",
                  "d13c_tj", "d13c_tj_min", "d13c_tj_max", "eps_cl",
                  "d13c_cl", "d13c_cl_min", "d13c_cl_max", "final_value")

standardise_columns <- function(df) {
  norm <- make.unique(normalise_names(names(df)), sep = "_")
  names(df) <- norm
  out <- tibble::tibble(.rows = nrow(df))
  for (canon in names(col_aliases)) {
    hit <- intersect(col_aliases[[canon]], norm)
    if (length(hit)) out[[canon]] <- df[[hit[1]]]
  }
  # The master table has two "Reference" columns: isotope data, then body mass.
  refs <- grep("^reference", norm, value = TRUE)
  if (length(refs) >= 1) out$ref_isotope <- as.character(df[[refs[1]]])
  if (length(refs) >= 2) out$ref_bm      <- as.character(df[[refs[2]]])

  num <- intersect(numeric_cols, names(out))
  out[num] <- lapply(out[num], to_num)
  chr <- intersect(c("taxon", "origin", "site", "physiology", "mass_zone"), names(out))
  out[chr] <- lapply(out[chr], function(x) trimws(as.character(x)))
  out
}

read_master <- function(path, sheet = 1) {
  if (!file.exists(path)) {
    stop("Master dataset not found: ", path,
         "\nPlace it there (see data/README.md and data/templates/).", call. = FALSE)
  }
  ext <- tolower(tools::file_ext(path))
  raw <- if (ext %in% c("xlsx", "xls")) {
    suppressMessages(readxl::read_excel(path, sheet = sheet, .name_repair = "unique"))
  } else {
    suppressMessages(readr::read_csv(path, show_col_types = FALSE, name_repair = "unique"))
  }
  standardise_columns(raw)
}

harmonise_site <- function(x, lookup = config$site_lookup) {
  key <- tolower(trimws(x))
  out <- unname(lookup[key])
  ifelse(is.na(out), trimws(x), out)
}

require_cols <- function(df, cols) {
  miss <- setdiff(cols, names(df))
  if (length(miss)) {
    stop("Missing required column(s): ", paste(miss, collapse = ", "),
         "\nColumns found: ", paste(names(df), collapse = ", "), call. = FALSE)
  }
  invisible(TRUE)
}

load_processed <- function() {
  p <- config$paths$processed_rds
  if (!file.exists(p)) stop("Processed data not found. Run scripts/01_prepare_data.R first.", call. = FALSE)
  readRDS(p)
}
