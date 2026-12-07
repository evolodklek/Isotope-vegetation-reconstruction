# Enamel isotope vegetation workflow

**R workflow for reconstructing Middle Pleistocene vegetation structure from stable carbon and oxygen isotopes in large-herbivore tooth enamel. The workflow compiles a specimen-level dataset, converts enamel δ13C into diet-equivalent δ13C using alternative enrichment-correction approaches, applies a body-mass-zone-based correction strategy, and assesses how correction choice affects site-level vegetation and openness reconstructions.**

Developed for the M.Sc. thesis *¹³C as tracer of Middle Pleistocene forest development* (University of Tübingen, 2026). The case study covers six Middle to Late Pleistocene faunal assemblages in southern Germany, from Mauer (MIS 15) to the Swabian Jura caves Vogelherd and Bockstein (MIS 3).


## What this project does

The workflow builds a specimen-level dataset, converts measured enamel δ¹³C values into diet-equivalent δ¹³C values, applies alternative enrichment-correction approaches, and evaluates how the choice of correction affects site-level vegetation and openness reconstructions.

## Workflow

```mermaid
flowchart TD
    A[("Master dataset<br/>153 specimens, published + unpublished")] --> B["01 Prepare data<br/>standardise columns, harmonise sites"]
    B --> C["Enamel → diet conversion<br/>CL and TJ enrichment"]
    C --> D["Mass zones<br/>A ≤300 kg · B 300–2000 kg · C ≥5000 kg"]
    D --> E["Zoned final diet δ13C <br/> Zone boundaries<br/>offset vs body mass"]
    E --> G["03 Site openness<br/>spread · SD · open signal"]
    E --> H["05–07 Specimen plots<br/>paired · biplots δ13C–δ18O"]
    E --> I["08 Collagen comparison"]
    E --> J["09 Sensitivity and<br/>reclassification"]
    G --> K["output/figures · output/tables"]
    H --> K
    I --> K
    J --> K
```

## Method-sensitivity analyses

The workflow assesses how much the choice of enrichment-correction approach matters through:

- Paired CL–TJ comparisons at specimen, taxon and site levels.
- Comparison with collagen-derived carbon-isotope values where available.
- Sensitivity and reclassification analyses.
- Site-level analyses with and without compositionally mixed or
  time-averaged assemblages.

These analyses test whether the main ecological patterns are robust to the correction strategy, rather than claiming that either correction provides a definitive estimate of true Pleistocene diet.

## The calculation

<p>
Measured enamel &delta;<sup>13</sup>C values are converted into diet-equivalent
&delta;<sup>13</sup>C values using two alternative enrichment-correction approaches:
</p>

<ul>
  <li>
    <strong>CL:</strong> digestive-physiology-based enrichment following
    Cerling et al. (2021).
  </li>
  <li>
    <strong>TJ:</strong> body-mass-based enrichment following
    Tejada-Lara et al. (2018).
  </li>
</ul>

<p>
The conversion uses the enamel&ndash;diet enrichment relationship:
</p>

<p>
<em>&alpha;</em> =
(&delta;<sup>13</sup>C<sub>enamel</sub> + 1000) /
(&delta;<sup>13</sup>C<sub>diet</sub> + 1000)
</p>

<p>
<em>&epsilon;</em> = (<em>&alpha;</em> &minus; 1) &times; 1000
</p>

<p>
&delta;<sup>13</sup>C<sub>diet</sub> =
((&delta;<sup>13</sup>C<sub>enamel</sub> + 1000) /
(1 + <em>&epsilon;</em> / 1000)) &minus; 1000
</p>

<p>
The enrichment factor, <em>&epsilon;</em>, is derived either from CL, which uses digestive physiology, or from TJ, which uses body mass. The master dataset contains the resulting CL and TJ enrichment values, including available minimum and maximum estimates. Script <code>01_prepare_data.R</code> recalculates diet values from the enrichment columns and reports any inconsistencies with the original derived values.
</p>


**Zoned rule** (`R/utils_method.R`, parameters in `config/config.R`):

The two correction approaches are combined through a body-mass zoned rule. The zones were defined from the observed relationship between CL–TJ offsets, body mass, digestive physiology, and site-level faunal composition.

| Zone | Body mass | Estimates retained | Final diet value |
|---|---:|---|---|
| A: small-bodied taxa | ≤ 300 kg | CL and TJ | Mean of CL and TJ |
| B: mid-sized taxa | 300–2,000 kg | CL primary; TJ sensitivity check | CL shifted by `cl_shift_permil` (1‰) toward TJ |
| Undefined interval | 2,000–5,000 kg | None | `NA`; not included into the study dataset |
| C: large-bodied taxa | ≥ 5,000 kg | CL only | CL |

