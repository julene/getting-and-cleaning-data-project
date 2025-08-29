
# Getting and Cleaning Data — Course Project

This repository contains my submission for the Coursera **Getting and Cleaning Data** project.

## Files

- `run_analysis.R` — Main script. Downloads the dataset, merges training and test sets, extracts mean and standard deviation features, applies descriptive activity names and tidy variable labels, and outputs the final tidy dataset.
- `CodeBook.md` — Explains the dataset, variables, and all transformations performed.
- `tidy_dataset.txt` — Final tidy dataset produced by `run_analysis.R` (one row per Subject–Activity with averages of each selected measurement).

## How to Run

1. Ensure you have R (≥ 4.0) and the **dplyr** package installed.
   ```r
   install.packages("dplyr")
   ```
2. Place `run_analysis.R` in your working directory and run:
   ```r
   source("run_analysis.R")
   tidy <- run_analysis()  # also writes 'tidy_dataset.txt'
   ```

The script will:
- Download the UCI HAR Dataset if it is not present.
- Merge the training and test sets.
- Extract variables that are exact means and standard deviations (those with `-mean()` or `-std()` in their original names).
- Use descriptive activity names.
- Clean variable names into tidy, descriptive labels.
- Create `tidy_dataset.txt` with the average of each selected variable for each Activity and each Subject (wide format).

## Reading the Output

```r
tidy <- read.table("tidy_dataset.txt", header = TRUE)
str(tidy)
```

## Notes

- Only features with exact `-mean()` and `-std()` are included; `meanFreq()` and angle-based variables are excluded per the project instructions.
- Variable naming conventions are detailed in `CodeBook.md`.
