# =============================================================================
# R/utils_method.R -- the calculation methodology
# =============================================================================
# Enamel -> diet:  alpha = (d_enamel + 1000) / (d_diet + 1000)
#                  eps   = (alpha - 1) * 1000
#   =>  d_diet = (d_enamel + 1000) / (1 + eps / 1000) - 1000
# eps comes from two alternative approaches (columns supplied in the dataset):
#   CL : digestive-physiology-based enrichment      (Cerling et al. 2021)
#   TJ : body-mass-based enrichment                 (Tejada-Lara et al. 2018)

diet_from_enamel <- function(d13c_enamel, epsilon) {
  (d13c_enamel + 1000) / (1 + epsilon / 1000) - 1000
}

# Mass zone from body mass (kg).
assign_mass_zone <- function(bm_kg, breaks = config$method$zone_mass_breaks_kg) {
  dplyr::case_when(
    is.na(bm_kg)                 ~ NA_character_,
    bm_kg <= breaks[["A_max"]]   ~ "Zone A",
    bm_kg <= breaks[["B_max"]]   ~ "Zone B",
    bm_kg >= breaks[["C_min"]]   ~ "Zone C",
    TRUE                         ~ NA_character_   # 2000-5000 kg: undefined
  )
}

# Zone B rule: move CL by `shift` permil toward the TJ value.
# NOTE: the full shift is applied regardless of how large |TJ - CL| is.
shift_cl_toward_tj <- function(cl, tj, shift = config$method$cl_shift_permil) {
  dplyr::case_when(
    is.na(cl) ~ NA_real_,
    is.na(tj) ~ cl,
    tj < cl   ~ cl - shift,
    tj > cl   ~ cl + shift,
    TRUE      ~ cl
  )
}

mean_pair <- function(a, b) {
  m <- rowMeans(cbind(a, b), na.rm = TRUE)
  m[is.nan(m)] <- NA_real_
  m
}

# The zoned correction.
#   Zone A (small, <= 300 kg)   : both estimates kept; final = mean(CL, TJ)
#   Zone B (300-2000 kg)        : CL primary, adjusted toward TJ; final = adjusted
#   Zone C (>= 5000 kg)         : CL only (TJ outside its calibrated range)
apply_zoned_correction <- function(df,
                                   shift  = config$method$cl_shift_permil,
                                   breaks = config$method$zone_mass_breaks_kg) {
  df %>%
    dplyr::mutate(
      mass_zone_calc = assign_mass_zone(bm_kg, breaks),
      diet_primary   = d13c_cl,
      diet_adjusted  = dplyr::case_when(
        mass_zone_calc == "Zone A" ~ d13c_tj,
        mass_zone_calc == "Zone B" ~ shift_cl_toward_tj(d13c_cl, d13c_tj, shift),
        TRUE                       ~ NA_real_
      ),
      final_diet = dplyr::case_when(
        mass_zone_calc == "Zone A" ~ mean_pair(d13c_cl, d13c_tj),
        mass_zone_calc == "Zone B" ~ shift_cl_toward_tj(d13c_cl, d13c_tj, shift),
        mass_zone_calc == "Zone C" ~ d13c_cl,
        TRUE                       ~ NA_real_
      )
    )
}

# Share (%) of values above the diet threshold ("open signal").
open_signal_pct <- function(x, threshold = config$method$open_threshold_diet) {
  x <- x[is.finite(x)]
  if (!length(x)) return(NA_real_)
  100 * mean(x > threshold)
}

# Recompute diet from the epsilon columns and compare with the supplied diet
# columns -- catches unit / convention mismatches early.
check_diet_consistency <- function(df, tol = 0.05) {
  res <- list()
  for (m in c("tj", "cl")) {
    eps <- paste0("eps_", m); diet <- paste0("d13c_", m)
    if (all(c(eps, diet, "d13c_enamel") %in% names(df))) {
      d <- abs(diet_from_enamel(df$d13c_enamel, df[[eps]]) - df[[diet]])
      res[[m]] <- tibble::tibble(
        method = toupper(m), n_checked = sum(is.finite(d)),
        max_abs_diff = suppressWarnings(max(d, na.rm = TRUE)),
        n_over_tol = sum(d > tol, na.rm = TRUE)
      )
    }
  }
  dplyr::bind_rows(res)
}

# Real roots of a quadratic fit (offset = a + b*x + c*x^2) at a target offset,
# restricted to the observed x range (no extrapolation).
solve_quadratic <- function(fit, target, x_range) {
  co <- unname(coef(fit)); a <- co[1]; b <- co[2]; c2 <- co[3]
  if (is.na(c2) || abs(c2) < 1e-12) {
    roots <- (target - a) / b
  } else {
    disc <- b^2 - 4 * c2 * (a - target)
    roots <- if (disc < 0) numeric(0) else c((-b + sqrt(disc)) / (2 * c2), (-b - sqrt(disc)) / (2 * c2))
  }
  sort(unique(roots[roots >= x_range[1] & roots <= x_range[2]]))
}