The zoning framework was developed from observed CL–TJ divergence across sites and faunal assemblages. Zone A showed meaningful divergence between the two correction approaches, so both estimates were retained and interpreted together. Zone B showed relatively limited divergence, and CL was used as the primary estimate while TJ was retained as a sensitivity check. Zone C was treated with CL only because TJ showed larger and more consistent divergence in very large-bodied taxa, particularly where body mass approached or exceeded the calibrated range of the TJ regression.

This approach does not claim that either correction is universally superior. Instead, it applies a transparent, zone-specific correction strategy and tests whether ecological interpretations depend on the correction used.

## Vegetation reconstruction

For each site, the workflow reconstructs vegetation structure using:

- The spread and standard deviation of final diet δ¹³C values.
- Within-site and among-taxon heterogeneity.
- The proportion of specimens with an open isotopic signal.
- Chronological arrangement of sites and assemblages.

The open signal is defined as the share of specimens whose final diet δ¹³C value is above −27‰. This corresponds to an enamel δ¹³C threshold of approximately −13‰. The two thresholds represent the same ecological boundary expressed on different scales; they are separated by 14‰ and are not treated as independent tests.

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

## Getting started

**Requirements:** R ≥ 4.1 and the packages `dplyr`, `tidyr`, `ggplot2`, `readxl`, `readr`, `stringr`, `forcats`, `tibble`, `patchwork`, `ggrepel` (optional: `plotly`, `htmlwidgets` for the interactive figure).

```r
install.packages(c("dplyr","tidyr","ggplot2","readxl","readr","stringr",
                   "forcats","tibble","patchwork","ggrepel"))
install.packages(c("plotly","htmlwidgets"))   # optional
```

1. **Clone or download the repository** and note the full path of the folder that contains `config/`, `R/` and `scripts/` (the _project root_).
    
2. **Tell R where the project root is.** Every script uses relative paths such as `config/config.R`, so the working directory must be the project root. Run this once per R session, in the R console and **not** inside any project file:
    
    ```r
    setwd("C:/Users/<your-user-name>/.../enamel-isotope-vegetation-workflow")   # your REAL path
    getwd()        # prints the folder R is working in
    list.files()   # should show: config  data  docs  output  R  scripts ...
    ```
    
    - Use forward slashes (`/`), even on Windows. A backslash path such as `"C:\Users\..."` gives an error. Write `\\` instead if you need backslashes.
    - Replace everything after `setwd(` with the real path of your folder. The path in the example is only a placeholder; if it does not exist, R stops with `cannot change working directory`.
    - In RStudio you can also use _Session → Set Working Directory → Choose Directory…_, or create an RStudio Project in the folder (_File → New Project → Existing Directory_) so that the working directory is set automatically each time.
    - If `list.files()` does not show `config` and `scripts`, you are in the wrong folder, and script 01 will stop with _"Run scripts from the project root"_.
    - Do not put `setwd()` or `install.packages()` into `config/config.R` or any other script of the project. They belong in the console only.
3. **Install the packages once** (see Requirements above).
    
