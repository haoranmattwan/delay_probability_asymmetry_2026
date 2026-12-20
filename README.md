# Delay–Probability Asymmetry in Discounting

This study examined how people discount monetary rewards that are delayed, probabilistic, or both, and whether the order of the discounting tasks affects the delay–probability asymmetry.

Myerson, J., Green, L., Vanderveldt, A., & Wan, H. (2026). [Delay–probability asymmetry in discounting: An anomaly in multiattribute choice.](https://doi.org/10.1002/jeab.70123) *Journal of the Experimental Analysis of Behavior, 126*(1), e70123.

## Analysis

The [R script](Analysis/Analysis.R) compares delay and probability discounting across two experiments using area under the curve (AuC) and models of two- and three-attribute choice.

Download [Data_Asymmetry.csv](https://osf.io/sgd3w/) from [OSF](https://osf.io/6cetp/) and save it in `Analysis/`.

Install `dplyr`, `tidyr`, `minpack.lm`, and `glmmTMB`. Run this command from the project folder.

```sh
Rscript Analysis/Analysis.R
```

[Data preparation](Analysis/DataTrim.R) · [Functions](Analysis/Function.R) · [R package versions](renv.lock)

The [MIT license](LICENSE) applies to the code.
