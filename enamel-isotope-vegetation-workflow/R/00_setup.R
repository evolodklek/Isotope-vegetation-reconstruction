# R/00_setup.R -- loaded at the top of every script
if (!file.exists("config/config.R")) {
  stop("Run scripts from the project root (the folder that contains config/ and R/).", call. = FALSE)
}

core_pkgs <- c("dplyr", "tidyr", "ggplot2", "readxl", "readr", "stringr",
               "forcats", "tibble", "patchwork", "ggrepel")
missing_pkgs <- core_pkgs[!vapply(core_pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing_pkgs)) {
  stop("Missing packages: ", paste(missing_pkgs, collapse = ", "),
       "\nInstall with:\n  install.packages(c(",
       paste0('"', missing_pkgs, '"', collapse = ", "), "))", call. = FALSE)
}

suppressPackageStartupMessages({
  library(dplyr); library(tidyr); library(ggplot2)
  library(stringr); library(forcats); library(tibble); library(readr)
})

source("config/config.R")
source("R/utils_data.R")
source("R/utils_method.R")
source("R/utils_plot.R")

for (d in c(config$paths$out_fig, config$paths$out_tab, config$paths$processed_dir)) {
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
}
