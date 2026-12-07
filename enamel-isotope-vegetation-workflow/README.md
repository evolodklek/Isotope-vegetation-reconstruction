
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
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Stable-isotope vegetation reconstruction</title>
</head>

<body>

<h1>Stable-isotope vegetation reconstruction</h1>

<p>
This repository contains the R workflow used to reconstruct vegetation structure
from stable carbon and oxygen isotopes in large-herbivore tooth enamel across
Middle Pleistocene faunal assemblages in southern Germany.
</p>

<p>
The workflow builds a specimen-level dataset, converts measured enamel
&delta;<sup>13</sup>C values into diet-equivalent &delta;<sup>13</sup>C values,
applies alternative enrichment-correction approaches, and evaluates how the
choice of correction affects site-level vegetation and openness reconstructions.
</p>

<h2>Study design</h2>

<p>
The dataset comprises 153 enamel samples from published and unpublished isotope
records. For each specimen, the workflow compiles taxonomic identity, body-mass
estimates, digestive-physiology assignment, and the enrichment inputs required
for the carbon-isotope correction.
</p>

<h2>Enamel-to-diet conversion</h2>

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
The enrichment factor, <em>&epsilon;</em>, is derived either from CL, which uses
digestive physiology, or from TJ, which uses body mass. The master dataset
contains the resulting CL and TJ enrichment values, including available minimum
and maximum estimates. Script <code>01_prepare_data.R</code> recalculates diet
values from the enrichment columns and reports any inconsistencies with the
original derived values.
</p>

<h2>Body-mass-zone correction strategy</h2>

<p>
The two correction approaches are combined through a body-mass-zone-based rule.
The zones were defined from the observed relationship between CL&ndash;TJ
offsets, body mass, digestive physiology, and site-level faunal composition.
</p>

<table>
  <thead>
    <tr>
      <th>Zone</th>
      <th>Body mass</th>
      <th>Estimates retained</th>
      <th>Final diet value</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><strong>A: small-bodied taxa</strong></td>
      <td>&le; 300 kg</td>
      <td>CL and TJ</td>
      <td>Mean of CL and TJ</td>
    </tr>
    <tr>
      <td><strong>B: mid-sized taxa</strong></td>
      <td>300&ndash;2,000 kg</td>
      <td>CL primary; TJ sensitivity check</td>
      <td>CL shifted by <code>cl_shift_permil</code> (1&permil;) toward TJ</td>
    </tr>
    <tr>
      <td><strong>Undefined interval</strong></td>
      <td>2,000&ndash;5,000 kg</td>
      <td>None</td>
      <td><code>NA</code>; a warning is issued</td>
    </tr>
    <tr>
      <td><strong>C: large-bodied taxa</strong></td>
      <td>&ge; 5,000 kg</td>
      <td>CL only</td>
      <td>CL</td>
    </tr>
  </tbody>
</table>

<p>
The zoning framework was developed from observed CL&ndash;TJ divergence across
sites and faunal assemblages. Zone A showed meaningful divergence between the
two correction approaches, so both estimates were retained and interpreted
together. Zone B showed relatively limited divergence, and CL was used as the
primary estimate while TJ was retained as a sensitivity check. Zone C was
treated with CL only because TJ showed larger and more consistent divergence in
very large-bodied taxa, particularly where body mass approached or exceeded the
calibrated range of the TJ regression.
</p>

<p>
This approach does not claim that either correction is universally superior.
Instead, it applies a transparent, zone-specific correction strategy and tests
whether ecological interpretations depend on the correction used.
</p>

<h2>Vegetation reconstruction</h2>

<p>
For each site, the workflow reconstructs vegetation structure using:
</p>

<ul>
  <li>The spread and standard deviation of final diet &delta;<sup>13</sup>C values.</li>
  <li>Within-site and among-taxon heterogeneity.</li>
  <li>The proportion of specimens with an open isotopic signal.</li>
  <li>Chronological arrangement of sites and assemblages.</li>
</ul>

<p>
The open signal is defined as the share of specimens whose final diet
&delta;<sup>13</sup>C value is above &minus;27&permil;. This corresponds to an
enamel &delta;<sup>13</sup>C threshold of approximately &minus;13&permil;.
The two thresholds represent the same ecological boundary expressed on
different scales; they are separated by 14&permil; and are not treated as
independent tests.
</p>

<h2>Method-sensitivity analyses</h2>

<p>
The workflow assesses how much the choice of enrichment-correction approach
matters through:
</p>

<ul>
  <li>Paired CL&ndash;TJ comparisons at specimen, taxon and site levels.</li>
  <li>Comparison with collagen-derived carbon-isotope values where available.</li>
  <li>Sensitivity and reclassification analyses.</li>
  <li>Site-level analyses with and without compositionally mixed or
      time-averaged assemblages.</li>
</ul>

<p>
These analyses test whether the main ecological patterns are robust to the
correction strategy, rather than claiming that either correction provides a
definitive estimate of true Pleistocene diet.
</p>


## Workflow

```mermaid
text
flowchart TD
    A[("Master dataset153 specimenspublished + unpublished")] --> B["01 Prepare datastandardise columnsharmonise sites"]
    B --> C["02 Enamel-to-diet conversionCL and TJ enrichment"]
    C --> D["03 Body-mass zonesA ≤300 kgB 300–2,000 kgC ≥5,000 kg"]
    D --> E["04 Zoned final diet δ¹³Czone-specific correction rule"]
    E --> F["05 Site opennessspread · SD · open signal"]
    E --> G["06 Specimen plotspaired CL–TJδ¹³C–δ¹⁸O biplots"]
    E --> H["07 Collagen comparison"]
    E --> I["08 Sensitivity andreclassification"]
    F --> J["output/figuresoutput/tables"]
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
<h2>Important note</h2>

<p>
The scripts implement the analysis workflow developed for the thesis and
manuscript. Before reuse, users should check the input column names,
enrichment-factor definitions, body-mass boundaries, and site-specific sample
composition against their own dataset.
</p>

</body>
</html>
