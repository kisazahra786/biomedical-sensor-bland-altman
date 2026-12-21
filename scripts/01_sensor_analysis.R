# =============================================================
# Biomedical Sensor Accuracy and Agreement Analysis
# A Bland-Altman Approach
# -------------------------------------------------------------
# Author : Syeda Kisa Zahra
# Date   : 2026-12-21
# Purpose: Compare a simulated biomedical sensor against a
#          reference device using error metrics and
#          Bland-Altman analysis.
# =============================================================

# ---- 0. Setup -------------------------------------------------
library(tidyverse)

set.seed(123)   # makes the simulated data reproducible

dir.create("data",    showWarnings = FALSE)
dir.create("results", showWarnings = FALSE)
dir.create("figures", showWarnings = FALSE)
dir.create("report",  showWarnings = FALSE)

# ---- 1. Generate simulated dataset ----------------------------
n <- 200   # number of paired measurements

sensor_data <- tibble(
  measurement_id = 1:n,
  # Reference device (ECG): true heart rate between 55 and 140 bpm
  reference_hr = round(runif(n, min = 55, max = 140), 1)
) %>%
  mutate(
    # Sensor = reference + systematic bias (+2 bpm) + random noise (SD = 4 bpm)
    sensor_hr = round(reference_hr + 2 + rnorm(n, mean = 0, sd = 4), 1)
  )

# ---- 2. Save dataset as CSV -----------------------------------
write_csv(sensor_data, "data/sensor_data.csv")

# ---- 3. Explore and inspect the data --------------------------
glimpse(sensor_data)
summary(sensor_data)
colSums(is.na(sensor_data))

# ---- 4. Calculate measurement errors --------------------------
sensor_data <- sensor_data %>%
  mutate(
    error     = sensor_hr - reference_hr,
    abs_error = abs(error),
    sq_error  = error^2
  )

# ---- 5. Bias, MAE, RMSE, SD -----------------------------------
error_metrics <- sensor_data %>%
  summarise(
    n    = n(),
    bias = mean(error),
    MAE  = mean(abs_error),
    RMSE = sqrt(mean(sq_error)),
    SD   = sd(error)
  ) %>%
  mutate(across(where(is.numeric), ~ round(.x, 2)))

# ---- 6. Scatter plot: sensor vs reference ---------------------
r_value <- round(cor(sensor_data$reference_hr, sensor_data$sensor_hr), 3)

scatter_plot <- ggplot(sensor_data, aes(x = reference_hr, y = sensor_hr)) +
  geom_point(alpha = 0.6, colour = "steelblue", size = 2) +
  geom_abline(intercept = 0, slope = 1, linetype = "dashed", colour = "red") +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE, colour = "darkgreen") +
  coord_equal() +
  labs(
    title    = "Sensor vs Reference Heart Rate",
    subtitle = paste("Pearson r =", r_value, "| Red dashed = line of equality"),
    x        = "Reference (ECG) heart rate (bpm)",
    y        = "Sensor heart rate (bpm)"
  ) +
  theme_minimal(base_size = 13)

ggsave("figures/scatter_sensor_vs_reference.png",
       plot = scatter_plot, width = 7, height = 6, dpi = 300)

# ---- 7. Bland-Altman analysis ---------------------------------
ba_data <- sensor_data %>%
  mutate(
    mean_hr = (sensor_hr + reference_hr) / 2,
    diff_hr = sensor_hr - reference_hr
  )

n_ba      <- nrow(ba_data)
ba_bias   <- mean(ba_data$diff_hr)
ba_sd     <- sd(ba_data$diff_hr)
loa_upper <- ba_bias + 1.96 * ba_sd
loa_lower <- ba_bias - 1.96 * ba_sd

# 95% confidence intervals
t_crit  <- qt(0.975, df = n_ba - 1)
se_bias <- ba_sd / sqrt(n_ba)
se_loa  <- sqrt(3 * ba_sd^2 / n_ba)

