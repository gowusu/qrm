# reproduce_chapter08.R
# Reproduces every number, table, and figure in Chapter 8 —
# "Composite Scoring, Indices, and Categorical Data Analysis with Chi-Square"
# of "Quantitative Research Methods: A Practical Guide with R and SPSS".
#
# Usage:
#   setwd("/path/to/qrm")
#   source("reproduce_chapter08.R")
#
# Depends on the shared cleaning script afro_prep.R, which loads the Afrobarometer
# Round 9 Ghana .sav and builds the cleaned `afro` data frame (LPI, REGION_lab, Q3,
# URBRUR, cleaned Q6A-Q6E). See master brief, standing rule 3.

QRM_DIR <- getwd()
setwd(QRM_DIR)

suppressMessages({
  library(haven)
  library(psych)
})

source("afro_prep.R")   # builds `afro`

fig_dir <- file.path(QRM_DIR, "figures", "ch08")
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

rule <- function(txt) cat("\n\n========== ", txt, " ==========\n")

# ---------------------------------------------------------------------------
rule("2. First look at the data")
cat("Dimensions of the raw file:\n"); print(dim(afro_raw))
cat("\nRaw Q6A value counts (note the missing codes 8/9/-1 if present):\n")
print(table(as.numeric(afro_raw$Q6A), useNA = "ifany"))
cat("\nRaw Q3 value counts:\n")
print(table(as.numeric(afro_raw$Q3), useNA = "ifany"))
cat("\nRaw URBRUR value counts:\n")
print(table(as.numeric(afro_raw$URBRUR), useNA = "ifany"))

# ---------------------------------------------------------------------------
rule("3. Cleaning: missing-code counts per LPI item")
lpi_items <- c("Q6A","Q6B","Q6C","Q6D","Q6E")
for (v in lpi_items) {
  raw <- as.numeric(afro_raw[[v]])
  ncode <- sum(raw %in% c(8, 9, -1))
  cat(sprintf("%-4s : %d values recoded to NA (8/9/-1)\n", v, ncode))
}
cat(sprintf("\nQ3   : %d values recoded to NA (8/9/-1)\n",
            sum(as.numeric(afro_raw$Q3) %in% c(8, 9, -1))))

# ---------------------------------------------------------------------------
rule("4.3 Building the LPI (rowMeans of the 5 cleaned items)")
cat("Complete-case n for the LPI (rows with all 5 items non-missing):\n")
lpi_n <- sum(!is.na(afro$LPI))
print(lpi_n)

cat("\nSummary of LPI:\n")
print(summary(afro$LPI))

lpi_mean   <- mean(afro$LPI, na.rm = TRUE)
lpi_sd     <- sd(afro$LPI,   na.rm = TRUE)
lpi_median <- median(afro$LPI, na.rm = TRUE)
lpi_skew   <- psych::skew(afro$LPI[!is.na(afro$LPI)])
cat(sprintf("\nmean   = %.4f\nSD     = %.4f\nmedian = %.4f\nmin    = %.4f\nmax    = %.4f\nskew   = %+.2f\n",
            lpi_mean, lpi_sd, lpi_median,
            min(afro$LPI, na.rm = TRUE), max(afro$LPI, na.rm = TRUE), lpi_skew))

# ---------------------------------------------------------------------------
rule("4.4 Figure 1 — histogram of the LPI")
png(file.path(fig_dir, "fig1_lpi_histogram.png"),
    width = 1600, height = 1100, res = 200)
op <- par(mar = c(4.6, 4.6, 3.2, 1.2))
# Greyscale-safe palette: single mid-grey fill reads clearly in B&W and colour;
# the two reference lines are distinguished by LINE TYPE (solid vs dashed), not hue,
# so they remain legible when the figure is printed in black-and-white.
h <- hist(afro$LPI, breaks = seq(0, 4, by = 0.25),
          col = "grey70", border = "white",
          main = "",   # no on-image title; the Word caption carries the number
          xlab = "Lived Poverty Index (0 = never went without, 4 = always went without)",
          ylab = "Number of respondents")
