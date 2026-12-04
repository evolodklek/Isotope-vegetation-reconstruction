# =============================================================================
# 03b_interactive_openness_figure.R   (optional; needs plotly + htmlwidgets)
# Interactive dual-axis figure of the thesis: boxplots of final diet d13C on
# the left axis, open-signal bars hanging from the top on the right axis.
# Output: output/figures/combined_carbon_openness_dual_axis.html
# =============================================================================
source("R/00_setup.R")
if (!all(vapply(c("plotly", "htmlwidgets"), requireNamespace, logical(1), quietly = TRUE))) {
  stop("Install plotly and htmlwidgets to build the interactive figure: install.packages(c('plotly','htmlwidgets'))",
       call. = FALSE)
}
library(plotly)

thr   <- config$method$open_threshold_diet
chron <- config$chronology %>% arrange(mis_order) %>%
  mutate(x_label = paste0(site, "<br>(", mis_label, ")"))
cols  <- config$site_colors

dat <- load_processed() %>%
  filter(is.finite(final_diet), site %in% chron$site) %>%
  left_join(chron, by = "site")

open_df <- dat %>% group_by(site, x_label) %>%
  summarise(open = open_signal_pct(final_diet, thr), .groups = "drop") %>%
  mutate(site = factor(site, levels = chron$site)) %>% arrange(site)

y_min <- floor(min(dat$final_diet) * 2) / 2 - 0.5
y_max <- ceiling(max(dat$final_diet) * 2) / 2 + 0.5

fig <- plot_ly() %>%
  add_trace(data = open_df, x = ~x_label, y = ~open, type = "bar", yaxis = "y2",
            marker = list(color = sapply(as.character(open_df$site), function(s) hex_to_rgba(cols[[s]], 0.26)),
                          line = list(color = unname(cols[as.character(open_df$site)]), width = 1.5)),
            text = ~paste0(round(open, 1), "%"), textposition = "outside",
            hovertemplate = "<b>%{x}</b><br>Open signal: %{y:.1f}%<extra></extra>", showlegend = FALSE)

for (s in chron$site) {
  d <- dat %>% filter(site == s)
  if (!nrow(d)) next
  fig <- fig %>% add_trace(
    data = d, x = ~x_label, y = ~final_diet, type = "box", name = s, yaxis = "y",
    boxpoints = "all", jitter = 0.45, pointpos = 0, boxmean = TRUE,
    fillcolor = hex_to_rgba(cols[[s]], 0.42),
    marker = list(size = 5, opacity = 0.78, color = hex_to_rgba(cols[[s]], 0.80)),
    line = list(width = 2, color = cols[[s]]),
    hovertemplate = paste0("<b>", s, "</b><br>Final diet: %{y:.2f}\u2030<extra></extra>"),
    showlegend = FALSE)
}

fig <- fig %>% layout(
  title = list(text = "Final diet carbon-isotope values and isotope-derived openness across sites", x = 0.5),
  barmode = "overlay",
  xaxis  = list(title = list(text = "Site (MIS)", standoff = 25), categoryorder = "array",
                categoryarray = chron$x_label),
  yaxis  = list(title = "Final diet \u03b413C (\u2030)", range = c(y_min, y_max), dtick = 0.5, zeroline = FALSE),
  yaxis2 = list(title = "Open signal (%)", overlaying = "y", side = "right",
                range = c(100, 0), dtick = 20, showgrid = FALSE, zeroline = FALSE),  # reversed: bars hang from the top
  shapes = list(
    list(type = "line", xref = "paper", yref = "y", x0 = 0, x1 = 1, y0 = thr, y1 = thr,
         line = list(color = "gray45", width = 1.5, dash = "dash")),
    list(type = "line", xref = "paper", yref = "y2", x0 = 0, x1 = 1,
         y0 = config$pearce_open_light_pct, y1 = config$pearce_open_light_pct,
         line = list(color = "#AA4A2A", width = 2, dash = "dot"))),
  annotations = list(
    list(x = 1, y = thr, xref = "paper", yref = "y", text = "C3 mean (Pushkina)", showarrow = FALSE,
         xanchor = "right", yanchor = "bottom", yshift = 4, font = list(size = 11, color = "gray45")),
    list(x = 1, y = config$pearce_open_light_pct, xref = "paper", yref = "y2",
         text = "REVEALS-LOVE open + light woodland (~80%)", showarrow = FALSE,
         xanchor = "right", yanchor = "top", yshift = -4, font = list(size = 11, color = "#AA4A2A"))),
  margin = list(t = 110, b = 95, l = 90, r = 90), plot_bgcolor = "white", paper_bgcolor = "white")

out <- file.path(config$paths$out_fig, "combined_carbon_openness_dual_axis.html")
htmlwidgets::saveWidget(fig, out, selfcontained = TRUE)
message("Saved: ", out)
