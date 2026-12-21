# Biomedical Sensor Accuracy and Agreement Analysis: A Bland-Altman Approach

An R project that evaluates how well a simulated wearable heart-rate sensor agrees with a reference ECG, using error metrics and Bland-Altman analysis.

> **Note:** The dataset is simulated. This project demonstrates an analysis workflow and does not describe a real device.

## Overview
A high correlation between two devices does not prove they agree. This project quantifies the agreement between a sensor and a reference device using bias, MAE, RMSE, standard deviation and Bland-Altman limits of agreement, and presents the results with clear figures and a short research report.

## Objectives
- Simulate a paired biomedical sensor dataset (sensor vs reference)
- Calculate measurement errors, bias, MAE, RMSE and standard deviation
- Perform Bland-Altman analysis with 95% limits of agreement and confidence intervals
- Check for proportional bias
- Create a scatter plot, a Bland-Altman plot and an error histogram
- Interpret the results and discuss limitations

## Project structure

    biomedical-sensor-bland-altman/
    |-- data/        simulated dataset (sensor_data.csv)
    |-- scripts/     R analysis script (01_sensor_analysis.R)
    |-- results/     statistical results (CSV) and session info
    |-- figures/     saved plots (PNG)
    |-- report/      short research report (research_report.md)
    |-- README.md
    |-- biomedical-sensor-bland-altman.Rproj

## Methods
- **Data:** 200 paired heart-rate measurements (55-140 bpm). Sensor = reference + 2 bpm bias + random noise (SD 4 bpm). Random seed = 123.
- **Error metrics:** error = sensor - reference; bias, MAE, RMSE and SD of errors.
- **Bland-Altman analysis:** limits of agreement = bias +/- 1.96 x SD of differences, with 95% confidence intervals.
- **Proportional bias check:** linear regression of differences on pair means.

## Key results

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
| Proportional bias | none detected (slope 0.007, p = 0.558) |

**Interpretation:** the sensor reads about 2 bpm higher than the reference on average, and most readings fall between about 6 bpm below and 10 bpm above it. The error does not change with heart rate.

## Figures

### Sensor vs reference
![Scatter plot](figures/scatter_sensor_vs_reference.png)

### Bland-Altman plot
![Bland-Altman plot](figures/bland_altman_plot.png)

### Distribution of measurement errors
![Error histogram](figures/error_histogram.png)

## How to run
1. Clone or download this repository.
2. Open `biomedical-sensor-bland-altman.Rproj` in RStudio.
3. Install the required package once: `install.packages("tidyverse")`
4. Open `scripts/01_sensor_analysis.R` and run the whole script (Ctrl+Shift+Enter).

The script regenerates the dataset, all results tables and all figures.

## Requirements
- R 4.x
- tidyverse (ggplot2, dplyr, readr)

## Limitations
- Data are simulated, so real-world effects (motion artefacts, skin tone, signal drift) are not modelled.
- Bias and noise were constant by design; real sensors often show error that depends on heart rate.
- Measurements are treated as independent; real studies need repeated-measures methods.
- The +/- 10 bpm acceptability threshold used in the report is an illustrative assumption.

## Reference
Bland JM, Altman DG. Statistical methods for assessing agreement between two methods of clinical measurement. *The Lancet*. 1986;327(8476):307-310.

## Author
Syeda Kisa Zahra