ba_results <- tibble(
  measure  = c("Bias", "Upper limit of agreement", "Lower limit of agreement"),
  estimate = c(ba_bias, loa_upper, loa_lower),
  ci_lower = estimate - t_crit * c(se_bias, se_loa, se_loa),
  ci_upper = estimate + t_crit * c(se_bias, se_loa, se_loa)
) %>%
  mutate(across(where(is.numeric), ~ round(.x, 2)))

pct_inside <- mean(ba_data$diff_hr >= loa_lower & ba_data$diff_hr <= loa_upper) * 100

# Proportional bias check
prop_bias_model <- lm(diff_hr ~ mean_hr, data = ba_data)
prop_bias_table <- as.data.frame(summary(prop_bias_model)$coefficients) %>%
  rownames_to_column("term")

# ---- 7b. Bland-Altman plot ------------------------------------
x_right <- max(ba_data$mean_hr)

ba_plot <- ggplot(ba_data, aes(x = mean_hr, y = diff_hr)) +
  geom_hline(yintercept = 0, colour = "grey60") +
  geom_point(alpha = 0.6, colour = "steelblue", size = 2) +
  geom_hline(yintercept = ba_bias,   colour = "blue", linewidth = 0.8) +
  geom_hline(yintercept = loa_upper, colour = "red", linetype = "dashed", linewidth = 0.8) +
  geom_hline(yintercept = loa_lower, colour = "red", linetype = "dashed", linewidth = 0.8) +
  annotate("text", x = x_right, y = loa_upper, hjust = 1, vjust = -0.6,
           label = paste0("Upper LoA = ", round(loa_upper, 2))) +
  annotate("text", x = x_right, y = ba_bias, hjust = 1, vjust = -0.6,
           label = paste0("Bias = ", round(ba_bias, 2))) +
  annotate("text", x = x_right, y = loa_lower, hjust = 1, vjust = 1.6,
           label = paste0("Lower LoA = ", round(loa_lower, 2))) +
  labs(
    title    = "Bland-Altman Plot: Sensor vs Reference Heart Rate",
    subtitle = "Limits of agreement = bias +/- 1.96 x SD of differences",
    x        = "Mean of sensor and reference (bpm)",
    y        = "Difference: sensor - reference (bpm)"
  ) +
  theme_minimal(base_size = 13)

ggsave("figures/bland_altman_plot.png",
       plot = ba_plot, width = 8, height = 6, dpi = 300)

# ---- 8. Error histogram ---------------------------------------
err_mean <- mean(sensor_data$error)
err_sd   <- sd(sensor_data$error)

hist_plot <- ggplot(sensor_data, aes(x = error)) +
  geom_histogram(aes(y = after_stat(density)), binwidth = 1,
                 fill = "steelblue", colour = "white", alpha = 0.8) +
  stat_function(fun = dnorm, args = list(mean = err_mean, sd = err_sd),
                colour = "red", linewidth = 1) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey30") +
  geom_vline(xintercept = err_mean, colour = "blue", linewidth = 0.8) +
  labs(
    title    = "Distribution of Measurement Errors",
    subtitle = paste0("Blue line = mean error (bias = ", round(err_mean, 2),
                      " bpm); red curve = normal distribution; dashed = zero error"),
    x        = "Error: sensor - reference (bpm)",
    y        = "Density"
  ) +
  theme_minimal(base_size = 13)

ggsave("figures/error_histogram.png",
       plot = hist_plot, width = 7, height = 5, dpi = 300)

# ---- 9. Save results ------------------------------------------
write_csv(error_metrics,    "results/error_metrics.csv")
write_csv(ba_results,       "results/bland_altman_results.csv")
write_csv(ba_data,          "results/sensor_data_with_errors.csv")
write_csv(prop_bias_table,  "results/proportional_bias.csv")
write_csv(tibble(pearson_r = r_value, pct_within_loa = round(pct_inside, 1)),
          "results/extra_summary.csv")
writeLines(capture.output(sessionInfo()), "results/session_info.txt")

# ---- 10. Print key results ------------------------------------
print(error_metrics)
print(ba_results)
cat("Pearson r:", r_value, "\n")
cat("Percent within limits of agreement:", round(pct_inside, 1), "%\n")
print(prop_bias_table)

