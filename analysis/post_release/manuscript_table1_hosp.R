# manuscript_table1.R - a script to generate Table 1 for the manuscript, which summarizes the characteristics of the study population across different cohorts (prevax, vax, unvax).

# Load data --------------------------------------------------------------------
print("Load data")

df <- readr::read_csv(path_table1_hosp, show_col_types = FALSE)

# Clean column names: remove brackets
colnames(df) <- gsub(" \\[.*?\\]", "", colnames(df))

# Define ID columns
id_vars <- c("Characteristic", "Subcharacteristic")

# Combine N and % columns ------------------------------------------------------
combine_n_pct <- function(df, hosp_status) {
  for (group in c("prevax", "vax", "unvax")) {
    n_col <- paste0("N ", hosp_status, "_", group)
    pct_col <- paste0("% ", hosp_status, "_", group)
    combined_col <- paste0("N (%)_", group, " ", hosp_status)

    if (all(c(n_col, pct_col) %in% names(df))) {
      df[[combined_col]] <- ifelse(
        tolower(df$Subcharacteristic) %in% c("median (iqr)"),
        df[[n_col]], # show only N
        paste0(df[[n_col]], " (", df[[pct_col]], "%)") # combine N and (%)
      )
    }
  }

  # Drop original N and (%) columns
  df <- df[,
    !names(df) %in%
      c(
        paste0("N ", hosp_status, "_", c("prevax", "vax", "unvax")),
        paste0("% ", hosp_status, "_", c("prevax", "vax", "unvax"))
      )
  ]
  return(df)
}

df <- combine_n_pct(df, "(COVID-19 Non-hospitalised)")
df <- combine_n_pct(df, "(COVID-19 Hospitalised)")


# Reorder columns to match: N (%), Diagnoses per cohort ------------------------
reorder_cols <- function(df) {
  df[, c(
    "Characteristic",
    "Subcharacteristic",
    "N_prevax",
    "N (%)_prevax (COVID-19 Hospitalised)",
    "N (%)_prevax (COVID-19 Non-hospitalised)",
    "N_vax",
    "N (%)_vax (COVID-19 Hospitalised)",
    "N (%)_vax (COVID-19 Non-hospitalised)",
    "N_unvax",
    "N (%)_unvax (COVID-19 Hospitalised)",
    "N (%)_unvax (COVID-19 Non-hospitalised)"
  )]
}

df <- reorder_cols(df)

# Save output ------------------------------------------------------------------
print("Save tables")

readr::write_csv(
  df,
  paste0(output_folder, "/table1_hospitalised.csv"),
  na = "-"
)
