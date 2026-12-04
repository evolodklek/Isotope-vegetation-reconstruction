# =============================================================================
# 05_plot_raw_vs_diet.R
# Individual specimens: uncorrected enamel d13C -> diet d13C.
#   Zone A taxa : both CL and TJ diet estimates are shown
#   Zone B / C  : the final (zoned) diet value is shown
# Dashed line = diet threshold, dotted line = enamel threshold (14 permil apart).
# Output: figures raw_vs_diet_group1.png, raw_vs_diet_group2.png
# =============================================================================
source("R/00_setup.R")
library(patchwork)

dat <- load_processed() %>%
  filter(taxon %in% config$focal_taxa, is.finite(d13c_enamel), !is.na(site), site != "")

type_cols   <- c("Uncorrected enamel" = "grey25", "Corrected diet" = "#009E73",
                 "Diet estimate: CL" = "#D55E00", "Diet estimate: TJ" = "#0072B2")
type_shapes <- c("Uncorrected enamel" = 16, "Corrected diet" = 17,
                 "Diet estimate: CL" = 17, "Diet estimate: TJ" = 18)

plot_site_panel <- function(d, site_name) {
  lab <- d %>% count(taxon, name = "n_taxon") %>% arrange(taxon) %>%
    mutate(label = paste0(taxon, " (n = ", n_taxon, ")"), row = row_number())

  d <- d %>%
    left_join(lab %>% select(taxon, row), by = "taxon") %>%
    group_by(taxon) %>% arrange(specimen_id, .by_group = TRUE) %>%
    mutate(y_off = if (n() == 1) 0 else seq(-0.34, 0.34, length.out = n())) %>%
    ungroup() %>% mutate(y = row + y_off)

  is_a <- !is.na(d$mass_zone_calc) & d$mass_zone_calc == "Zone A"
  is_bc <- !is.na(d$mass_zone_calc) & d$mass_zone_calc != "Zone A"
  pts <- bind_rows(
    d %>% transmute(specimen_id, y, value = d13c_enamel, type = "Uncorrected enamel"),
    d[is_a, ]  %>% transmute(specimen_id, y, value = d13c_cl, type = "Diet estimate: CL"),
    d[is_a, ]  %>% transmute(specimen_id, y, value = d13c_tj, type = "Diet estimate: TJ"),
    d[is_bc, ] %>% transmute(specimen_id, y, value = final_diet, type = "Corrected diet")
  ) %>% filter(is.finite(value)) %>% mutate(type = factor(type, levels = names(type_cols)))

  raw_pts <- pts %>% filter(type == "Uncorrected enamel") %>% select(specimen_id, raw = value)
  seg <- pts %>% filter(type != "Uncorrected enamel") %>% select(specimen_id, y, diet = value) %>%
    left_join(raw_pts, by = "specimen_id")

  ggplot() +
    geom_segment(data = seg, aes(x = raw, xend = diet, y = y, yend = y),
                 colour = "grey65", linewidth = 0.35, alpha = 0.6) +
    geom_point(data = pts, aes(value, y, colour = type, shape = type), size = 2.4, alpha = 0.85) +
    geom_vline(xintercept = config$method$open_threshold_diet, linetype = "dashed", colour = "grey35") +
    geom_vline(xintercept = config$method$open_threshold_enamel, linetype = "dotted", colour = "grey35") +
    scale_x_continuous(limits = c(-33, -8), breaks = c(-30, -25, -20, -15, -10)) +
    scale_y_continuous(breaks = lab$row, labels = lab$label, limits = c(0.4, max(lab$row) + 0.6)) +
    scale_colour_manual(values = type_cols, drop = FALSE) +
    scale_shape_manual(values = type_shapes, drop = FALSE) +
    labs(title = site_name, x = lab_d13c_diet, y = NULL, colour = NULL, shape = NULL) +
    theme_minimal(base_size = 11) +
    theme(panel.grid.minor = element_blank(), panel.grid.major.y = element_line(colour = "grey88"),
          plot.title = element_text(face = "bold"), axis.text.y = element_text(size = 8),
          legend.position = "bottom")
}

build_group <- function(site_names, title) {
  panels <- lapply(site_names, function(s) {
    d <- dat %>% filter(site == s)
    if (!nrow(d)) return(NULL)
    list(plot = plot_site_panel(d, s), h = n_distinct(d$taxon) + 1)
  })
  panels <- Filter(Negate(is.null), panels)
  if (!length(panels)) return(NULL)
  wrap_plots(lapply(panels, `[[`, "plot"), ncol = 1, heights = vapply(panels, `[[`, numeric(1), "h")) +
    plot_layout(guides = "collect") +
    plot_annotation(title = title,
                    subtitle = "Points are individual specimens; lines connect enamel and dietary values for the same individual.") &
    theme(legend.position = "bottom")
}

g1 <- build_group(c("Bad Cannstatt", "Mauer", "Mosbach 2"),
                  "Individual enamel and diet d13C: Bad Cannstatt, Mauer, Mosbach 2")
g2 <- build_group(c("Steinheim, combined", "Steinheim, Sammet", "Swabian Jura"),
                  "Individual enamel and diet d13C: Steinheim variants and Swabian Jura")
if (!is.null(g1)) save_plot(g1, "raw_vs_diet_group1", 11, 12)
if (!is.null(g2)) save_plot(g2, "raw_vs_diet_group2", 11, 12)
