
# run_analysis.R
# Coursera - Getting and Cleaning Data - Course Project
# Author: (your name)
# Date: (auto)
#
# This script downloads the UCI HAR Dataset, merges training & test sets,
# extracts mean & standard deviation features, uses descriptive activity names,
# labels variables with tidy, descriptive names, and produces a second tidy
# dataset with the average of each variable for each activity and each subject.
#
# Output: "tidy_dataset.txt" (wide tidy dataset: one row per subject-activity)
#
# How to run:
#   source("run_analysis.R")
#   # The function returns the tidy data.frame and writes tidy_dataset.txt
#   tidy <- run_analysis()
#
suppressPackageStartupMessages({
  if (!requireNamespace("dplyr", quietly = TRUE)) {
    stop("Package 'dplyr' is required. Please install it with install.packages('dplyr').")
  }
})

run_analysis <- function(data_dir = "data", output = "tidy_dataset.txt") {
  library(dplyr)

  #--------------------------------------------------------------------------
  # 1) Download and unzip the dataset if needed
  #--------------------------------------------------------------------------
  url <- "https://d396qusza40orc.cloudfront.net/getdata%2Fprojectfiles%2FUCI%20HAR%20Dataset.zip"
  if (!dir.exists(data_dir)) dir.create(data_dir, recursive = TRUE)
  zip_path <- file.path(data_dir, "UCI_HAR_Dataset.zip")
  unzipped_dir <- file.path(data_dir, "UCI HAR Dataset")

  if (!dir.exists(unzipped_dir)) {
    if (!file.exists(zip_path)) {
      message("Downloading dataset...")
      # Try a couple of methods for Windows/macOS/Linux compatibility
      dl_ok <- FALSE
      for (m in c("auto", "libcurl", "curl", "wget", "wininet")) {
        try({
          download.file(url, destfile = zip_path, mode = "wb", method = m, quiet = TRUE)
          if (file.exists(zip_path) && file.info(zip_path)$size > 0) { dl_ok <- TRUE; break }
        }, silent = TRUE)
      }
      if (!dl_ok) stop("Could not download dataset. Please download manually to: ", zip_path)
    }
    message("Unzipping dataset...")
    utils::unzip(zip_path, exdir = data_dir)
  }

  #--------------------------------------------------------------------------
  # 2) Read metadata: features and activity labels
  #--------------------------------------------------------------------------
  features <- read.table(file.path(unzipped_dir, "features.txt"), stringsAsFactors = FALSE)
  colnames(features) <- c("index", "feature")
  activities <- read.table(file.path(unzipped_dir, "activity_labels.txt"), stringsAsFactors = FALSE)
  colnames(activities) <- c("activity_id", "activity")

  #--------------------------------------------------------------------------
  # 3) Read training and test data
  #--------------------------------------------------------------------------
  read_split <- function(split = c("train", "test")) {
    split <- match.arg(split)
    x <- read.table(file.path(unzipped_dir, split, paste0("X_", split, ".txt")))
    y <- read.table(file.path(unzipped_dir, split, paste0("y_", split, ".txt")), col.names = "activity_id")
    subj <- read.table(file.path(unzipped_dir, split, paste0("subject_", split, ".txt")), col.names = "subject")
    colnames(x) <- features$feature
    cbind(subj, y, x)
  }

  train <- read_split("train")
  test  <- read_split("test")

  #--------------------------------------------------------------------------
  # 4) Merge training & test to create one data set
  #--------------------------------------------------------------------------
  merged <- rbind(train, test)

  #--------------------------------------------------------------------------
  # 5) Extract only the measurements on the mean and standard deviation
  #     We keep columns whose names include "-mean()" or "-std()" EXACTLY.
  #     (Excludes meanFreq(), angle(), etc.)
  #--------------------------------------------------------------------------
  wanted <- grepl("-(mean|std)\\(\\)", names(merged))
  keep_cols <- c(TRUE, TRUE, wanted)  # always keep subject & activity_id
  filtered <- merged[, keep_cols]

  #--------------------------------------------------------------------------
  # 6) Use descriptive activity names
  #--------------------------------------------------------------------------
  filtered <- filtered %>%
    left_join(activities, by = "activity_id") %>%
    select(subject, activity, everything(), -activity_id)

  #--------------------------------------------------------------------------
  # 7) Label the dataset with descriptive variable names
  #    Apply a series of cleanups to make syntactically valid, descriptive names.
  #--------------------------------------------------------------------------
  clean_names <- function(nms) {
    nms <- gsub("\\(\\)", "", nms)         # remove ()
    nms <- gsub("-", "", nms)              # remove dashes
    nms <- gsub("^t", "Time", nms)         # domain prefixes
    nms <- gsub("^f", "Frequency", nms)
    nms <- gsub("Acc", "Accelerometer", nms)
    nms <- gsub("Gyro", "Gyroscope", nms)
    nms <- gsub("Mag", "Magnitude", nms)
    nms <- gsub("BodyBody", "Body", nms)   # duplicate fix present in original data
    nms <- gsub("mean", "Mean", nms)
    nms <- gsub("std", "StdDev", nms)
    nms
  }
  names(filtered) <- c("subject", "activity", clean_names(names(filtered)[-(1:2)]))

  #--------------------------------------------------------------------------
  # 8) From the data set in step 7, create a second tidy data set with the
  #    average of each variable for each activity and each subject.
  #--------------------------------------------------------------------------
  tidy <- filtered %>%
    group_by(subject, activity) %>%
    summarise(across(everything(), mean), .groups = "drop") %>%
    arrange(subject, activity)

  # Save output
  utils::write.table(tidy, file = output, row.names = FALSE)

  message("Tidy dataset written to: ", normalizePath(output))
  invisible(tidy)
}

# If sourced non-interactively, run immediately so peer graders can just source() it.
if (sys.nframe() == 0L) {
  try(run_analysis(), silent = TRUE)
}
