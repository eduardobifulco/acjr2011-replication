# Replication of Acemoglu, Cantoni, Johnson and Robinson (2011)

Replication code for Problem Set 3 of *Empirical Methods* (University of Zurich, autumn 2026): a replication report on

> Acemoglu, D., Cantoni, D., Johnson, S., & Robinson, J. A. (2011). The consequences of radical reform: The French Revolution. *American Economic Review*, 101(7), 3286–3307. https://doi.org/10.1257/aer.101.7.3286

The code reproduces the paper's main result, Table 6 (columns 1 to 5, plus the reduced form), Figures 1 and 2A, and Table 3, column 1, as a check. It produces Table 1, Figure 1 and every number quoted in Section c) of the report.

## Data availability

The analysis uses the authors' replication dataset, unmodified:

| | |
|---|---|
| File | `20100816_replication_dataset.dta` (Stata format, 86,737 bytes) |
| Source | Authors' replication package: openICPSR project 112481, https://doi.org/10.3886/E112481V1 |
| SHA-256 | `8923a8d52dc6894afc646b8e7ea0a0742d7d0c0eea5a12193d3a43c07a178fa3` |
| Where to put it | the root of this repository, next to this README |

The dataset is not included in this repository: its distribution page states no licence and refers reuse questions to the authors. Download it from the source above and place it in the repository root. The authors' Stata do-file (`20100816_replication.do`, same package) is not needed to run the code; we used it to match commands and options.

To check that you have the same file: `sha256sum 20100816_replication_dataset.dta` (Linux/macOS) or `Get-FileHash 20100816_replication_dataset.dta` (Windows PowerShell).

## Folder structure

```
.
├── README.md
├── LICENSE
├── 20100816_replication_dataset.dta   <- authors' data, to be downloaded (not tracked)
└── replication_c/
    ├── main_result.R                  <- master script: runs the whole analysis
    ├── log_main_result.txt            <- log: every number quoted in the report, and all checks
    ├── session_info.txt               <- R session and package versions used
    ├── tables/
    │   ├── table_main.tex             <- Table 1 of the report (LaTeX)
    │   └── table_main.csv             <- same estimates, full precision, with the published values
    └── figures/
        ├── figure_main.pdf            <- Figure 1 of the report
        └── figure_main.png
```

## Software

R 4.3.3 with the packages `fixest` 0.14.2, `haven` 2.5.4, `ggplot2` 3.4.4 and `sandwich` 3.1.0 (full session in `replication_c/session_info.txt`). Install them once:

```r
install.packages(c("haven", "fixest", "ggplot2", "sandwich"))
```

## How to run

1. Place `20100816_replication_dataset.dta` in the repository root (see above).
2. Set the working directory to `replication_c/`.
3. Run the master script: `Rscript main_result.R` from a terminal, or `source("main_result.R")` in RStudio.

The script runs in a few seconds and rewrites everything in `tables/`, `figures/` and `log_main_result.txt`. The committed outputs are those of the run used for the report.

## What each output corresponds to in the report

| Report | Produced by `main_result.R` as |
|---|---|
| Table 1 (replication of ACJR Table 6) | `tables/table_main.tex`, `tables/table_main.csv` |
| Figure 1 (replication of ACJR Figures 1 and 2A) | `figures/figure_main.pdf`, `figures/figure_main.png` |
| Numbers in the text of Section c) and in Worksheet A.3 | `log_main_result.txt`, sections 1 to 6 |

## Reproducibility checklist

- [x] A README describes the folder structure, the software and package versions, and the order in which the scripts are run.
- [x] One master script (`replication_c/main_result.R`) runs the whole analysis, starting from the raw data.
- [x] The raw data are not modified; all cleaning is done in code.
- [x] The code only uses relative file paths.
- [x] Every table and figure in the report is produced by the script.
- [x] Random seeds: not needed, no step involves simulation or bootstrapping.

## Licence

The code in this repository is released under the MIT licence (see `LICENSE`). The data belong to the authors of the original paper and are not covered by this licence.

## Part D – Critical Evaluation and Sensitivity Analysis

The `critical_evaluation_d/` folder contains:

- `critical_evaluation.R`: reproduces the baseline first-stage and 2SLS regressions and performs the sensitivity analysis.
- `sensitivity_analysis.csv`: numerical results of the sensitivity analysis.
- `sensitivity_plot.pdf`: graphical illustration of sensitivity to violations of the exclusion restriction.

### How to run Part D

1. Obtain the original dataset as described in the Data availability section.
2. Install the required R packages: `haven` and `fixest`.
3. Run `critical_evaluation.R` from the working directory containing the original dataset.

Part D can be executed independently of Part C.

The baseline IV estimate is 0.290559, the first-stage coefficient is 1.166205, and the estimation sample contains 74 observations.

The sensitivity analysis evaluates how hypothetical violations of the exclusion restriction affect the estimated causal effect. No random seed is required.
