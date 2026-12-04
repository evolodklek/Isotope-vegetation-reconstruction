# =============================================================================
# 01_prepare_data.R
# Read the master dataset -> standardise columns -> harmonise sites ->
# apply the zoned CL/TJ correction -> consistency checks -> save.
# Input : data/raw/master_dataset.(xlsx|csv)
# Output: data/processed/master_processed.rds, output/tables/master_processed.csv
# =============================================================================
source("R/00_setup.R")

dat <- read_master(config$paths$data_master, sheet = config$paths$data_sheet)
require_cols(dat, c("taxon", "d13c_enamel", "bm_kg", "d13c_cl", "d13c_tj"))

if (!"origin" %in% names(dat)) dat$origin <- if ("site" %in% names(dat)) dat$site else NA_character_
if (!"site"   %in% names(dat)) dat$site   <- dat$origin
dat <- dat %>%
  mutate(site = harmonise_site(site), specimen_id = row_number())

unknown_sites <- setdiff(unique(dat$site), config$chronology$site)
if (length(unknown_sites)) {
  warning("Sites not in config$chronology (add them or fix config$site_lookup): ",
          paste(unknown_sites, collapse = " | "), call. = FALSE)
}

dat <- apply_zoned_correction(dat)

# ---- Checks -------------------------------------------------------------------
message("\nSpecimens: ", nrow(dat), " | taxa: ", n_distinct(dat$taxon),
        " | sites: ", n_distinct(dat$site))
print(dat %>% count(site, name = "n_specimens"))
print(dat %>% count(mass_zone_calc, name = "n_specimens"))

gap <- dat %>% filter(is.na(mass_zone_calc), is.finite(bm_kg))
if (nrow(gap)) {
  warning(nrow(gap), " specimen(s) fall in the undefined mass range (", 
          config$method$zone_mass_breaks_kg[["B_max"]], "-",
          config$method$zone_mass_breaks_kg[["C_min"]], " kg): ",
          paste(unique(gap$taxon), collapse = ", "), call. = FALSE)
}

message("\nRecomputing diet from epsilon columns (tolerance 0.05 permil):")
print(check_diet_consistency(dat))

if ("final_value" %in% names(dat)) {
  d <- abs(dat$final_diet - dat$final_value)
  message("\nFinal values vs 'Final values' column of the master table: max |diff| = ",
          round(suppressWarnings(max(d, na.rm = TRUE)), 3), " permil; ",
          sum(d > 0.05, na.rm = TRUE), " specimen(s) differ by > 0.05")
}
if ("mass_zone" %in% names(dat)) {
  z_tab <- str_extract(dat$mass_zone, "Zone [ABC]")
  bad <- which(!is.na(z_tab) & !is.na(dat$mass_zone_calc) & z_tab != dat$mass_zone_calc)
  message("Mass zone vs 'Mass zone' column of the master table: ", length(bad), " mismatch(es)")
}

saveRDS(dat, config$paths$processed_rds)
save_table(dat, "master_processed")
