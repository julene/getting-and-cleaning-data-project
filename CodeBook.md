
# CodeBook

This code book describes the data, variables, and transformations applied by `run_analysis.R` for the Coursera *Getting and Cleaning Data* project.

## Source Data

**UCI Human Activity Recognition Using Smartphones Dataset (Version 1.0)**  
Collected from the accelerometers and gyroscopes of the Samsung Galaxy S smartphone.  
Original dataset includes 30 subjects (volunteers) performing 6 activities: WALKING, WALKING_UPSTAIRS, WALKING_DOWNSTAIRS, SITTING, STANDING, LAYING.

Files used:
- `features.txt`: List of all measurement features.
- `activity_labels.txt`: Mapping from numeric activity IDs to activity names.
- Training split: `X_train.txt`, `y_train.txt`, `subject_train.txt`
- Test split: `X_test.txt`, `y_test.txt`, `subject_test.txt`

## Transformations (Summary)

1. **Merge** training and test sets (`rbind`), with columns: `subject`, `activity_id`, and all 561 features.
2. **Select features** that represent **means and standard deviations**, keeping only columns whose original names contain **`-mean()` or `-std()`** (exact match). This excludes `meanFreq()` and angle-based variables.
3. **Join activity labels** to replace `activity_id` with the descriptive factor `activity`.
4. **Clean variable names** to be tidy and descriptive:
   - Remove parentheses `()` and hyphens `-`.
   - Expand prefixes: `t` → `Time`, `f` → `Frequency`.
   - Expand components: `Acc` → `Accelerometer`, `Gyro` → `Gyroscope`, `Mag` → `Magnitude`.
   - Fix duplication: `BodyBody` → `Body`.
   - Standardize function names: `mean` → `Mean`, `std` → `StdDev`.
5. **Create tidy dataset** by computing the **average (mean)** of each selected variable for each combination of **subject** and **activity**. The result is a **wide** tidy dataset with one row per Subject–Activity pair.

## Output

- **File:** `tidy_dataset.txt` (tabular text; header; no row names)
- **Observations:** 180 rows (30 subjects × 6 activities)
- **Variables:** 68 columns → `subject`, `activity`, and **66** averaged measurement variables.

## Variables

- **subject** *(integer)*: Identifier of the volunteer (1–30).
- **activity** *(factor/character)*: Activity performed; one of:
  - `WALKING`
  - `WALKING_UPSTAIRS`
  - `WALKING_DOWNSTAIRS`
  - `SITTING`
  - `STANDING`
  - `LAYING`

### Measurement Variables (Averaged)

All remaining variables are the **average per Subject–Activity** of the original signals’ mean or standard deviation measurements. The cleaned naming convention is:

```
<Domain><Signal><Component><Stat>
```

Where:
- **Domain**: `Time` or `Frequency` (from original `t*` or `f*`).
- **Signal**: `BodyAccelerometer`, `GravityAccelerometer`, `BodyGyroscope`, `BodyAccelerometerJerk`, `BodyGyroscopeJerk`, with optional `Magnitude` for magnitude signals.
- **Component**: Optional axis `X`, `Y`, `Z` for 3‑axis signals (omitted for magnitude variables).
- **Stat**: `Mean` or `StdDev`.

**Examples:**
- `TimeBodyAccelerometerMeanX`
- `TimeBodyAccelerometerStdDevY`
- `TimeGravityAccelerometerMeanZ`
- `TimeBodyAccelerometerJerkStdDevX`
- `TimeBodyGyroscopeMeanY`
- `TimeBodyGyroscopeStdDevZ`
- `TimeBodyAccelerometerMagnitudeMean`
- `FrequencyBodyAccelerometerMeanX`
- `FrequencyBodyAccelerometerStdDevY`
- `FrequencyBodyAccelerometerJerkMagnitudeStdDev`
- `FrequencyBodyGyroscopeMagnitudeMean`
- `FrequencyBodyGyroscopeJerkMagnitudeStdDev`

> Note: The exact list of 66 measurement variables corresponds to all original features containing `-mean()` or `-std()` after the above cleaning rules. You can reproduce the full set by running the script and inspecting `names(tidy)[-(1:2)]`.

## Tidy Data Principles

- Each variable has its own column.
- Each observation (Subject–Activity pair) is a single row.
- Each type of observational unit (Subject–Activity summary) forms a single table.

## Reproducibility

- Script: `run_analysis.R`
- Dependencies: R (≥ 4.0), package `dplyr`.
- The script handles downloading and unzipping the dataset if not already present.
- Output is deterministic given the same input dataset version (UCI HAR v1.0).
