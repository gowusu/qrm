# afro_prep.R
# Shared data-loading and cleaning for every Afrobarometer-based chapter of
# "Quantitative Research Methods: A Practical Guide with R and SPSS".
# Sourced by reproduce_chapter6.R, 7, 8, 10, 11, 12, 13 so that every chapter
# uses identical cleaned variables (master brief, standing rule 3).
#
# Missing-data codes in Afrobarometer Round 9 Ghana: 8 = Refused,
# 9 = Don't know / Haven't heard enough, -1 = Missing. All recoded to NA.

suppressMessages(library(haven))

# Path to the data file. Override AFRO_SAV before sourcing to relocate.
if (!exists("AFRO_SAV")) {
  AFRO_SAV <- file.path(getwd(), "afrobarometer_gha_r9_2023.sav")
}

afro_raw <- read_sav(AFRO_SAV)

# Strip Afrobarometer missing-data codes (8, 9, -1) to NA, returning numeric.
clean_afro <- function(x, codes = c(8, 9, -1)) {
  v <- as.numeric(x)
  v[v %in% codes] <- NA
  v
}

lpi_items   <- c("Q6A", "Q6B", "Q6C", "Q6D", "Q6E")
trust_items <- c("Q37A","Q37B","Q37C","Q37D","Q37D1_GHA","Q37E","Q37F","Q37G",
                 "Q37H","Q37I","Q37J","Q37K","Q37L_GHA","Q37M_GHA","Q37N_GHA",
                 "Q37O_GHA","Q37P_GHA")

afro <- data.frame(
  REGION  = as.numeric(afro_raw$REGION),
  URBRUR  = as.numeric(afro_raw$URBRUR),
  Q3      = clean_afro(afro_raw$Q3),
  Q4B     = clean_afro(afro_raw$Q4B),
  Q1      = clean_afro(afro_raw$Q1),
  Q97     = clean_afro(afro_raw$Q97),
  Q101    = as.numeric(afro_raw$Q101)
)
for (v in lpi_items)   afro[[v]] <- clean_afro(afro_raw[[v]])
for (v in trust_items) afro[[v]] <- clean_afro(afro_raw[[v]])

# Lived Poverty Index: mean of the five cleaned Q6 items (Afrobarometer's own
# additive-mean construction; Mattes 2008). rowMeans over complete rows.
afro$LPI <- rowMeans(afro[, lpi_items], na.rm = FALSE)

# Region labels (codes 260-275) for readable output.
region_labels <- c("260"="Western","261"="Western North","262"="Central",
  "263"="Greater Accra","264"="Volta","265"="Oti","266"="Eastern",
  "267"="Ashanti","268"="Ahafo","269"="Bono","270"="Bono East",
  "271"="Northern","272"="Savannah","273"="North East","274"="Upper East",
  "275"="Upper West")
afro$REGION_lab <- factor(region_labels[as.character(afro$REGION)],
                          levels = unname(region_labels))
