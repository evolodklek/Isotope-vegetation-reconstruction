# =============================================================================
# 02_zone_boundaries.R
# How the CL-TJ offset depends on body mass, and where the zones fall.
#   * taxon-level offset vs ln(body mass) with a quadratic fit
#   * zones diagnosed from the offset thresholds (config$method$offset_thr_*)
#   * NEW: mass values at which the fitted curve crosses the thresholds
#   * agreement check: mass-based zones (applied) vs offset-based zones (diagnosed)
# Output: figures zone_boundaries_*, tables table_S2_*, zone_boundaries_derived
# =============================================================================
source("R/00_setup.R")

dat <- load_processed()
require_cols(dat, c("taxon", "site", "bm_kg", "bm_min_kg", "bm_max_kg",
                    "d13c_tj", "d13c_tj_min", "d13c_tj_max", "d13c_cl"))

thr_pos <- config$method$offset_thr_pos
thr_neg <- config$method$offset_thr_neg

dat <- dat %>%
  filter(is.finite(bm_kg), bm_kg > 0, is.finite(bm_min_kg), bm_min_kg > 0,
         is.finite(bm_max_kg), bm_max_kg > 0) %>%
  mutate(offset     = d13c_tj - d13c_cl,           # TJ - CL, permil
         offset_min = d13c_tj_min - d13c_cl,
         offset_max = d13c_tj_max - d13c_cl,
         ln_bm = log(bm_kg), ln_bm_min = log(bm_min_kg), ln_bm_max = log(bm_max_kg))

taxon_sum <- dat %>%
  group_by(site, taxon) %>%
  summarise(n = n(), bm_mean = mean(bm_kg),
            ln_bm_mean = mean(ln_bm), ln_bm_lo = mean(ln_bm_min), ln_bm_hi = mean(ln_bm_max),
            offset_mean = mean(offset, na.rm = TRUE),
            offset_lo = mean(pmin(offset_min, offset_max), na.rm = TRUE),
            offset_hi = mean(pmax(offset_min, offset_max), na.rm = TRUE),
            .groups = "drop") %>%
  mutate(zone_by_offset = case_when(offset_mean > thr_pos ~ "Zone A",
                                    offset_mean < thr_neg ~ "Zone C",
                                    TRUE ~ "Zone B"),
         zone_by_mass = assign_mass_zone(bm_mean)) %>%
  filter(is.finite(offset_mean), is.finite(ln_bm_mean))   # lm() would drop NA rows and misalign fitted()

# ---- Zone extents (per site and zone, as in the thesis figure) -------------------
zone_ranges <- taxon_sum %>%
  group_by(site, zone_by_offset) %>%
  summarise(xmin = min(ln_bm_lo), xmax = max(ln_bm_hi),
            taxa = paste(taxon, collapse = ", "), .groups = "drop")

zone_cols <- c("Zone A" = "#E36858", "Zone B" = "#2A9D8F", "Zone C" = "#4D4D4D")
site_cols <- config$site_colors

p_range <- ggplot() +
  geom_rect(data = zone_ranges,
            aes(xmin = xmin, xmax = xmax, ymin = -Inf, ymax = Inf, fill = zone_by_offset),
            alpha = 0.16, inherit.aes = FALSE) +
  geom_hline(yintercept = 0, colour = "grey30") +
  geom_hline(yintercept = c(thr_neg, thr_pos), linetype = "dashed", colour = "grey40") +
  geom_segment(data = taxon_sum, aes(x = ln_bm_lo, xend = ln_bm_hi, y = offset_mean, yend = offset_mean),
               colour = "grey35") +
  geom_segment(data = taxon_sum, aes(x = ln_bm_mean, xend = ln_bm_mean, y = offset_lo, yend = offset_hi),
               colour = "grey35") +
  geom_smooth(data = taxon_sum, aes(ln_bm_mean, offset_mean), method = "lm",
              formula = y ~ poly(x, 2), se = FALSE, colour = "black", linewidth = 0.8) +
  geom_point(data = taxon_sum, aes(ln_bm_mean, offset_mean, colour = site), size = 2.2) +
  ggrepel::geom_text_repel(data = taxon_sum, aes(ln_bm_mean, offset_mean, label = taxon),
                           size = 2.8, max.overlaps = Inf, show.legend = FALSE) +
  scale_fill_manual(values = zone_cols, name = "Zone (by offset)") +
  scale_colour_manual(values = site_cols, drop = FALSE, name = "Site") +
  labs(title = "Zone boundaries based on body-mass ranges",
       x = "ln body mass (kg)", y = expression(delta^{13}*C~offset~"(TJ - CL, \u2030)")) +
  theme_thesis()