abline(v = lpi_mean,   col = "black",  lwd = 3, lty = 1)  # mean   (solid)
abline(v = lpi_median, col = "grey30", lwd = 3, lty = 2)  # median (dashed)
legend("topright", bty = "n",
       legend = c(sprintf("mean = %.2f",   lpi_mean),
                  sprintf("median = %.2f", lpi_median)),
       col = c("black", "grey30"), lwd = 3, lty = c(1, 2))
par(op); dev.off()
cat("Saved figures/ch08/fig1_lpi_histogram.png\n")

# ---------------------------------------------------------------------------
rule("4.5 Reliability: Cronbach's alpha for the 5 LPI items")
alpha_out <- psych::alpha(afro[, lpi_items])
print(alpha_out$total)
cat(sprintf("\nraw_alpha = %.4f\n", alpha_out$total$raw_alpha))

# ---------------------------------------------------------------------------
rule("5.3 Chi-square: URBRUR x Q3")
# 1 = Urban, 2 = Rural ; Q3: 1 = Wrong direction, 2 = Right direction
urb <- factor(afro$URBRUR, levels = c(1, 2), labels = c("Urban", "Rural"))
dir <- factor(afro$Q3,     levels = c(1, 2), labels = c("Wrong direction", "Right direction"))
tab1 <- table(URBRUR = urb, Q3 = dir)
cat("Observed counts:\n"); print(tab1)
cat("\nRow proportions:\n"); print(round(prop.table(tab1, 1), 4))

cs1 <- chisq.test(tab1, correct = FALSE)   # no Yates correction (match SPSS Pearson)
cat("\nExpected counts under independence:\n"); print(round(cs1$expected, 2))
cat("\nchisq.test (correct = FALSE):\n"); print(cs1)
cat(sprintf("\nX-squared = %.3f, df = %d, p = %.3f\n",
            cs1$statistic, cs1$parameter, cs1$p.value))

cs1y <- chisq.test(tab1)  # default: Yates continuity correction for 2x2
cat("\nFor reference, with Yates continuity correction (R default for 2x2):\n")
print(cs1y)

# ---------------------------------------------------------------------------
rule("5.4 Chi-square: REGION x Q3, with Cramer's V")
tab2 <- table(REGION = afro$REGION_lab, Q3 = dir)
cat("Observed counts:\n"); print(tab2)
cs2 <- chisq.test(tab2)   # will warn: approximation may be incorrect
cat("\nchisq.test:\n"); print(cs2)
cat(sprintf("\nX-squared = %.3f, df = %d, p = %.3g\n",
            cs2$statistic, cs2$parameter, cs2$p.value))

cat("\nHow many expected cells are < 5 (assumption check)?\n")
cat(sprintf("%d of %d cells (%.1f%%) have expected count < 5\n",
            sum(cs2$expected < 5), length(cs2$expected),
            100 * mean(cs2$expected < 5)))

# Cramer's V = sqrt( X^2 / (N * (min(r,c) - 1)) )
N2 <- sum(tab2)
k2 <- min(nrow(tab2), ncol(tab2))
cramers_v <- sqrt(as.numeric(cs2$statistic) / (N2 * (k2 - 1)))
cat(sprintf("\nCramer's V = %.4f  (N = %d, min(r,c)-1 = %d)\n",
            cramers_v, N2, k2 - 1))

# Fisher's exact as the assumption-safe alternative (simulate p for a large table)
set.seed(1)
fish <- fisher.test(tab2, simulate.p.value = TRUE, B = 20000)
cat(sprintf("\nFisher's exact (Monte Carlo, B=20000) p = %.3g\n", fish$p.value))

rule("DONE — every figure written to figures/ch08/")
