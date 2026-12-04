# =============================================================================
# 04_plot_method_scheme.R
# Conceptual scheme of the method: one individual, the CL estimate with its
# uncertainty bar, the TJ estimate, and the +1 permil Zone-B shift.
# Output: output/figures/method_scheme.png
# =============================================================================
source("R/00_setup.R")
library(grid)

# Coordinates
x_left  <- 2
x_mid   <- 5
x_right <- 8

y_bar   <- 1.0
y_top   <- 1.45
y_cl0   <- 0.35

# Midpoint of the positive/right half of the error bar
x_tj <- (x_mid + x_right) / 2   # 6.5

p <- ggplot() +
  
  # Axes
  annotate("segment", x = 0, xend = 0, y = 0, yend = 2.2,
           linewidth = 1, arrow = arrow(length = unit(0.18, "cm"))) +
  annotate("segment", x = 0, xend = 10, y = 0, yend = 0,
           linewidth = 1, arrow = arrow(length = unit(0.18, "cm"))) +
  
  # Error bar
  annotate("segment", x = x_left, xend = x_right, y = y_bar, yend = y_bar, linewidth = 1) +
  annotate("segment", x = x_left, xend = x_left, y = y_bar - 0.08, yend = y_bar + 0.08, linewidth = 1) +
  annotate("segment", x = x_right, xend = x_right, y = y_bar - 0.08, yend = y_bar + 0.08, linewidth = 1) +
  
  # Central datapoint in the middle of the error bar
  annotate("point", x = x_mid, y = y_bar, size = 3) +
  
  # Shorter vertical CL arrow pointing to the midpoint
  annotate("segment", x = x_mid, xend = x_mid, y = y_cl0, yend = y_bar - 0.02,
           linewidth = 1.1, arrow = arrow(length = unit(0.18, "cm"))) +
  
  # CL callout beneath arrow
  annotate("text", x = x_mid, y = y_cl0 - 0.12, label = "CL",
           size = 6, fontface = "bold", colour = "blue4") +
  
  # TJ point above the midpoint of the right half
  annotate("point", x = x_tj, y = y_top, size = 3) +
  
  # Dashed lines only on the right half:
  # from TJ to center point, and from TJ to right edge
  annotate("segment", x = x_tj, xend = x_mid, y = y_top, yend = y_bar,
           linetype = "dashed", linewidth = 1.1) +
  annotate("segment", x = x_tj, xend = x_right, y = y_top, yend = y_bar,
           linetype = "dashed", linewidth = 1.1) +
  
  # TJ label above
  annotate("text", x = x_tj, y = y_top + 0.18, label = "TJ",
           size = 6, fontface = "bold", colour = "blue4") +
  
  # +1 mirrored below the right half, centered under TJ
  annotate("text", x = x_tj, y = y_bar - 0.18, label = "+1", size = 5) +
  
  # Axis labels
  annotate("text", x = -0.45, y = 1.95, label = "Taxon", angle = 45, size = 5) +
  annotate("text", x = -0.35, y = 1.0, label = "Ind.", size = 5) +
  annotate("text", x = 9.6, y = -0.18, label = expression(delta^13*C), size = 5) +
  
  coord_cartesian(xlim = c(-0.5, 10), ylim = c(-0.35, 2.3), clip = "off") +
  theme_void()

save_plot(p, "method_scheme", 8, 5)
