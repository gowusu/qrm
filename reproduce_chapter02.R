# reproduce_chapter02.R
# Regenerates every number and figure reported in Chapter 2 of
# "Quantitative Research Methods: A Practical Guide with R and SPSS".
#
# Run from the book working folder:
#   Rscript reproduce_chapter02.R
#
# It sources the shared cleaning script (afro_prep.R), which builds the
# cleaned `afro` data.frame (LPI, REGION_lab, cleaned Q vars; missing codes
# 8/9/-1 -> NA). Figures are written to figures/ch02/*.png.
#
# Data: Afrobarometer Round 9 Ghana (fieldwork 4-20 April 2022; CDD-Ghana).
# Boundaries: GADM 4.1 Ghana level-1 (gis/gadm41_GHA_1.json).

suppressMessages({
  library(haven)
  library(sf)
  library(ggplot2)
})

## ---- 0. Load and clean --------------------------------------------------
# Point afro_prep.R at the .sav via AFRO_SAV, then source it.
BOOK_DIR <- getwd()
if (!exists("AFRO_SAV"))
  AFRO_SAV <- file.path(BOOK_DIR, "afrobarometer_gha_r9_2023.sav")
source(file.path(BOOK_DIR, "afro_prep.R"))

fig_dir <- file.path(BOOK_DIR, "figures", "ch02")
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

cat("Released records n =", nrow(afro), "\n\n")

## ---- 1. Levels of measurement ------------------------------------------
# Nominal: REGION (labelled factor). Ordinal: Q37A (trust president, 0-3).
# Ratio:   Q1 (age in completed years).
cat("== Levels of measurement ==\n")
cat("class(REGION_lab):", class(afro$REGION_lab), "\n")
cat("class(Q37A):", class(afro$Q37A),
    " (values:", paste(sort(unique(na.omit(afro$Q37A))), collapse = ","), ")\n")
cat("class(Q1 age):", class(afro$Q1), "\n")
cat("Age summary:\n"); print(summary(afro$Q1))
cat("\n")

## ---- 2. Frequency table of REGION --------------------------------------
cat("== Frequency table: REGION ==\n")
region_tab <- table(afro$REGION_lab)
region_df  <- data.frame(
  Region  = names(region_tab),
  n       = as.integer(region_tab),
  Percent = round(100 * as.integer(region_tab) / sum(region_tab), 1)
)
print(region_df, row.names = FALSE)
cat("Total:", sum(region_df$n), "\n\n")

# Frequency table of an ordinal item, Q37A (trust in the president).
cat("== Frequency table: Q37A (trust president, 0-3) ==\n")
q37a_tab <- table(afro$Q37A)
print(data.frame(
  Trust   = c("0 Not at all", "1 Just a little", "2 Somewhat", "3 A lot")[
              match(names(q37a_tab), c("0","1","2","3"))],
  n       = as.integer(q37a_tab),
  Percent = round(100 * as.integer(q37a_tab) / sum(q37a_tab), 1)),
  row.names = FALSE)
cat("Valid responses:", sum(q37a_tab),
    " Missing (NA):", sum(is.na(afro$Q37A)), "\n\n")

## ---- 3. Distribution of the Lived Poverty Index ------------------------
cat("== LPI descriptive statistics ==\n")
lpi <- afro$LPI
n_lpi   <- sum(!is.na(lpi))
mean_lpi<- mean(lpi, na.rm = TRUE)
sd_lpi  <- sd(lpi, na.rm = TRUE)
med_lpi <- median(lpi, na.rm = TRUE)
# Sample skewness (type used by psych::skew / e1071 type 2 is close; here the
# simple moment estimator, reported to 2 dp).
skew_lpi <- {
  x <- lpi[!is.na(lpi)]; m <- mean(x)
  mean((x - m)^3) / (mean((x - m)^2))^(3/2)
}
cat(sprintf("n = %d | mean = %.4f | sd = %.4f | median = %.2f | min = %.0f | max = %.0f | skew = %+.2f\n\n",
            n_lpi, mean_lpi, sd_lpi, med_lpi,
            min(lpi, na.rm = TRUE), max(lpi, na.rm = TRUE), skew_lpi))

# Figure 2.1 - histogram of LPI
# Greyscale-safe: mid-grey bars; mean/median distinguished by line TYPE
# (solid vs dashed) so the figure reads in both colour and black-and-white.
p_hist <- ggplot(data.frame(LPI = lpi[!is.na(lpi)]), aes(LPI)) +
  geom_histogram(binwidth = 0.2, boundary = 0,
                 fill = "grey70", colour = "white") +
  geom_vline(xintercept = mean_lpi, colour = "black", linewidth = 0.9) +
  geom_vline(xintercept = med_lpi, colour = "black",
             linewidth = 0.9, linetype = "dashed") +
  labs(x = "Lived Poverty Index (0 = never went without, 4 = always went without)",
       y = "Number of respondents") +   # no on-image title: the Word caption carries the number
  theme_minimal(base_size = 12)
ggsave(file.path(fig_dir, "fig_2_1_hist_lpi.png"), p_hist,
       width = 8, height = 5, dpi = 120)

