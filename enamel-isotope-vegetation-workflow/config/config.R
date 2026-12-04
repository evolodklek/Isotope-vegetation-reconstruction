# =============================================================================
# config/config.R  --  every analyst-chosen parameter lives here
# =============================================================================
# Change a value here, re-run scripts/01_prepare_data.R, and everything
# downstream updates. scripts/09_sensitivity_reclassification.R scans the
# most influential parameters (cl_shift_permil, open_threshold_diet).

config <- list()

# ---- Paths (relative to the project root) -----------------------------------
config$paths <- list(
  data_master   = file.path("data", "raw", "master_dataset.xlsx"),  # or .csv
  data_sheet    = 1,                                                # xlsx only
  collagen      = file.path("data", "collagen_validation.csv"),
  processed_dir = file.path("data", "processed"),
  processed_rds = file.path("data", "processed", "master_processed.rds"),
  out_fig       = file.path("output", "figures"),
  out_tab       = file.path("output", "tables")
)

# ---- Method parameters ------------------------------------------------------
config$method <- list(
  # Mass zones used to APPLY the correction (kg). Body mass 2000-5000 kg is
  # undefined (no taxon of the thesis dataset falls in that gap; a warning is
  # raised if one does).
  zone_mass_breaks_kg = c(A_max = 300, B_max = 2000, C_min = 5000),

  # Zone B: CL value is shifted by this amount (permil) in the direction of TJ.
  cl_shift_permil = 1.0,

  # Zone DIAGNOSIS from the TJ-CL offset (used in 02_zone_boundaries.R).
  offset_thr_pos = 0.5,    # offset > +0.5  -> Zone A
  offset_thr_neg = -1.0,   # offset < -1.0  -> Zone C

  # Habitat reference lines. Diet and enamel thresholds are 14 permil apart,
  # i.e. they are the SAME line expressed on two scales, not independent tests.
  open_threshold_diet   = -27,   # "C3 mean (Pushkina)" in the thesis figures
  open_threshold_enamel = -13
)

# ---- Parameter ranges scanned by 09_sensitivity_reclassification.R ----------
config$sensitivity <- list(
  cl_shift       = c(0, 0.5, 1, 1.5),
  open_threshold = c(-28, -27.5, -27, -26.5, -26)
)

# ---- Site harmonisation: lower-case spelling found in the data -> label ------
config$site_lookup <- c(
  "vogel" = "Swabian Jura", "vogelherdh\u00f6hle" = "Swabian Jura",
  "vogelherdh\u00f6hle, stuttgart" = "Swabian Jura",
  "vogelherdh\u00f6hle - swabian jura" = "Swabian Jura",
  "bock" = "Swabian Jura", "bocksteinh\u00f6hle" = "Swabian Jura",
  "bocksteinh\u00f6hle, stuttgart" = "Swabian Jura", "swabian jura" = "Swabian Jura",
  "villa" = "Bad Cannstatt", "villa seckendorff" = "Bad Cannstatt",
  "villa seck" = "Bad Cannstatt", "seck" = "Bad Cannstatt",
  "villa seckendorff - bad cannstatt" = "Bad Cannstatt",
  "unter" = "Bad Cannstatt", "\u00fcntert\u00fcrkheim" = "Bad Cannstatt",
  "untert\u00fcrkheim" = "Bad Cannstatt", "bad cannstatt" = "Bad Cannstatt",
  "mauer" = "Mauer", "mauer, karlsruhe" = "Mauer",
  "mosbach 2" = "Mosbach 2",
  "steinheim am der murr, combined" = "Steinheim, combined",
  "steinheim am der murr, stuttgart" = "Steinheim, combined",
  "steinheim, combined" = "Steinheim, combined",
  "steinheim am der murr, sammet" = "Steinheim, Sammet",
  "steinheim, sammet" = "Steinheim, Sammet"
)

# ---- Chronology (oldest -> youngest) ----------------------------------------
# !! VERIFY against the thesis before publishing. The original scripts disagree:
#    Bad Cannstatt = MIS 5 (openness figures) vs MIS 11 (Table S2 script);
#    Steinheim, Sammet = MIS 10 vs MIS 11. The values below follow the
#    openness-figure script.
config$chronology <- tibble::tribble(
  ~site,                 ~mis_label, ~mis_order,
  "Mauer",               "MIS 15",   1,
  "Mosbach 2",           "MIS 13",   2,
  "Steinheim, combined", "MIS 11",   3,
  "Steinheim, Sammet",   "MIS 10",   4,
  "Bad Cannstatt",       "MIS 5",    5,
  "Swabian Jura",        "MIS 3",    6
)

# ---- Taxa ---------------------------------------------------------------------
config$focal_taxa <- c(
  "Bison priscus", "Bos primigenius", "Cervus elaphus", "Dama dama",
  "Cervus acoronatus", "Coelodonta antiquitatis", "Equus ferus",
  "Equus mosbachensis", "Megaloceros giganteus", "Stephanorhinus hemitoechus"
)

# ---- Colours --------------------------------------------------------------------
config$site_colors <- c(
  "Mauer" = "#636EFA", "Mosbach 2" = "#EF553B", "Steinheim, combined" = "#00CC96",
  "Steinheim, Sammet" = "#19D3A2", "Bad Cannstatt" = "#AB63FA", "Swabian Jura" = "#FFA15A"
)

# ---- Benchmarks copied from the thesis figures (used only for cross-checks) ----
# Share (%) of specimens above the diet threshold per site, as plotted in the
# thesis. 03_site_openness.R recomputes these from the data and reports any
# difference, so you can confirm the repository reproduces the thesis numbers.
config$reference_open_signal <- c(
  "Mauer" = 14.3, "Mosbach 2" = 33.3, "Steinheim, combined" = 48.15,
  "Steinheim, Sammet" = 55, "Bad Cannstatt" = 50, "Swabian Jura" = 100
)
# REVEALS-LOVE "open + light woodland" benchmark (Pearce et al. 2023), drawn as
# a reference line only. NOT a like-for-like comparison (see README).
config$pearce_open_light_pct <- 80
