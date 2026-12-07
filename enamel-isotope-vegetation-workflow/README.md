
## Repository structure

```
.
├── README.md
├── config/config.R              # all analyst-chosen parameters, site lookup, chronology, colours
├── R/
│   ├── 00_setup.R               # packages + config + helpers (sourced by every script)
│   ├── utils_data.R             # reading, column standardisation, site harmonisation
│   ├── utils_method.R           # enamel→diet, zones, zoned correction, boundary solver
│   └── utils_plot.R             # theme, labels, save helpers
├── scripts/
│   ├── 01_prepare_data.R
│   ├── 02_zone_boundaries.R
│   ├── 03_site_openness.R
│   ├── 03b_interactive_openness_figure.R   # optional (plotly)
│   ├── 04_plot_method_scheme.R
│   ├── 05_plot_raw_vs_diet.R
│   ├── 06_paired_comparison.R
│   ├── 07_biplots_d13C_d18O.R
│   ├── 08_collagen_validation.R
│   ├── 09_sensitivity_reclassification.R
│   └── run_all.R
├── data/
│   ├── README.md                # data dictionary
│   ├── collagen_validation.csv
│   ├── templates/master_dataset_template.csv
│   └── raw/                     # put master_dataset.xlsx|csv here (git-ignored)
├── docs/figures/                # example figures from the thesis
└── output/{figures,tables}/     # generated
```

