# Preliminaries --------------------------------------------------------------

library(dplyr)
library(tidyr)
library(minpack.lm)
library(glmmTMB)

analysis_dir <- if (file.exists("Analysis/DataTrim.R")) "Analysis" else "."
source(file.path(analysis_dir, "Function.R"))
source(file.path(analysis_dir, "DataTrim.R"))

print(count(participants, experiment))

# Experiment 1 ---------------------------------------------------------------

## Delay and Probability Discounting

scores1 <- filter(scores, experiment == 1)
scores1 |>
  group_by(condition, dimension) |>
  summarise(n = n(), mean_AuC = mean(AuC), sd_AuC = sd(AuC), .groups = "drop") |>
  print()
tests1 <- AuC_tests(scores1)
print(tests1)

## Individual Differences in Asymmetry

asymmetry |>
  filter(experiment == 1) |>
  summarise(standard = mean(Standard), interleaved = mean(Interleaved),
            larger = sum(change > 0), equal = sum(change == 0), smaller = sum(change < 0)) |>
  print()

## Two-Attribute Discounting Models

two1 <- two_attribute(filter(standard, experiment == 1))
print(model_summary(two1$delay))
print(model_summary(two1$probability))

## Three-Attribute Discounting Models

combined1 <- filter(combined, experiment == 1)
three1 <- three_attribute(combined1)
print(model_summary(three1))
print(model_correlations(three1, combined1))

## Observed and Predicted AuCs

predictions <- compare_AuCs(combined1, two1)
print(predictions$delay, width = Inf)
print(predictions$probability, width = Inf)
print(sapply(predictions, function(x) sum(x$difference)))

# Experiment 2 ---------------------------------------------------------------

## Delay and Probability Discounting

scores2 <- filter(scores, experiment == 2)
scores2 |>
  group_by(condition, dimension) |>
  summarise(n = n(), mean_AuC = mean(AuC), sd_AuC = sd(AuC), .groups = "drop") |>
  print()
tests2 <- AuC_tests(scores2)
print(tests2)

## Individual Differences in Asymmetry

asymmetry |>
  filter(experiment == 2) |>
  summarise(standard = mean(Standard), interleaved = mean(Interleaved),
            larger = sum(change > 0), equal = sum(change == 0), smaller = sum(change < 0)) |>
  print()

## Two-Attribute Discounting Models

two2 <- two_attribute(filter(standard, experiment == 2))
print(model_summary(two2$delay))
print(model_summary(two2$probability))

## Three-Attribute Discounting Models

combined2 <- filter(combined, experiment == 2)
three2 <- three_attribute(combined2)
print(model_summary(three2))
print(model_correlations(three2, combined2))

# Between-Experiment Correlation ---------------------------------------------

values <- combined |>
  select(experiment, delay, probability, value) |>
  pivot_wider(names_from = experiment, names_prefix = "exp", values_from = value)

# Immediate, certain $96 reward
values <- add_row(values, delay = 0, probability = 1, exp1 = 1, exp2 = 1)
print(cor(values$exp1, values$exp2))
