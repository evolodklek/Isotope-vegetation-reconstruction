# =============================================================================
# 06_paired_comparison.R
# TJ vs CL for the same individuals.
#   * paired plots (line = same specimen, bars = min-max from the body-mass range)
#     for cervids and proboscideans
#   * boxplots of CL vs TJ by taxon
# Output: figures paired_cervids, paired_proboscideans, boxplots_by_taxon
# NOTE: the original scripts for the two paired figures and the taxon boxplots
# were written separately; here they share one code path.
# =============================================================================
source("R/00_setup.R")

dat <- load_processed()
require_cols(dat, c("taxon", "site", "d13c_tj", "d13c_tj_min", "d13c_tj_max",
                    "d13c_cl", "d13c_cl_min", "d13c_cl_max"))

# Palette of the paired figures (Mauer and Mosbach 2 were both near-black in the
# thesis; Mauer is purple here so the two stay distinguishable).
paired_cols <- c("Bad Cannstatt" = "#E36858", "Steinheim, combined" = "#2A9D8F",
                 "Steinheim, Sammet" = "#6FBFB5", "Mosbach 2" = "#262A18",
                 "Mauer" = "#5B2A86", "Swabian Jura" = "#0000FF")

plot_paired <- function(dat, taxa, title = "Paired comparison of TJ vs CL") {
  paired <- dat %>% filter(taxon %in% taxa) %>% mutate(ID = row_number())
  long <- paired %>%
    select(ID, taxon, site, d13c_tj, d13c_tj_min, d13c_tj_max, d13c_cl, d13c_cl_min, d13c_cl_max) %>%
    pivot_longer(c(d13c_tj, d13c_cl), names_to = "Method", values_to = "carbon") %>%
    mutate(ymin = if_else(Method == "d13c_tj", d13c_tj_min, d13c_cl_min),
           ymax = if_else(Method == "d13c_tj", d13c_tj_max, d13c_cl_max),
           Method = factor(Method, levels = c("d13c_tj", "d13c_cl"), labels = c("TJ", "CL")),
           taxon = factor(taxon, levels = taxa))
  ggplot(long, aes(Method, carbon, group = ID)) +
    geom_boxplot(aes(group = Method), width = 0.25, outlier.shape = NA, fill = "white",
                 colour = "black", alpha = 0.35) +
    geom_line(alpha = 0.35, colour = "grey55", linewidth = 0.5) +
    geom_errorbar(aes(ymin = ymin, ymax = ymax, colour = site), width = 0.06, alpha = 0.55) +
    geom_point(aes(colour = site), size = 3) +
    facet_wrap(~ taxon, scales = "free_y", nrow = 1) +
    scale_colour_manual(values = paired_cols, drop = TRUE) +
    labs(title = title, x = "Correction method", y = lab_d13c_diet, colour = "Site") +
    theme_minimal(base_size = 13) +
    theme(plot.title = element_text(hjust = 0.5, face = "bold"), panel.grid.minor = element_blank(),
          strip.text = element_text(face = "bold"),
          strip.background = element_rect(colour = "black", fill = "grey90"),
          panel.border = element_rect(colour = "black", fill = NA))
}

save_plot(plot_paired(dat, c("Cervus acoronatus", "Cervus elaphus", "Dama dama")),
          "paired_cervids", 12, 6)
save_plot(plot_paired(dat, c("Mammuthus primigenius", "Palaeoloxodon antiquus")),
          "paired_proboscideans", 9, 7.5)

# ---- CL vs TJ by taxon ---------------------------------------------------------------
plot_taxon_boxes <- function(dat, taxa) {
  long <- dat %>% filter(taxon %in% taxa) %>%
    pivot_longer(c(d13c_cl, d13c_tj), names_to = "Method", values_to = "carbon") %>%
    filter(is.finite(carbon)) %>%
    mutate(Method = factor(Method, levels = c("d13c_cl", "d13c_tj"), labels = c("CL", "TJ")),
           taxon = factor(taxon, levels = taxa))
  ggplot(long, aes(taxon, carbon, fill = Method, colour = Method)) +
    geom_boxplot(alpha = 0.35, outlier.shape = NA, position = position_dodge(0.8), width = 0.7) +
    geom_point(position = position_jitterdodge(jitter.width = 0.12, dodge.width = 0.8), size = 1.6, alpha = 0.7) +
    scale_fill_manual(values = c(CL = "#E8756A", TJ = "#1B6B63")) +
    scale_colour_manual(values = c(CL = "#E8756A", TJ = "#1B6B63")) +
    labs(title = expression(delta^{13}*C~"by taxon"), x = "Taxon", y = lab_d13c_diet) +
    theme_thesis() + theme(axis.text.x = element_text(angle = 45, hjust = 1))
}
save_plot(plot_taxon_boxes(dat, config$focal_taxa), "boxplots_by_taxon", 12, 6.5)
