# =============================================================================
# 08_collagen_validation.R
# Cross-method comparison: CL, TJ and the zoned ("Novel") estimate for Equus
# enamel (Vogelherd / Bockstein) against collagen-derived diet-equivalent values
# (Hohle Fels).
# Input : data/collagen_validation.csv  (hand-entered table from the thesis)
# Output: tables collagen_*, figure method_vs_collagen_validation
# CAUTION (also in the README): enamel and collagen come from different
# localities, n = 5 vs 7, and in this table Novel = CL - 1 permil by
# construction (Zone B rule, TJ < CL), so agreement with collagen is a
# consistency check, not independent proof of accuracy.
# =============================================================================
source("R/00_setup.R")
library(patchwork)

cv    <- readr::read_csv(config$paths$collagen, show_col_types = FALSE)
shift <- config$method$cl_shift_permil

enamel <- cv %>% filter(is.finite(d13c_cl)) %>%
  mutate(d13c_novel = shift_cl_toward_tj(d13c_cl, d13c_tj, shift))
if ("d13c_novel_thesis" %in% names(enamel)) {
  message("Max |Novel recomputed - Novel recorded in thesis script| = ",
          round(max(abs(enamel$d13c_novel - enamel$d13c_novel_thesis), na.rm = TRUE), 3), " permil")
}

df_long <- bind_rows(
  tibble(Method = "CL",       d13C = enamel$d13c_cl),
  tibble(Method = "TJ",       d13C = enamel$d13c_tj),
  tibble(Method = "Novel",    d13C = enamel$d13c_novel),
  tibble(Method = "Collagen", d13C = cv$d13c_collagen[is.finite(cv$d13c_collagen)])
) %>% mutate(Method = factor(Method, levels = c("CL", "TJ", "Novel", "Collagen")))

# ---- Summary ----------------------------------------------------------------------------
summary_table <- df_long %>% group_by(Method) %>%
  summarise(n = n(), mean = round(mean(d13C), 2), sd = round(sd(d13C), 2),
            min = round(min(d13C), 2), max = round(max(d13C), 2), .groups = "drop")
print(summary_table); save_table(summary_table, "collagen_summary")

# ---- Pairwise Welch t-tests (Holm-adjusted) and Mann-Whitney ---------------------------------
pairs <- combn(levels(df_long$Method), 2, simplify = FALSE)
vals <- function(m) df_long$d13C[df_long$Method == m]

ttests <- bind_rows(lapply(pairs, function(p) {
  tt <- t.test(vals(p[1]), vals(p[2]), var.equal = FALSE)
  tibble(group_a = p[1], group_b = p[2], mean_diff = mean(vals(p[1])) - mean(vals(p[2])),
         t = unname(tt$statistic), df = unname(tt$parameter), p_value = tt$p.value)
})) %>% mutate(p_holm = p.adjust(p_value, method = "holm"))
print(ttests); save_table(ttests, "collagen_ttests")

mw <- bind_rows(lapply(pairs, function(p) {
  wt <- suppressWarnings(wilcox.test(vals(p[1]), vals(p[2]), exact = FALSE))
  tibble(group_a = p[1], group_b = p[2], W = unname(wt$statistic), p_value = wt$p.value)
})) %>% mutate(p_holm = p.adjust(p_value, method = "holm"))
save_table(mw, "collagen_mannwhitney")

anova_tab <- tibble::rownames_to_column(as.data.frame(summary(aov(d13C ~ Method, data = df_long))[[1]]), "term")
kw <- kruskal.test(d13C ~ Method, data = df_long)
print(anova_tab); print(kw)
save_table(anova_tab, "collagen_anova")

# ---- Effect size and distance from the collagen mean -----------------------------------------
cohens_d <- function(a, b) {
  na <- length(a); nb <- length(b)
  sp <- sqrt(((na - 1) * var(a) + (nb - 1) * var(b)) / (na + nb - 2))
  (mean(a) - mean(b)) / sp
}
coll <- vals("Collagen")
dist_df <- bind_rows(lapply(c("CL", "TJ", "Novel"), function(m) {
  p_holm <- ttests$p_holm[ttests$group_a == m & ttests$group_b == "Collagen"]
  tibble(Method = m, distance = abs(mean(vals(m)) - mean(coll)), cohens_d = cohens_d(vals(m), coll),
         p_holm = p_holm)
})) %>% mutate(verdict = ifelse(p_holm < 0.05, "differs from collagen", "not distinguishable")) %>%
  arrange(distance)
print(dist_df); save_table(dist_df, "collagen_distance")

# ---- Figure ----------------------------------------------------------------------------------------
pal <- c(CL = "#F0A868", TJ = "#4FBFA8", Novel = "#E8837A", Collagen = "#A98FD2")
set.seed(42)
p1 <- ggplot(df_long, aes(Method, d13C, fill = Method)) +
  geom_boxplot(width = 0.5, alpha = 0.55, outlier.shape = NA) +
  geom_jitter(width = 0.08, size = 2.4, shape = 21, colour = "black", alpha = 0.7) +
  stat_summary(fun = mean, geom = "point", shape = 23, size = 3.2, fill = "red") +
  geom_hline(yintercept = mean(coll), linetype = "dotted", colour = "#A98FD2", linewidth = 0.9) +
  scale_fill_manual(values = pal) +
  labs(title = "Distribution by method", x = NULL, y = expression(delta^{13}*C~"diet-equivalent (\u2030)")) +
  theme_thesis() + theme(legend.position = "none")

dist_df$Method <- factor(dist_df$Method, levels = c("CL", "TJ", "Novel"))
p2 <- ggplot(dist_df, aes(Method, distance, fill = Method)) +
  geom_col(width = 0.6, alpha = 0.75, colour = "black") +
  geom_text(aes(label = sprintf("%.2f\u2030\n(d = %.2f)\n%s", distance, cohens_d, verdict), colour = verdict),
            vjust = -0.3, size = 3.6, fontface = "bold", lineheight = 0.95) +
  scale_fill_manual(values = pal) +
  scale_colour_manual(values = c("differs from collagen" = "darkred", "not distinguishable" = "darkgreen")) +
  scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.45))) +
  labs(title = "Distance from collagen mean", x = NULL, y = "Absolute distance (\u2030)") +
  theme_thesis() + theme(legend.position = "none")

combined <- (p1 + p2) +
  plot_annotation(caption = paste0("Enamel: Vogelherd/Bockstein (n = 5); collagen: Hohle Fels (n = 7). ",
                                   "Verdict = Welch t-test vs collagen, Holm-adjusted. Novel = CL - ", shift, " permil here."))
save_plot(combined, "method_vs_collagen_validation", 13, 6)
