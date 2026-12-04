# Run the whole workflow from the project root:  source("scripts/run_all.R")
scripts <- c("01_prepare_data.R", "02_zone_boundaries.R", "03_site_openness.R",
             "04_plot_method_scheme.R", "05_plot_raw_vs_diet.R", "06_paired_comparison.R",
             "07_biplots_d13C_d18O.R", "08_collagen_validation.R", "09_sensitivity_reclassification.R")
optional <- c("03b_interactive_openness_figure.R")   # needs plotly + htmlwidgets

run_one <- function(s) {
  message("\n=== ", s, " ===")
  tryCatch(source(file.path("scripts", s), local = new.env()),
           error = function(e) message("FAILED: ", s, " -> ", conditionMessage(e)))
}
for (s in scripts) run_one(s)
if (all(vapply(c("plotly", "htmlwidgets"), requireNamespace, logical(1), quietly = TRUE))) {
  for (s in optional) run_one(s)
} else message("\nSkipped optional interactive figure (plotly/htmlwidgets not installed).")
message("\nDone. See output/figures and output/tables.")