# Figure 2.2 - bar chart of REGION
p_bar <- ggplot(region_df, aes(x = reorder(Region, n), y = n)) +
  geom_col(fill = "grey40") +   # single-series bars: mid-grey reads in B&W
  geom_text(aes(label = n), hjust = -0.15, size = 3) +
  coord_flip() +
  labs(x = NULL, y = "Number of respondents") +
  theme_minimal(base_size = 12) + expand_limits(y = max(region_df$n) * 1.08)
ggsave(file.path(fig_dir, "fig_2_2_bar_region.png"), p_bar,
       width = 8, height = 6, dpi = 120)

# Figure 2.3 - boxplot of LPI by urban/rural
box_df <- data.frame(LPI = lpi,
                     Location = factor(afro$URBRUR, levels = c(1, 2),
                                       labels = c("Urban", "Rural")))
box_df <- box_df[!is.na(box_df$LPI) & !is.na(box_df$Location), ]
p_box <- ggplot(box_df, aes(Location, LPI, fill = Location)) +
  geom_boxplot(width = 0.5, show.legend = FALSE) +
  # Greyscale-safe: two clearly distinguishable grey shades for the groups.
  scale_fill_manual(values = c(Urban = "grey80", Rural = "grey40")) +
  labs(x = NULL, y = "Lived Poverty Index") +
  theme_minimal(base_size = 12)
ggsave(file.path(fig_dir, "fig_2_3_box_lpi_urbrur.png"), p_box,
       width = 7, height = 5, dpi = 120)
cat("Urban/rural LPI means:\n")
print(tapply(box_df$LPI, box_df$Location, mean))
cat("\n")

## ---- 4. Choropleth: mean LPI per region --------------------------------
cat("== Mean LPI per region (for the map) ==\n")
region_lpi <- aggregate(LPI ~ REGION_lab, data = afro, FUN = mean)
names(region_lpi) <- c("Region", "mean_LPI")
region_lpi$mean_LPI <- round(region_lpi$mean_LPI, 3)
region_lpi <- region_lpi[order(-region_lpi$mean_LPI), ]
print(region_lpi, row.names = FALSE)
cat("\n")

# Ghana level-1 boundaries (GADM 4.1). Join key = region name without spaces.
gha_json <- file.path(BOOK_DIR, "gis", "gadm41_GHA_1.json")
gha <- NULL
if (file.exists(gha_json)) {
  gha <- st_read(gha_json, quiet = TRUE)                  # use a local GADM 4.1 file if present
} else if (requireNamespace("geodata", quietly = TRUE)) {
  # No local file: fetch Ghana level-1 boundaries (GADM 4.1) at runtime and cache under gis/.
  gis_dir <- file.path(BOOK_DIR, "gis")
  dir.create(gis_dir, showWarnings = FALSE, recursive = TRUE)
  gha <- sf::st_as_sf(geodata::gadm(country = "GHA", level = 1, path = gis_dir))
}
map_ok <- !is.null(gha)
if (map_ok) {
  norm <- function(x) gsub("[^a-z]", "", tolower(x))
  gha$key <- norm(gha$NAME_1)
  region_lpi$key <- norm(region_lpi$Region)
  gha2 <- merge(gha, region_lpi, by = "key", all.x = TRUE)
  cat("Regions joined (non-missing mean_LPI):",
      sum(!is.na(gha2$mean_LPI)), "of", nrow(gha2), "\n")

  p_map <- ggplot(gha2) +
    geom_sf(aes(fill = mean_LPI), colour = "grey30", linewidth = 0.2) +
    # Greyscale-legible, perceptually-uniform viridis; direction = -1 so that
    # HIGHER deprivation is DARKER, matching the text ("darker = higher").
    scale_fill_viridis_c(direction = -1, name = "Mean LPI") +
    labs(x = NULL, y = NULL) +   # no on-image title; the Word caption carries the number
    theme_minimal(base_size = 12) +
    theme(axis.text = element_blank(), panel.grid = element_blank())
  # A thematic map needs a distance scale and orientation. Add a scale bar
  # (bottom-left) and a north arrow (top-right) when ggspatial is available.
  if (requireNamespace("ggspatial", quietly = TRUE)) {
    p_map <- p_map +
      ggspatial::annotation_scale(location = "bl", width_hint = 0.30,
                                  height = unit(0.18, "cm")) +
      ggspatial::annotation_north_arrow(location = "tr", which_north = "true",
                                        height = unit(0.9, "cm"),
                                        width  = unit(0.9, "cm"),
                                        style = ggspatial::north_arrow_minimal())
  }
  ggsave(file.path(fig_dir, "fig_2_4_map_lpi.png"), p_map,
         width = 7, height = 7, dpi = 120)
  cat("Map written to figures/ch02/fig_2_4_map_lpi.png\n")
} else {
  cat("Map skipped: no local boundary file at", gha_json,
      "and the 'geodata' package is not installed.\n",
      "Run install.packages('geodata') to auto-download the GADM boundaries.\n")
}

cat("\nDone. Figures in", fig_dir, "\n")
