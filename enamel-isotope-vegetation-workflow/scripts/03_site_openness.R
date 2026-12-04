# =============================================================================
# 03_site_openness.R
# Site-level synthesis of the final (zoned) diet values, oldest -> youngest:
#   * spread of final diet d13C per site
#   * heterogeneity (SD) per site
#   * open signal = % of specimens above the diet threshold
#   * Bad Cannstatt split into its two localities
# Also recomputes the open-signal values printed in the thesis figure and
# reports any difference (config$reference_open_signal).
# Output: figures site_*, tables site_summary / open_signal_check
# =============================================================================
source("R/00_setup.R")
library(patchwork)

thr   <- config$method$open_threshold_diet
chron <- config$chronology %>% arrange(mis_order) %>%
  mutate(x_label = paste0(site, "\n(", mis_label, ")"))

dat <- load_processed() %>%
  filter(is.finite(final_diet), site %in% chron$site) %>%
  left_join(chron, by = "site") %>%
  mutate(site = factor(site, levels = chron$site),
         x_label = factor(x_label, levels = chron$x_label))

site_summary <- dat %>%
  group_by(site, x_label) %>%
  summarise(n = n(), mean_diet = mean(final_diet), sd_diet = sd(final_diet),
            open_pct = open_signal_pct(final_diet, thr), .groups = "drop")
print(site_summary)
save_table(site_summary, "site_summary")

# ---- Does the repository reproduce the thesis numbers? ---------------------------
ref <- config$reference_open_signal
check <- site_summary %>%
  transmute(site, n, open_pct = round(open_pct, 2),
            thesis_value = unname(ref[as.character(site)]),
            diff = round(open_pct - thesis_value, 2))
message("\nOpen signal: recomputed vs value shown in the thesis figure")
print(check)
if (any(abs(check$diff) > 0.5, na.rm = TRUE)) {
  warning("Open-signal values differ from the thesis figure by > 0.5 percentage points. ",
          "Check the threshold (> vs >=), the site grouping and the dataset version.", call. = FALSE)
}
save_table(check, "open_signal_check")

cols <- config$site_colors
y_lim <- c(floor(min(dat$final_diet) * 2) / 2 - 0.5, ceiling(max(dat$final_diet) * 2) / 2 + 0.5)

# ---- Fig. 1: spread -----------------------------------------------------------------
p1 <- ggplot(dat, aes(x_label, final_diet, fill = site, colour = site)) +
  geom_boxplot(alpha = 0.3, outlier.shape = NA) +
  geom_jitter(width = 0.15, alpha = 0.7, size = 1.8) +
  stat_summary(fun = mean, geom = "point", shape = 4, size = 3, colour = "black") +
  geom_hline(yintercept = thr, linetype = "dashed", colour = "grey40") +
  annotate("text", x = Inf, y = thr, label = "C3 mean (Pushkina)", hjust = 1.05, vjust = -0.6,
           size = 3, colour = "grey35") +
  scale_fill_manual(values = cols) + scale_colour_manual(values = cols) +
  coord_cartesian(ylim = y_lim) +
  labs(title = expression(delta^{13}*C~"spread across sites, oldest to youngest MIS"),
       x = "Site (MIS)", y = lab_d13c_diet) +
  theme_thesis() + theme(legend.position = "none")
save_plot(p1, "site_spread", 11, 6)

# ---- Fig. 2: heterogeneity ----------------------------------------------------------------
p2 <- ggplot(site_summary, aes(x_label, sd_diet, fill = site, colour = site)) +
  geom_col(alpha = 0.55, linewidth = 0.8) +
  geom_text(aes(label = sprintf("%.2f", sd_diet)), vjust = -0.4, colour = "black", size = 3.4) +
  scale_fill_manual(values = cols) + scale_colour_manual(values = cols) +
  labs(title = "Isotopic heterogeneity by site", x = "Site (MIS)",
       y = expression("SD of"~delta^{13}*C~"(\u2030)")) +
  theme_thesis() + theme(legend.position = "none")
save_plot(p2, "site_heterogeneity", 11, 5)

# ---- Fig. 3: open signal ----------------------------------------------------------------------
p3 <- ggplot(site_summary, aes(x_label, open_pct, fill = site, colour = site)) +
  geom_col(alpha = 0.35, linewidth = 0.8) +
  geom_text(aes(label = sprintf("%.1f%%", open_pct)), vjust = -0.4, colour = "black", size = 3.4) +
  geom_hline(yintercept = config$pearce_open_light_pct, linetype = "dotted", colour = "#AA4A2A", linewidth = 0.9) +
  annotate("text", x = Inf, y = config$pearce_open_light_pct,
           label = "REVEALS-LOVE open + light woodland (~80%; different quantity, see README)",
           hjust = 1.02, vjust = -0.6, size = 3, colour = "#AA4A2A") +
  scale_fill_manual(values = cols) + scale_colour_manual(values = cols) +
  scale_y_continuous(limits = c(0, 110), breaks = seq(0, 100, 20)) +
  labs(title = paste0("Open signal: % of specimens above ", thr, " \u2030"),
       x = "Site (MIS)", y = "Open signal (%)") +
  theme_thesis() + theme(legend.position = "none")
save_plot(p3, "site_open_signal", 11, 5.5)

# ---- Fig. 4: Bad Cannstatt split (needs the 'origin' column) ---------------------------------------
if ("origin" %in% names(dat)) {
  bc <- dat %>% filter(site == "Bad Cannstatt") %>%
    mutate(locality = case_when(grepl("unter|\u00fcntert", tolower(origin)) ~ "Untert\u00fcrkheim",
                                grepl("villa|seck", tolower(origin))        ~ "Villa Seckendorff",
                                TRUE ~ NA_character_)) %>%
    filter(!is.na(locality))
  if (nrow(bc)) {
    bc_col <- cols[["Bad Cannstatt"]]
    p4a <- ggplot(bc, aes(locality, final_diet)) +
      geom_boxplot(fill = bc_col, colour = bc_col, alpha = 0.35, outlier.shape = NA) +
      geom_jitter(width = 0.12, colour = bc_col, alpha = 0.75, size = 2) +
      geom_hline(yintercept = thr, linetype = "dashed", colour = "grey40") +
      labs(title = expression(delta^{13}*C~"spread by locality"), x = NULL, y = lab_d13c_diet) +
      theme_thesis()
    bc_sd <- bc %>% group_by(locality) %>% summarise(sd_diet = sd(final_diet), n = n(), .groups = "drop")
    p4b <- ggplot(bc_sd, aes(locality, sd_diet)) +
      geom_col(fill = bc_col, colour = bc_col, alpha = 0.55) +
      geom_text(aes(label = sprintf("%.2f (n=%d)", sd_diet, n)), vjust = -0.4, size = 3.4) +
      labs(title = "Heterogeneity (SD)", x = NULL, y = expression("SD of"~delta^{13}*C~"(\u2030)")) +
      theme_thesis()
    save_plot(p4a + p4b, "site_bad_cannstatt_split", 10, 5)
    save_table(bc_sd, "bad_cannstatt_split_summary")
  }
}
