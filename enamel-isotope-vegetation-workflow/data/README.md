# Data

## Master dataset (not tracked by default)

The workflow expects one table with **one row per tooth-enamel sample** (153 specimens in the
thesis dataset) at `data/raw/master_dataset.xlsx` (or `.csv`; change `config$paths$data_master`).
An empty template with the exact headers is in `data/templates/master_dataset_template.csv`.

The dataset was compiled by the author from **published and unpublished** enamel isotope data.
Unpublished measurements belong to the research group that produced them: do not commit them to a
public repository without permission (`data/raw/` is git-ignored for that reason).

| Column (as in the master table) | Canonical name in R | Meaning |
|---|---|---|
| Taxon | `taxon` | Species |
| Origin | `origin` | Locality as recorded (e.g. Villa Seckendorff, Vogelherd) |
| Sites | `site` | Site group used in the analysis (harmonised by `config$site_lookup`) |
| CO3-content | `co3_content` | Carbonate content of the enamel |
| d13C (‰ VPDB) | `d13c_enamel` | Measured enamel δ13C |
| d18O (‰ SMOW) | `d18o` | Measured enamel δ18O |
| Mesowear | `mesowear` | Mesowear score (where available) |
| Tooth | `tooth` | Tooth position |
| Reference (1st) | `ref_isotope` | Source of the isotope data |
| BM estimates, kg | `bm_kg` | Body-mass estimate |
| BM_min, kg / BM_max, kg | `bm_min_kg` / `bm_max_kg` | Body-mass range |
| Reference (2nd) | `ref_bm` | Source of the body-mass estimate |
| Physiology | `physiology` | Digestive physiology class used for CL |
| Formula | `formula` | TJ regression used |
| LN(TJ), LN(TJ_MIN), LN(TJ_MAX) | `ln_tj*` | Log input of the TJ regression, as provided |
| TJ, TJ_MIN, TJ_MAX | `eps_tj*` | TJ enrichment (ε, ‰) for mean / min / max body mass |
| d13C_TJ, _MIN, _MAX | `d13c_tj*` | Diet δ13C from TJ |
| CL | `eps_cl` | CL enrichment (ε, ‰) |
| d13C_CL, _MIN, _MAX | `d13c_cl*` | Diet δ13C from CL |
| Mass zone | `mass_zone` | Zone as recorded in the table (cross-checked against the recomputed zone) |
| Method | `method_label` | Method label as recorded |
| Final values | `final_value` | Final value as recorded (cross-checked against the recomputed `final_diet`) |

`scripts/01_prepare_data.R` accepts these headers and the older per-script workbook headers
(`Taxa`, `Sites`, `corrected_value_CL`, `BM_group`, …). If a column is missing it stops and lists
the columns it found.

## `collagen_validation.csv`

Hand-entered table copied from the thesis analysis (Equus enamel, Vogelherd/Bockstein, versus
collagen-derived diet-equivalent values, Hohle Fels). `d13c_novel_thesis` is the value recorded in
the thesis; script 08 recomputes it from `d13c_cl` and `d13c_tj` and reports any difference.
**TODO:** document here how collagen δ13C was converted to a diet-equivalent value (offset and source).
