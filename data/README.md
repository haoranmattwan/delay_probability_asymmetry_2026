# Data

The data for this project are **not** stored in this repository. They are archived,
de-identified, on the Open Science Framework:

> **https://osf.io/6cetp/**

## What to download

Download the study data file and save it in **this folder** as:

```
data/Data_Asymmetry.csv
```

`analysis.qmd` reads exactly this path (`here("data", "Data_Asymmetry.csv")`).

## Expected format

One row per participant × condition:

| Column           | Type    | Values                                          |
|------------------|---------|-------------------------------------------------|
| `Experiment`     | integer | 1, 2                                            |
| `ID`             | integer | participant identifier                          |
| `Task`           | string  | `2-Attribute`, `3-Attribute`                    |
| `Delay (months)` | numeric | 0, 1, 6, 12, 36, 60                             |
| `Probability`    | numeric | 100, 98, 85, 70, 50, 35 (percent chance)        |
| `SV`             | numeric | indifference point (subjective value of \$96)   |

Each participant contributes 45 rows: 10 two-attribute conditions (5 delay + 5
probability) and 35 three-attribute conditions.

If the archived file uses slightly different column headers, only the first
`read_csv()` call in `analysis.qmd` needs to be adjusted — it assigns the stable
names above positionally.
