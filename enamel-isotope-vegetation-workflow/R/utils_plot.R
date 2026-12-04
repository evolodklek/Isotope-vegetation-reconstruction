# R/utils_plot.R -- shared plotting helpers
theme_thesis <- function(base_size = 13) {
  theme_bw(base_size = base_size) +
    theme(panel.grid.minor = element_blank(),
          plot.title = element_text(face = "bold", hjust = 0.5),
          strip.background = element_rect(fill = "grey90", colour = "black"),
          strip.text = element_text(face = "bold"))
}

lab_d13c_diet   <- expression(delta^{13}*C[diet]~"(\u2030 VPDB)")
lab_d13c_enamel <- expression(delta^{13}*C[enamel]~"(\u2030 VPDB)")
lab_d18o        <- expression(delta^{18}*O~"(\u2030 SMOW)")

save_plot <- function(p, name, width = 9, height = 6, dpi = 300) {
  path <- file.path(config$paths$out_fig, paste0(name, ".png"))
  ggplot2::ggsave(path, p, width = width, height = height, dpi = dpi, bg = "white")
  message("Saved: ", path)
  invisible(path)
}

save_table <- function(df, name) {
  path <- file.path(config$paths$out_tab, paste0(name, ".csv"))
  readr::write_csv(df, path)
  message("Saved: ", path)
  invisible(path)
}

hex_to_rgba <- function(hex, alpha = 0.55) {
  rgb <- grDevices::col2rgb(hex)
  sprintf("rgba(%d,%d,%d,%.2f)", rgb[1], rgb[2], rgb[3], alpha)
}

safe_name <- function(x) gsub("[^A-Za-z0-9]+", "_", x)
