# Biomedical Sensor Accuracy and Agreement Analysis: A Bland-Altman Approach

**Author:** Syeda Kisa Zahra
**Date:** 21 December 2026

## Abstract
This project evaluates the agreement between a simulated wearable heart-rate sensor and a reference ECG using error metrics and Bland-Altman analysis in R. A dataset of 200 paired measurements (55-140 bpm) was simulated with a built-in bias of +2 bpm and random noise of SD 4 bpm. The sensor showed a mean bias of 2.03 bpm (95% CI 1.49 to 2.56), a mean absolute error (MAE) of 3.33 bpm and a root mean square error (RMSE) of 4.34 bpm. The 95% limits of agreement were -5.52 to +9.58 bpm, and 94.5% of measurements fell within them. The analysis recovered the simulated error structure, which shows the workflow is correct. Because the data are simulated, the results demonstrate a method and do not describe a real device.

## 1. Introduction
Wearable sensors are widely used to monitor heart rate, but a high correlation with a reference device does not show that the two devices agree. Bland and Altman proposed comparing paired measurements through their differences, summarised as a bias and limits of agreement. This project applies that approach to simulated data to build a reproducible, end-to-end analysis workflow.

## 2. Methods
**Data.** 200 paired measurements were simulated in R (seed = 123). Reference (ECG) heart rate was drawn from a uniform distribution between 55 and 140 bpm. Sensor heart rate was the reference value plus a systematic bias of +2 bpm plus normally distributed noise (mean 0, SD 4 bpm), rounded to 0.1 bpm.

**Error metrics.** For each pair, error = sensor - reference. Bias (mean error), MAE, RMSE and the SD of errors were calculated.

**Bland-Altman analysis.** For each pair, the mean of the two devices and their difference were computed. Limits of agreement were defined as bias +/- 1.96 x SD of the differences. 95% confidence intervals for the bias and each limit were calculated using the t distribution. Proportional bias was checked by regressing the differences on the pair means.

**Software.** R 4.5 with the tidyverse (ggplot2, dplyr, readr).

## 3. Results

| Metric | Value |
|---|---|
| Number of pairs | 200 |
| Pearson correlation (r) | 0.986 |
| Bias | 2.03 bpm (95% CI 1.49 to 2.56) |
| MAE | 3.33 bpm |
| RMSE | 4.34 bpm |
| SD of errors | 3.85 bpm |
| Upper limit of agreement | 9.58 bpm (95% CI 8.65 to 10.51) |
| Lower limit of agreement | -5.52 bpm (95% CI -6.45 to -4.59) |
| Measurements within limits | 94.5% |

The sensor tracked the reference closely, sitting slightly above the line of equality (Figure 1). The Bland-Altman plot (Figure 2) shows an even scatter around the bias with no visible trend. The regression of differences on means gave a slope of 0.007 bpm per bpm (p = 0.558), so there was no evidence of proportional bias. The error distribution was approximately normal and centred slightly above zero (Figure 3).

![Figure 1. Sensor vs reference heart rate](../figures/scatter_sensor_vs_reference.png)

![Figure 2. Bland-Altman plot](../figures/bland_altman_plot.png)

![Figure 3. Distribution of measurement errors](../figures/error_histogram.png)

## 4. Discussion
The sensor reads about 2 bpm higher than the ECG on average, and individual readings are expected to fall between about 6 bpm below and 10 bpm above the reference. These values match the simulation settings (bias +2, SD 4), which confirms that the analysis code works as intended. Whether this level of agreement is acceptable depends on the intended use. If the acceptable difference is assumed to be +/- 10 bpm (an assumption made for this project, not an official standard), the limits of agreement lie inside it and the sensor would be suitable for casual fitness tracking. For tighter clinical needs, such as +/- 5 bpm, it would not.

## 5. Limitations
1. The data are simulated, so real-world effects such as motion artefacts, skin contact, skin tone and signal drift are absent.
2. The simulation used constant bias and constant noise. Real devices often show error that changes with heart rate.
3. Each measurement was treated as independent. Real studies take repeated measurements per person and need repeated-measures methods.
4. Only one device, one heart-rate range and no activity conditions were considered.
5. The limits of agreement are uncertain by about +/- 1 bpm at n = 200.
6. The limits assume approximately normal errors, which held here by design.
7. The +/- 10 bpm acceptability threshold is an illustrative assumption.

## 6. Conclusion
Bland-Altman analysis, supported by bias, MAE, RMSE and SD, gave a clear and reproducible picture of sensor agreement. The workflow recovered the known simulated error structure and can be applied to real paired-measurement data in future work.

## 7. Reproducibility
All code is in `scripts/01_sensor_analysis.R`. Data are in `data/`, tables in `results/` and figures in `figures/`. Running the script from top to bottom regenerates every result.

## Reference
Bland JM, Altman DG. Statistical methods for assessing agreement between two methods of clinical measurement. *The Lancet*. 1986;327(8476):307-310.

