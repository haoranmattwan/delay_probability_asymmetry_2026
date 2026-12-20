# Data Preparation -----------------------------------------------------------

data_file <- Sys.getenv("DELAY_PROBABILITY_DATA", file.path(analysis_dir, "Data_Asymmetry.csv"))
if (!file.exists(data_file)) {
  stop("Download Data_Asymmetry.csv from https://osf.io/6cetp/ and save it in Analysis/.")
}
dat <- read.csv(data_file, check.names = FALSE, fileEncoding = "UTF-8-BOM")

names(dat)[names(dat) == "Participant #"] <- "ID"
names(dat)[names(dat) == "Probability (%)"] <- "Probability"
names(dat)[names(dat) == "Subjective Value"] <- "SV"

key <- c("Experiment", "ID", "Task", "Delay (months)", "Probability")
stopifnot(
  !anyDuplicated(names(dat)), setequal(names(dat), c(key, "SV")),
  nrow(dat) == 8100, !anyNA(dat), !anyDuplicated(dat[key]),
  all(vapply(dat[setdiff(names(dat), "Task")], is.numeric, logical(1))),
  all(dat$Task %in% c("2-Attribute", "3-Attribute")),
  all(dat$`Delay (months)` %in% c(0, 1, 6, 12, 36, 60)),
  all(dat$Probability %in% c(100, 98, 85, 70, 50, 35)),
  all(dat$SV > 0 & dat$SV < 96)
)

responses <- dat |>
  transmute(experiment = Experiment, id = ID, task = Task,
            delay = `Delay (months)`, probability = Probability / 100,
            odds = (1 - probability) / probability, value = SV / 96)

participants <- distinct(responses, experiment, id)
stopifnot(
  nrow(participants) == 180, !anyDuplicated(participants$id),
  sum(participants$experiment == 1) == 91, sum(participants$experiment == 2) == 89,
  all(table(responses$id, responses$task)[, "2-Attribute"] == 10),
  all(table(responses$id, responses$task)[, "3-Attribute"] == 35),
  all(responses$delay > 0 | responses$probability < 1),
  all(responses$task == "3-Attribute" | responses$delay == 0 | responses$probability == 1)
)

# Group Mean Relative Subjective Values --------------------------------------

group_values <- responses |>
  group_by(experiment, task, delay, probability, odds) |>
  summarise(value = mean(value), .groups = "drop")

standard <- filter(group_values, task == "2-Attribute")
combined <- filter(group_values, task == "3-Attribute")
stopifnot(nrow(standard) == 20, nrow(combined) == 70)

# Individual Areas Under the Curve -------------------------------------------

scores <- responses |>
  filter(delay == 0 | probability == 1) |>
  mutate(condition = factor(task, c("2-Attribute", "3-Attribute"),
                            c("Standard", "Interleaved")),
         dimension = factor(if_else(delay == 0, "Probability", "Delay"),
                            c("Probability", "Delay")),
         x = if_else(delay == 0, odds, delay)) |>
  group_by(experiment, id, condition, dimension) |>
  summarise(AuC = AuC(x, value), .groups = "drop")

stopifnot(nrow(scores) == 720, all(scores$AuC > 0 & scores$AuC < 1))

# Delay–Probability Asymmetry ------------------------------------------------

asymmetry <- scores |>
  pivot_wider(names_from = dimension, values_from = AuC) |>
  transmute(experiment, id, condition, difference = Delay - Probability) |>
  pivot_wider(names_from = condition, values_from = difference) |>
  mutate(change = Interleaved - Standard)
