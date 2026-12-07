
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

# Stable-isotope vegetation reconstruction

This repository contains the R workflow used to reconstruct vegetation
structure from stable carbon and oxygen isotopes in large-herbivore tooth
enamel across Middle Pleistocene faunal assemblages in southern Germany.

The workflow builds a specimen-level dataset, converts measured enamel
δ¹³C values into diet-equivalent δ¹³C values, applies alternative
enrichment-correction approaches, and evaluates how the choice of correction
affects site-level vegetation and openness reconstructions.

## Study design

The dataset comprises 153 enamel samples from published and unpublished
isotope records. For each specimen, the workflow compiles taxonomic identity,
body-mass estimates, digestive-physiology assignment, and the enrichment
inputs required for the carbon-isotope correction.

## Enamel-to-diet conversion

Measured enamel δ¹³C values are converted into diet-equivalent δ¹³C values
using two alternative enrichment-correction approaches:

- **CL**: digestive-physiology-based enrichment following Cerling et al. (2021)
- **TJ**: body-mass-based enrichment following Tejada-Lara et al. (2018)

The conversion uses the enamel–diet enrichment relationship:

\[
\alpha = \frac{\delta^{13}C_{\text{enamel}} + 1000}
{\delta^{13}C_{\text{diet}} + 1000}
\]

\[
\varepsilon = (\alpha - 1) \times 1000
\]

\[
\delta^{13}C_{\text{diet}} =
\frac{\delta^{13}C_{\text{enamel}} + 1000}
{1 + \varepsilon / 1000} - 1000
\]

The enrichment factor, ε, is derived either from CL, which uses digestive
physiology, or from TJ, which uses body mass. The master dataset contains
the resulting CL and TJ enrichment values, including available minimum and
maximum estimates. Script `01_prepare_data.R` recalculates diet values from
the enrichment columns and reports any inconsistencies with the original
derived values.

## Body-mass-zone correction strategy

The two correction approaches are combined through a body-mass-zone-based
rule. The zones were defined from the observed relationship between
CL–TJ offsets, body mass, digestive physiology, and site-level faunal
composition.

| Zone | Body mass | Estimates retained | Final diet value |
|---|---:|---|---|
| A: small-bodied taxa | ≤ 300 kg | CL and TJ | Mean of CL and TJ |
| B: mid-sized taxa | 300–2,000 kg | CL primary; TJ sensitivity check | CL shifted by `cl_shift_permil` (1‰) toward TJ |
| Undefined interval | 2,000–5,000 kg | None | `NA`; a warning is issued |
| C: large-bodied taxa | ≥ 5,000 kg | CL only | CL |

The zoning framework was developed from observed CL–TJ divergence across
sites and faunal assemblages. Zone A showed meaningful divergence between
the two correction approaches, so both estimates were retained and
interpreted together. Zone B showed relatively limited divergence, and CL
was used as the primary estimate while TJ was retained as a sensitivity
check. Zone C was treated with CL only because TJ showed larger and more
consistent divergence in very large-bodied taxa, particularly where body
mass approached or exceeded the calibrated range of the TJ regression.

This approach does not claim that either correction is universally superior.
Instead, it applies a transparent, zone-specific correction strategy and
tests whether ecological interpretations depend on the correction used.

## Vegetation reconstruction

For each site, the workflow reconstructs vegetation structure using:

- The spread and standard deviation of final diet δ¹³C values.
- Within-site and among-taxon heterogeneity.
- The proportion of specimens with an open isotopic signal.
- Chronological arrangement of sites and assemblages.

The open signal is defined as the share of specimens whose final diet
δ¹³C value is above −27‰. This corresponds to an enamel δ¹³C threshold of
approximately −13‰. The two thresholds represent the same ecological
boundary expressed on different scales; they are separated by 14‰ and are
not treated as independent tests.

## Method-sensitivity analyses

The workflow assesses how much the choice of enrichment-correction approach
matters through:

- Paired CL–TJ comparisons at specimen, taxon and site levels.
- Comparison with collagen-derived carbon-isotope values where available.
- Sensitivity and reclassification analyses.
- Site-level analyses with and without compositionally mixed or
  time-averaged assemblages.

These analyses test whether the main ecological patterns are robust to the
correction strategy, rather than claiming that either correction provides a
definitive estimate of true Pleistocene diet.

## Workflow

```text
flowchart TD
    A[("Master dataset<br/>153 specimens<br/>published + unpublished")] --> B["01 Prepare data<br/>standardise columns<br/>harmonise sites"]
    B --> C["02 Enamel-to-diet conversion<br/>CL and TJ enrichment"]
    C --> D["03 Body-mass zones<br/>A ≤300 kg<br/>B 300–2,000 kg<br/>C ≥5,000 kg"]
    D --> E["04 Zoned final diet δ¹³C<br/>zone-specific correction rule"]
    E --> F["05 Site openness<br/>spread · SD · open signal"]
    E --> G["06 Specimen plots<br/>paired CL–TJ<br/>δ¹³C–δ¹⁸O biplots"]
    E --> H["07 Collagen comparison"]
    E --> I["08 Sensitivity and<br/>reclassification"]
    F --> J["output/figures<br/>output/tables"]
    G --> J
    H --> J
    I --> J
```

## Repository structure

```text
.
├── config/
│   └── config.R
├── data/
│   └── master_dataset.xlsx
├── R/
│   ├── 01_prepare_data.R
│   ├── 02_enamel_diet_conversion.R
│   ├── 03_body_mass_zones.R
│   ├── 04_final_diet_values.R
│   ├── 05_site_openness.R
│   ├── 06_specimen_plots.R
│   ├── 07_collagen_comparison.R
│   ├── 08_sensitivity_reclassification.R
│   └── utils_method.R
├── output/
│   ├── figures/
│   └── tables/
├── README.md
└── .gitignore
```

## Important note

The scripts implement the analysis workflow developed for the thesis and
manuscript. Before reuse, users should check the input column names,
enrichment-factor definitions, body-mass boundaries, and site-specific
sample composition against their own dataset.
