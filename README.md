# Delay–Probability Asymmetry in Discounting

Reproducible analysis code for:

> Myerson, J., Green, L., Vanderveldt, A., & Wan, H. (in press).
> **Delay–probability asymmetry in discounting: An anomaly in multiattribute choice.**

[![Data: OSF](https://img.shields.io/badge/data-OSF%206cetp-blue)](https://osf.io/6cetp/)
[![Made with Quarto](https://img.shields.io/badge/made%20with-Quarto-75AADB)](https://quarto.org)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

## Summary

Most everyday decisions involve outcomes that are **both delayed and
probabilistic**, yet the discounting literature has largely studied delay and
probability in isolation. When the two are combined, probability appears to
dominate — a phenomenon we call the **delay–probability asymmetry**. Is this
asymmetry a genuine feature of multiattribute choice, or merely an artifact of the
particular delays, probabilities, and amounts used?

Across two experiments (Ns = 91 and 89), participants discounted a \$96 reward on:

- **Two-attribute** tasks — amount + *either* delay *or* probability, calibrated so
  that, tested separately, the two forms of discounting were equivalent; and
- a **three-attribute** task — amount + delay + probability, interleaving the
  two-attribute conditions among conditions in which the reward was *both* delayed
  and probabilistic.

**Key finding.** Combining delay and probability leaves probability discounting
essentially unchanged but *substantially reduces delay discounting*. Three
prominent, highly accurate descriptive models (Vanderveldt et al., 2015; Białaszek
et al., 2020; Killeen, 2023a) fit the three-attribute data almost perfectly yet
**fail to predict the asymmetry** from two-attribute behavior — they absorb it
after the fact through their delay parameters. The asymmetry is a robust anomaly
that future models of multiattribute choice should aim to *explain*.

## What this repository contains

| Path                                   | Description                                                            |
|----------------------------------------|-----------------------------------------------------------------------|
| [`analysis.qmd`](analysis.qmd)         | The complete, self-contained reproducible analysis (Quarto/R).        |
| [`data/`](data/)                       | Where the OSF data file goes (contents are **not** tracked — see below). |
| `delay-probability-asymmetry.Rproj`    | RStudio project (anchors `here()` to the repository root).            |
| [`LICENSE`](LICENSE)                   | MIT license (analysis code).                                          |
| [`CITATION.cff`](CITATION.cff)         | Machine-readable citation metadata.                                   |

The manuscript, primary data, literature, and prior working scripts are retained
locally but are intentionally excluded from version control (see `.gitignore`).

## Data availability

The de-identified data are archived on the **Open Science Framework**:

> **https://osf.io/6cetp/**

The analysis expects a single long-format file with one row per participant ×
condition:

| Column           | Description                                              |
|------------------|----------------------------------------------------------|
| `Experiment`     | 1 or 2                                                    |
| `ID`             | Participant identifier                                    |
| `Task`           | `2-Attribute` (standard) or `3-Attribute` (combined)     |
| `Delay (months)` | 0, 1, 6, 12, 36, or 60                                    |
| `Probability`    | 100, 98, 85, 70, 50, or 35 (percent chance)              |
| `SV`             | Indifference point — subjective value of the \$96 reward |

Download the data file from OSF and place it at **`data/Data_Asymmetry.csv`**
before rendering. The analysis derives everything else it needs (relative
subjective value, odds against, group means, areas under the curve). If the
archived column names differ slightly, only the first `read_csv()` in
`analysis.qmd` needs adjusting; it renames columns positionally.

## Reproducing the analysis

**Requirements:** R (≥ 4.2) and [Quarto](https://quarto.org) (≥ 1.3).

Install the R packages:

```r
install.packages(c(
  "here", "readr", "dplyr", "tidyr", "purrr", "tibble",   # data handling
  "minpack.lm", "numDeriv", "Matrix",                     # model fitting + delta method
  "glmmTMB",                                              # multilevel beta regression
  "ggplot2", "scales"                                     # figures
))
```

Then render the report from the repository root (or open the `.Rproj` in RStudio
and click **Render**):

```bash
quarto render analysis.qmd
```

This produces `analysis.html`, which reproduces the paper's parameter estimates
(Tables C1–D2), model correlations (Tables 2 and 4), the observed-versus-predicted
area-under-the-curve comparisons (Table 3), and the principal figures.

## How the analysis maps onto the paper

- **Baseline & interleaving** — degree of delay vs. probability discounting on
  two- and three-attribute tasks, via multilevel beta regression (Figures 1 & 7).
- **Individual-level asymmetry** — the change in each participant's asymmetry
  (Figures 2 & 6).
- **Descriptive fits** — the three models fit to the three-attribute data
  (Tables C2/D2), their mutual correlations (Tables 2/4), and fit quality (Fig 3).
- **Prediction test** — component models fit to the two-attribute tasks are held
  fixed to predict three-attribute AuCs; a delta-method contrast (Table 3) localizes
  the asymmetry to *delay* (Figure 4).

The analysis is written so that a single set of helper functions is applied to
**both experiments**, rather than duplicated — making the logic easy to audit and
extend.

## Citation

If you use this code, please cite the article (see [`CITATION.cff`](CITATION.cff))
and the data:

> Myerson, J., Green, L., Vanderveldt, A., & Wan, H. (in press). Delay–probability
> asymmetry in discounting: An anomaly in multiattribute choice.
>
> Data: https://osf.io/6cetp/

## License

The analysis code is released under the [MIT License](LICENSE). The associated
manuscript and data are governed by their respective publisher and OSF terms.

## Contact

Haoran Wan · Assistant Professor of Behavioral Sciences, Duke Kunshan University ·
<haoran.matt.wan@outlook.com>