save_plot(p_range, "zone_boundaries_range", 10, 6.5)

# ---- Quadratic fit and derived boundaries ------------------------------------------
fit <- lm(offset_mean ~ ln_bm_mean + I(ln_bm_mean^2), data = taxon_sum)
print(summary(fit))
message("RMSE of taxon-level fit: ", round(sqrt(mean(residuals(fit)^2)), 3), " permil")

x_rng <- range(taxon_sum$ln_bm_mean)
derived <- bind_rows(lapply(c(upper = thr_pos, lower = thr_neg), function(tg) {
  r <- solve_quadratic(fit, tg, x_rng)
  tibble(offset_threshold = tg, ln_bm = r, bm_kg = exp(r))
}), .id = "threshold")
message("\nBody mass at which the fitted offset curve crosses the thresholds:")
print(derived)
if (!nrow(derived)) message("(no crossing inside the observed ln-mass range)")
save_table(derived, "zone_boundaries_derived")

taxon_sum <- taxon_sum %>% mutate(fit = fitted(fit), resid = residuals(fit))
p_resid <- ggplot(taxon_sum, aes(ln_bm_mean, resid, colour = site)) +
  geom_hline(yintercept = 0, linetype = "dashed") + geom_point(size = 2.2) +
  ggrepel::geom_text_repel(aes(label = taxon), size = 2.8, max.overlaps = Inf, show.legend = FALSE) +
  scale_colour_manual(values = site_cols, drop = FALSE) +
  labs(title = "Residuals of the quadratic offset fit", x = "ln body mass (kg)",
       y = "Residual (\u2030)", colour = "Site") + theme_thesis()
save_plot(p_resid, "zone_boundaries_residuals", 8, 5)

# ---- Agreement: applied (mass) vs diagnosed (offset) zones -------------------------
agree <- taxon_sum %>% select(site, taxon, bm_mean, offset_mean, zone_by_mass, zone_by_offset) %>%
  mutate(agrees = zone_by_mass == zone_by_offset)
message("\nTaxon/site combinations where mass-based and offset-based zones disagree:")
print(agree %>% filter(is.na(agrees) | !agrees))
save_table(agree, "zone_agreement")

# ---- Table S2-style summary by taxon, site and mass bin -------------------------------
tbl_s2 <- dat %>%
  left_join(config$chronology, by = "site") %>%
  mutate(mass_range_kg = cut(bm_kg, breaks = c(0, 100, 300, 1000, 2000, 5000, Inf),
                             labels = c("<=100", "100-300", "300-1000", "1000-2000", "2000-5000", ">5000"))) %>%
  group_by(mis_label, site, taxon, mass_range_kg) %>%
  summarise(n = n(), mean_bm_kg = round(mean(bm_kg)),
            mean_offset = round(mean(offset, na.rm = TRUE), 2),
            sd_offset = round(sd(offset, na.rm = TRUE), 2), .groups = "drop") %>%
  mutate(zone = case_when(mean_offset >  0.5 ~ "Zone A", mean_offset < -0.5 ~ "Zone C", TRUE ~ "Zone B"),
         suggested_method = case_when(zone == "Zone A" ~ "CL and TJ",
                                      zone == "Zone C" ~ "CL",
                                      TRUE ~ "CL (TJ as secondary check)")) %>%
  arrange(desc(n))
save_table(tbl_s2, "table_S2_zones_by_taxon")   # NOTE: thesis Table S2 used +/-0.5 permil
