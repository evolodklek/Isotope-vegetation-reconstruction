# =============================================================================
# 09_sensitivity_reclassification.R   (NEW - not part of the thesis analysis)
# How much do the conclusions depend on the analyst-chosen parameters?
#   A) Reclassification: for how many specimens does the open/closed class
#      (diet > threshold) differ between CL-only and TJ-only?
#   B) Parameter scan: site-level open signal for a grid of Zone-B shifts and
#      diet thresholds (config$sensitivity).
# Output: tables reclassification_*, sensitivity_scan; figures reclassification_*,
#         sensitivity_open_signal
# =============================================================================
source("R/00_setup.R")

dat <- load_processed()
thr <- config$method$open_threshold_diet

# ---- A) CL vs TJ classification ----------------------------------------------------------------
cls <- dat %>% filter(is.finite(d13c_cl), is.finite(d13c_tj)) %>%
  mutate(open_cl = d13c_cl > thr, open_tj = d13c_tj > thr, changes = open_cl != open_tj)

by_site  <- cls %>% group_by(site) %>%
  summarise(n = n(), n_changed = sum(changes), pct_changed = round(100 * mean(changes), 1), .groups = "drop")
by_taxon <- cls %>% group_by(mass_zone_calc, taxon) %>%
  summarise(n = n(), n_changed = sum(changes), pct_changed = round(100 * mean(changes), 1),
            mean_offset = round(mean(d13c_tj - d13c_cl), 2), .groups = "drop") %>%
  arrange(desc(pct_changed))
message("\nSpecimens whose open/closed class differs between CL and TJ (threshold ", thr, "):")
print(by_site); print(by_taxon)
save_table(by_site, "reclassification_by_site")
save_table(by_taxon, "reclassification_by_taxon")

p_re <- ggplot(by_taxon, aes(reorder(taxon, pct_changed), pct_changed, fill = mass_zone_calc)) +
  geom_col() + coord_flip() +
  scale_fill_manual(values = c("Zone A" = "#E36858", "Zone B" = "#2A9D8F", "Zone C" = "#4D4D4D"), na.value = "grey70") +
  labs(title = "Open/closed class differs between CL and TJ",
       x = NULL, y = "Specimens reclassified (%)", fill = "Mass zone") + theme_thesis()
save_plot(p_re, "reclassification_by_taxon", 9, 6)

# ---- B) Parameter scan -----------------------------------------------------------------------------
grid <- expand.grid(shift = config$sensitivity$cl_shift, threshold = config$sensitivity$open_threshold)
scan <- bind_rows(lapply(seq_len(nrow(grid)), function(i) {
  apply_zoned_correction(dat, shift = grid$shift[i]) %>%
    filter(is.finite(final_diet)) %>% group_by(site) %>%
    summarise(n = n(), open_pct = open_signal_pct(final_diet, grid$threshold[i]), .groups = "drop") %>%
    mutate(cl_shift = grid$shift[i], threshold = grid$threshold[i])
}))
save_table(scan, "sensitivity_scan")

range_tab <- scan %>% filter(threshold == thr) %>% group_by(site) %>%
  summarise(open_min = round(min(open_pct), 1), open_max = round(max(open_pct), 1),
            spread = round(open_max - open_min, 1), .groups = "drop")
message("\nOpen signal range across Zone-B shifts (threshold ", thr, "):")
print(range_tab)

scan$site <- factor(scan$site, levels = intersect(config$chronology$site, unique(scan$site)))
p_sc <- ggplot(scan, aes(cl_shift, open_pct, colour = site)) +
  geom_line() + geom_point(size = 1.8) +
  facet_wrap(~ threshold, labeller = label_both) +
  scale_colour_manual(values = config$site_colors, drop = FALSE) +
  labs(title = "Sensitivity of the open signal to the Zone-B shift and the diet threshold",
       x = "Zone-B CL shift (permil)", y = "Open signal (%)", colour = "Site") + theme_thesis()
save_plot(p_sc, "sensitivity_open_signal", 12, 7)