4. **Add the master table** at `data/raw/master_dataset.xlsx` (or `.csv`). The exact columns are described in [Dataset structure](https://claude.ai/chat/ee8530d1-6f92-4c63-b8e2-04480aef75af#dataset-structure-master-table-template).
    
5. **Run the workflow.** Start with script 01, which must always run first:
    
    ```r
    source("scripts/01_prepare_data.R")   # prepares the data and runs the checks
    source("scripts/run_all.R")           # or: run all scripts in order
    ```
    
    The remaining scripts can be run one by one in numerical order. Figures are saved to `output/figures/`, tables to `output/tables/`.

### Columns

**Core** = needed by every run. **Script-specific** = only the named scripts stop without it. **Optional** = read and kept, but not needed for the figures.

|#|Column header|Type|Required|Description|
|---|---|---|---|---|
|1|`Taxon`|text|Core|Species name, e.g. `Cervus elaphus`. The same spelling must be used for all specimens of a taxon.|
|2|`Origin`|text|Optional|Locality as recorded (e.g. a cave or pit). Used for the Bad Cannstatt split (script 03) and the per-locality biplots (script 07).|
|3|`Sites`|text|Core|Site group used for the analysis (see the format rules above). If the whole column is missing, `Origin` is used instead.|
|4|`CO3-content`|number|Optional|Carbonate content of the enamel (%).|
|5|`d13C (‰ VPDB)`|number|Core|Measured enamel δ¹³C.|
|6|`d18O (‰ SMOW)`|number|Script 07|Measured enamel δ¹⁸O. Specimens without it are left out of the biplots.|
|7|`Mesowear`|text/number|Optional|Mesowear score where available.|
|8|`Tooth`|text|Optional|Tooth position, e.g. `M2`.|
|9|`Reference` (first)|text|Optional|Source of the isotope data, or "unpublished".|
|10|`BM estimates (kg)`|number|Core|Body-mass estimate; decides the mass zone.|
|11|`BM_min (kg)`|number|Script 02|Lower bound of the body-mass range.|
|12|`BM_max (kg)`|number|Script 02|Upper bound of the body-mass range.|
|13|`Reference` (second)|text|Optional|Source of the body-mass estimate.|
|14|`Physiology`|text|Optional|Digestive-physiology class used for CL.|
|15|`Formula`|text|Optional|TJ regression used.|
|16–18|`LN(TJ)`, `LN(TJ_MIN)`, `LN(TJ_MAX)`|number|Optional|Log inputs of the TJ regression, kept as provided.|
|19|`TJ`|number|Check only|TJ enrichment ε (‰). Used only for the consistency check in script 01.|
|20–21|`TJ_MIN`, `TJ_MAX`|number|Optional|ε for the minimum and maximum body mass.|
|22|`d13C_TJ`|number|Core|Diet δ¹³C from TJ.|
|23|`d13C_TJ_MIN`|number|Scripts 02, 06|Lower bound of the TJ diet value.|
|24|`d13C_TJ_MAX`|number|Scripts 02, 06|Upper bound of the TJ diet value.|
|25|`CL`|number|Check only|CL enrichment ε (‰). Used only for the consistency check in script 01.|
|26|`d13C_CL`|number|Core|Diet δ¹³C from CL.|
|27|`d13C_CL_MIN`|number|Script 06|Lower bound of the CL diet value.|
|28|`d13C_CL_MAX`|number|Script 06|Upper bound of the CL diet value.|
|29|`Mass zone`|text|Optional|Zone as recorded (`Zone A`, `Zone B`, `Zone C`). Recomputed from body mass and cross-checked.|
|30|`Method`|text|Optional|Method label as recorded.|
|31|`Final values`|number|Optional|Final diet value as recorded. Recomputed and cross-checked.|

## Script reference

| Script | Purpose | Main outputs |
|---|---|---|
| `01_prepare_data.R` | Read and standardise the master table, harmonise sites, apply the zoned correction, run consistency checks | `data/processed/master_processed.rds`, `master_processed.csv` |
| `02_zone_boundaries.R` | CL–TJ offset vs ln body mass, quadratic fit, zones from offset thresholds, mass values where the curve crosses the thresholds, zone agreement check, Table S2 | `zone_boundaries_*.png`, `zone_boundaries_derived.csv`, `zone_agreement.csv`, `table_S2_zones_by_taxon.csv` |
| `03_site_openness.R` | Site spread, heterogeneity, open signal, Bad Cannstatt split; recomputes the thesis open-signal values and reports differences | `site_*.png`, `site_summary.csv`, `open_signal_check.csv` |
| `03b_interactive_openness_figure.R` | Interactive dual-axis figure (boxplots + open-signal bars) | `combined_carbon_openness_dual_axis.html` |
| `04_plot_method_scheme.R` | Conceptual scheme of the method | `method_scheme.png` |
| `05_plot_raw_vs_diet.R` | Per-specimen raw enamel → diet values by site | `raw_vs_diet_group1/2.png` |
| `06_paired_comparison.R` | TJ vs CL for the same individuals; boxplots by taxon | `paired_cervids.png`, `paired_proboscideans.png`, `boxplots_by_taxon.png` |
| `07_biplots_d13C_d18O.R` | δ¹³C–δ¹⁸O biplots (ellipses, hulls, error bars), final plotting table | `biplot_*.png`, `final_plotting_table.csv` |
| `08_collagen_validation.R` | CL, TJ and the zoned estimate against collagen-derived values | `method_vs_collagen_validation.png`, `collagen_*.csv` |
| `09_sensitivity_reclassification.R` | **New.** Reclassification of open/closed between CL and TJ; scan of shift and threshold | `reclassification_*`, `sensitivity_*` |

## Example outputs

Figures from the thesis (generated again, with the current scripts, in `output/figures/`).

| | |
|:---:|:---:|
| <img src="enamel-isotope-vegetation-workflow/docs/figures/zone_boundaries.png" width="420"> | <img src="enamel-isotope-vegetation-workflow/docs/figures/paired_cervids.png" width="420"> |
| CL–TJ offset against body mass, with zones | TJ vs CL for the same individuals (cervids) |
| <img src="enamel-isotope-vegetation-workflow/docs/figures/boxplots_by_taxon.png" width="420"> | <img src="enamel-isotope-vegetation-workflow/docs/figures/paired_proboscideans.png" width="420"> |
| CL and TJ by taxon | TJ vs CL for proboscideans |

## Configuration and sensitivity

Every analyst-chosen number is in `config/config.R`: zone mass breaks, the Zone-B shift (1 ‰), the offset thresholds (+0.5 / −1 ‰), the diet threshold (−27 ‰), site spelling, chronology and colours. Change a value, re-run script 01, and everything downstream updates. Script 09 shows how the site-level open signal responds to the shift and the threshold.

## Limitations and known issues

These are parameters and design choices to be aware of when interpreting results.

- **The 1 ‰ shift and the offset thresholds are analyst-chosen.** The Zone-B shift applies the full amount regardless of how large |TJ − CL| is. Use script 09 to report results across 0–1.5 ‰.
- **The correction is mostly arithmetic.** CL and TJ are deterministic functions of the assumed body mass and physiology, so the CL–TJ offset is a consequence of the formulas. The empirical content lies in what the offset does to the open/closed classification (script 09).
- **Zones are applied by body mass but diagnosed by offset.** Script 02 reports where the two definitions disagree. Zones A and C are almost single taxonomic groups, so body mass and taxon cannot be separated.
- **The −27 ‰ baseline is fixed from MIS 15 to MIS 3.** No correction for changing atmospheric δ¹³C or precipitation is applied.
- **Collagen comparison (script 08) is a consistency check, not an accuracy test.** Enamel (Vogelherd/Bockstein, n = 5) and collagen (Hohle Fels, n = 7) come from different localities, and in this table the zoned value equals CL − 1 ‰ by construction.
- **Open signal is not land cover.** The share of specimens above a threshold is not directly comparable with pollen-based land-cover proportions (REVEALS-LOVE). The 80 % line is shown for orientation only.
- **Chronology labels need verification.** The original scripts disagree (Bad Cannstatt: MIS 5 vs MIS 11; Sammet: MIS 10 vs MIS 11). Edit `config$chronology` once confirmed.
- **Undefined mass range.** Specimens between 2000 and 5000 kg get no final value (none in the thesis dataset).
- **TJ and CL enrichment values are read from the dataset.** The regression coefficients and physiology classes are not re-implemented here.

## Roadmap

- Monte Carlo propagation of CL/TJ and body-mass uncertainty, giving the probability that a specimen is open
- Data-derived divergence threshold instead of a fixed value
- Continuous weighting of CL and TJ instead of hard zones
- Mixture models on δ¹³C–δ¹⁸O for time-averaged assemblages
- Validation on modern reference taxa with known diet and habitat

## Data availability

The master dataset combines published and unpublished measurements. Published data are cited in the `Reference` columns; unpublished data are not distributed with this repository.

## How to cite

Klekovkin, V. (2026). *Enamel isotope vegetation workflow* [Software]. https://github.com/<your-username>/enamel-isotope-vegetation-workflow (see `CITATION.cff`).
Thesis: Klekovkin, V. (2026). *¹³C as tracer of Middle Pleistocene forest development*. M.Sc. thesis, University of Tübingen.

## References

- Cerling, T.E., et al. (2021). *Frontiers in Ecology and Evolution* 9, 638568. https://doi.org/10.3389/fevo.2021.638568
- Tejada-Lara, J.V., et al. (2018). Body mass predicts isotope enrichment in herbivorous mammals. *Proceedings of the Royal Society B* 285(1881).
- Kohn, M.J. (2010). Carbon isotope compositions of terrestrial C3 plants as indicators of (paleo)ecology and (paleo)climate. *PNAS* 107. https://doi.org/10.1073/pnas.1004933107
- Pearce, E.A., et al. (2023). Substantial light woodland and open vegetation characterised the temperate forest biome before *Homo sapiens*. *Science Advances* 9, eadi9135.

## Acknowledgements

Thesis supervision: Prof. Hervé Bocherens and Dr. Dorothee Drucker, University of Tübingen. <!-- confirm wording and data-sharing permission with the supervisors before publishing -->

## License

Code: MIT (see `LICENSE`). Data are not covered by this license.
