# Area Under the Curve -------------------------------------------------------

AuC <- function(x, value) {
  i <- order(x)
  x <- x[i] / max(x)
  y <- value[i]
  sum(diff(x) * (y[-1] + y[-length(y)]) / 2)
}

# Multilevel Beta Regression -------------------------------------------------

AuC_tests <- function(data) {
  contrast <- function(formula, subset) {
    fit <- glmmTMB(formula, data = subset, family = beta_family())
    stopifnot(fit$fit$convergence == 0, fit$sdr$pdHess)
    summary(fit)$coefficients$cond[2, ]
  }

  rbind(
    "Delay - probability, standard" =
      contrast(AuC ~ dimension + (1 | id), filter(data, condition == "Standard")),
    "Delay - probability, interleaved" =
      contrast(AuC ~ dimension + (1 | id), filter(data, condition == "Interleaved")),
    "Interleaved - standard, delay" =
      contrast(AuC ~ condition + (1 | id), filter(data, dimension == "Delay")),
    "Interleaved - standard, probability" =
      contrast(AuC ~ condition + (1 | id), filter(data, dimension == "Probability"))
  )
}

# Discounting Functions ------------------------------------------------------

hyperboloid <- function(x, rate, s) 1 / (1 + rate * x)^s
rachlin <- function(x, rate, s) 1 / (1 + rate * x^s)
killeen_delay <- function(delay, lambda, beta) exp(-lambda * delay^beta)
killeen_probability <- function(p, kappa, gamma) 96^(exp(-kappa * (-log(p))^gamma) - 1)

fit_control <- nls.lm.control(maxiter = 1024, maxfev = 5000)

# Two-Attribute Discounting Models -------------------------------------------

two_attribute <- function(data) {
  delayed <- filter(data, probability == 1)
  probabilistic <- filter(data, delay == 0)

  delay_fits <- list(
    Myerson_Green = nlsLM(value ~ hyperboloid(delay, k, s_d), data = delayed,
                          start = list(k = 1, s_d = 1), control = fit_control),
    Rachlin = nlsLM(value ~ rachlin(delay, k, s_d), data = delayed,
                    start = list(k = 1, s_d = 1), control = fit_control),
    Killeen = nlsLM(value ~ killeen_delay(delay, lambda, beta), data = delayed,
                    start = list(lambda = 0.1, beta = 0.4), control = fit_control)
  )

  probability_fits <- list(
    Green_et_al = nlsLM(value ~ hyperboloid(odds, h, s_p), data = probabilistic,
                        start = list(h = 1, s_p = 1), control = fit_control),
    Rachlin = nlsLM(value ~ rachlin(odds, h, s_p), data = probabilistic,
                    start = list(h = 1, s_p = 1), control = fit_control),
    Killeen = nlsLM(value ~ killeen_probability(probability, kappa, gamma),
                    data = probabilistic, start = list(kappa = 0.5, gamma = 0.4),
                    control = fit_control)
  )

  list(delay = delay_fits, probability = probability_fits)
}

# Three-Attribute Discounting Models -----------------------------------------

three_attribute <- function(data) {
  list(
    Bialaszek = nlsLM(value ~ rachlin(delay, k, s_d) * rachlin(odds, h, s_p),
                      data = data, start = list(k = 0, s_d = 1, h = 2, s_p = 1),
                      control = fit_control),
    Killeen = nlsLM(value ~ killeen_delay(delay, lambda, beta) *
                      killeen_probability(probability, kappa, gamma),
                    data = data, start = list(lambda = 0.5, beta = 0.5, kappa = 0.5, gamma = 0.4),
                    control = fit_control),
    Vanderveldt = nlsLM(value ~ hyperboloid(delay, k, s_d) * hyperboloid(odds, h, s_p),
                        data = data, start = list(k = 1, s_d = 1, h = 1, s_p = 1),
                        control = fit_control)
  )
}

# Model Summaries ------------------------------------------------------------

model_summary <- function(fits) {
  bind_rows(lapply(fits, function(fit) {
    stopifnot(fit$convInfo$isConv)
    value <- fitted(fit) + residuals(fit)
    data.frame(parameter = names(coef(fit)), estimate = unname(coef(fit)),
               R2 = 1 - var(residuals(fit)) / var(value))
  }), .id = "model")
}

model_correlations <- function(fits, data) {
  cor(cbind(sapply(fits, predict, newdata = data), Observed = data$value))
}

# Observed and Predicted AuCs ------------------------------------------------

compare_AuCs <- function(data, fits) {
  delay_AuC <- data |>
    group_by(probability, odds) |>
    summarise(observed = AuC(delay, value), .groups = "drop") |>
    arrange(desc(probability))
  probability_AuC <- data |>
    group_by(delay) |>
    summarise(observed = AuC(odds, value), .groups = "drop")

  # Predictions from the two-attribute models
  delay_fits <- list(Bialaszek = fits$delay$Rachlin, Killeen = fits$delay$Killeen,
                     Vanderveldt = fits$delay$Myerson_Green)
  probability_fits <- list(Bialaszek = fits$probability$Rachlin,
                           Killeen = fits$probability$Killeen,
                           Vanderveldt = fits$probability$Green_et_al)

  D <- max(data$delay)
  O <- max(data$odds)
  for (model in names(delay_fits)) {
    delay_curve <- function(d) predict(delay_fits[[model]], data.frame(delay = d))
    probability_curve <- function(o) {
      predict(probability_fits[[model]], data.frame(odds = o, probability = 1 / (1 + o)))
    }
    delay_AuC[[model]] <- integrate(delay_curve, 0, D, rel.tol = 1e-9)$value / D *
      probability_curve(delay_AuC$odds)
    probability_AuC[[model]] <- integrate(probability_curve, 0, O, rel.tol = 1e-9)$value / O *
      delay_curve(probability_AuC$delay)
  }

  tables <- list(delay = select(delay_AuC, -odds), probability = probability_AuC)
  lapply(tables, function(x) {
    mutate(x, predicted = (Bialaszek + Killeen + Vanderveldt) / 3,
           difference = observed - predicted)
  })
}
