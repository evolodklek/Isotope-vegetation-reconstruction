# =============================================================================
# 07_biplots_d13C_d18O.R
# d13C (diet) vs d18O biplots.
#   * primary (CL) and adjusted (TJ-informed) values per taxon, with 68 % t-ellipses
#     or convex hulls, faceted by site and one file per site
#   * per-locality biplots with min-max error bars for TJ and CL
#   * the final plotting table (primary / adjusted / final per specimen)
# Output: figures biplot_*, tables final_plotting_table
# =============================================================================
source("R/00_setup.R")

dat <- load_processed() %>% filter(is.finite(d18o), !is.na(site))
shape_pool <- c(16, 17, 15, 3, 7, 8, 0, 1, 2, 5, 6, 9, 10, 12, 13, 4, 11, 14)

prim <- dat %>% filter(is.finite(diet_primary))  %>% transmute(taxon, site, d18o, carbon = diet_primary)
adj  <- dat %>% filter(is.finite(diet_adjusted)) %>% transmute(taxon, site, d18o, carbon = diet_adjusted)
taxa_lv <- sort(unique(c(prim$taxon, adj$taxon)))
prim <- prim %>% mutate(taxon = factor(taxon, levels = taxa_lv))
adj  <- adj  %>% mutate(taxon = factor(taxon, levels = taxa_lv))
shapes <- setNames(rep(shape_pool, length.out = length(taxa_lv)), taxa_lv)

save_table(dat %>% transmute(specimen_id, taxon, site, origin, mass_zone = mass_zone_calc, d18o,
                             d13c_cl, d13c_tj, diet_primary, diet_adjusted, final_diet) %>%
             mutate(across(where(is.numeric), ~ round(.x, 2))),
           "final_plotting_table")

hulls <- function(df) {
  df %>% group_by(site, taxon) %>%
    group_modify(~ if (nrow(.x) < 3) .x[0, ] else .x[chull(.x$carbon, .x$d18o), ]) %>%
    ungroup()
}

make_biplot <- function(prim, adj, outline = c("ellipse", "hull"), facet = TRUE, title = NULL) {
  outline <- match.arg(outline)
  p <- ggplot() +
    geom_point(data = prim, aes(carbon, d18o, colour = taxon, shape = taxon), size = 2.6) +
    geom_point(data = adj,  aes(carbon, d18o, colour = taxon, shape = taxon), size = 2.6, alpha = 0.35)
  if (outline == "ellipse") {
    p <- p +
      stat_ellipse(data = prim, aes(carbon, d18o, colour = taxon, group = interaction(site, taxon)),
                   type = "t", level = 0.68, linewidth = 0.8) +
      stat_ellipse(data = adj, aes(carbon, d18o, colour = taxon, group = interaction(site, taxon)),
                   type = "t", level = 0.68, linewidth = 0.8, linetype = "dashed", alpha = 0.5)
  } else {
    p <- p +
      geom_polygon(data = hulls(prim), aes(carbon, d18o, colour = taxon, group = interaction(site, taxon)),
                   fill = NA, linewidth = 0.8) +
      geom_polygon(data = hulls(adj), aes(carbon, d18o, colour = taxon, group = interaction(site, taxon)),
                   fill = NA, linewidth = 0.8, linetype = "dashed", alpha = 0.5)
  }
  p <- p + scale_colour_discrete(drop = FALSE) + scale_shape_manual(values = shapes, drop = FALSE) +
    labs(title = title, subtitle = "Solid = primary (CL); dashed / faint = adjusted (TJ-informed)",
         x = lab_d13c_diet, y = lab_d18o, colour = "Taxon", shape = "Taxon") +
    theme_bw()
  if (facet) p <- p + facet_wrap(~ site, scales = "free_x")
  p
}

save_plot(make_biplot(prim, adj, "ellipse"), "biplot_ellipses_all_sites", 14, 9)
save_plot(make_biplot(prim, adj, "hull"),    "biplot_hulls_all_sites",    14, 9)

for (s in unique(dat$site)) {
  ps <- prim %>% filter(site == s); as_ <- adj %>% filter(site == s)
  if (!nrow(ps)) next
  save_plot(make_biplot(ps, as_, "ellipse", facet = FALSE, title = s),
            paste0("biplot_ellipses_", safe_name(s)), 9, 7)
}

# ---- Per-locality biplots with min-max error bars ---------------------------------------
if (all(c("d13c_tj_min", "d13c_tj_max", "d13c_cl_min", "d13c_cl_max") %in% names(dat))) {
  loc_col <- if ("origin" %in% names(dat)) "origin" else "site"
  for (loc in unique(na.omit(dat[[loc_col]]))) {
    d <- dat %>% filter(.data[[loc_col]] == loc)
    for (m in c("tj", "cl")) {
      y <- paste0("d13c_", m)
      if (!any(is.finite(d[[y]]))) next
      p <- ggplot(d, aes(d18o, .data[[y]], colour = taxon)) +
        geom_point(size = 3, alpha = 0.85) +
        geom_errorbar(aes(ymin = .data[[paste0(y, "_min")]], ymax = .data[[paste0(y, "_max")]]),
                      width = 0.05, alpha = 0.6) +
        labs(title = paste(toupper(m), "biplot -", loc), x = lab_d18o,
             y = bquote(delta^{13}*C~"("*.(toupper(m))*")"), colour = "Taxon") +
        theme_minimal(base_size = 13) +
        theme(plot.title = element_text(hjust = 0.5), panel.grid.minor = element_blank())
      save_plot(p, paste0(m, "_biplot_", safe_name(loc)), 9, 7)
    }
  }
}
