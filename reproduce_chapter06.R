# =====================================================================
# reproduce_chapter06.R
# Chapter 6 - Data Analysis Fundamentals:
#   Descriptive Statistics, Correlation, and Simple Regression
# Quantitative Research Methods: A Practical Guide with R and SPSS
# Dr. George Owusu, Department of Geography and Resource Development,
# University of Ghana. v1.0, 2026-07-26.
#
# Reproduces every number, table, and figure in Chapter 6 from the real
# Afrobarometer Round 9 Ghana (2023) data file. No value is hand-entered.
# Run:  Rscript reproduce_chapter06.R   (from the chapter working folder)
# =====================================================================

## ---- 0. Setup: shared cleaning (master brief, standing rule 3) -------
# afro_prep.R loads afrobarometer_gha_r9_2023.sav, strips missing codes
# (8 = Refused, 9 = Don't know, -1 = Missing) to NA, and builds the
# Lived Poverty Index (LPI) exactly as Chapter 8 constructs it.
WD <- getwd()
if (dir.exists(WD)) setwd(WD)

source("afro_prep.R")           # -> data.frame `afro` with LPI, Q4B, URBRUR, ...

figdir <- file.path("figures", "ch06")
if (!dir.exists(figdir)) dir.create(figdir, recursive = TRUE)

options(digits = 7)
line <- function(x) cat(x, "\n")
rule <- function() cat(strrep("-", 68), "\n")

## ---- 1. Central tendency on the LPI ----------------------------------
rule(); line("SECTION 1  Central tendency: Lived Poverty Index (LPI)")

LPI <- afro$LPI
n_total   <- nrow(afro)
n_missing <- sum(is.na(LPI))
LPIc      <- LPI[!is.na(LPI)]     # complete-case LPI
n_cc      <- length(LPIc)

line(sprintf("Total records in file            : %d", n_total))
line(sprintf("LPI missing (incomplete Q6 rows) : %d", n_missing))
line(sprintf("LPI complete-case n              : %d", n_cc))

mean_LPI   <- mean(LPIc)
median_LPI <- median(LPIc)

# Mode: LPI is the mean of five 0-4 items, so it lands on multiples of 0.2.
tab      <- sort(table(LPIc), decreasing = TRUE)
mode_LPI <- as.numeric(names(tab)[1])
line(sprintf("Mean   LPI : %.4f", mean_LPI))
line(sprintf("Median LPI : %.4f", median_LPI))
line(sprintf("Mode   LPI : %.4f (freq = %d)", mode_LPI, tab[1]))
line(sprintf("Min / Max  : %.2f / %.2f", min(LPIc), max(LPIc)))
cat("Six most frequent LPI values:\n"); print(head(tab, 6))

## ---- 2. Dispersion ----------------------------------------------------
rule(); line("SECTION 2  Dispersion: variance and standard deviation")

var_LPI <- var(LPIc)     # uses n-1 denominator
sd_LPI  <- sd(LPIc)
line(sprintf("Variance (s^2) : %.4f", var_LPI))
line(sprintf("Std dev  (s)   : %.4f", sd_LPI))

# Verify the SD equation by hand: s = sqrt( sum((x-xbar)^2) / (n-1) )
ss       <- sum((LPIc - mean_LPI)^2)
sd_manual <- sqrt(ss / (n_cc - 1))
line(sprintf("Sum of squared deviations : %.4f", ss))
line(sprintf("Manual s = sqrt(SS/(n-1)) : %.4f  (matches sd(): %s)",
             sd_manual, isTRUE(all.equal(sd_manual, sd_LPI))))

# Skewness (Fisher-Pearson, moment-based) to justify mean > median.
skew <- function(x) {
  m <- mean(x); s <- sqrt(mean((x - m)^2))
  mean((x - m)^3) / s^3
}
line(sprintf("Skewness (moment) : %+.2f  (positive = right-skew)", skew(LPIc)))
line(sprintf("Mean - Median     : %+.4f", mean_LPI - median_LPI))
cv <- sd_LPI / mean_LPI * 100
line(sprintf("Coefficient of variation : %.1f%%", cv))

## ---- (LPI histogram not drawn here: shown as Figure 2.1, Chapter 2) ---
# The LPI distribution histogram (mean & median marked) already appears in
# Chapter 2 as Figure 2.1. To avoid a duplicate figure it is not reproduced
# in Chapter 6; the skew/centre numbers computed above are what the text
# cross-references. ggplot2 is loaded here for the scatter (Figure 6.1).
suppressMessages(library(ggplot2))

## ---- 3/4/5. Correlation: LPI vs Q4B ----------------------------------
rule(); line("SECTION 4-6  Correlation: LPI vs Q4B (present living conditions)")

pair <- afro[stats::complete.cases(afro$LPI, afro$Q4B), c("LPI", "Q4B")]
n_pair <- nrow(pair)
line(sprintf("Complete pairs (LPI & Q4B) : %d", n_pair))

pear <- cor.test(pair$LPI, pair$Q4B, method = "pearson")
spea <- suppressWarnings(cor.test(pair$LPI, pair$Q4B, method = "spearman"))
line(sprintf("Pearson  r   : %.4f   (t = %.3f, df = %d, p = %.3g)",
             pear$estimate, pear$statistic, pear$parameter, pear$p.value))
line(sprintf("Spearman rho : %.4f   (S = %.4g, p = %.3g)",
             spea$estimate, spea$statistic, spea$p.value))

# Verify Pearson r by hand from the progressive equation.
x <- pair$Q4B; y <- pair$LPI
xb <- mean(x); yb <- mean(y)
r_manual <- sum((x - xb) * (y - yb)) /
            (sqrt(sum((x - xb)^2)) * sqrt(sum((y - yb)^2)))
line(sprintf("Manual Pearson r (from equation) : %.4f  (matches cor(): %s)",
             r_manual, isTRUE(all.equal(unname(r_manual), unname(pear$estimate)))))

## ---- Figure 6.1: scatter of LPI vs Q4B with regression line ----------
# Greyscale-safe: dark-grey jittered points + a solid black fitted line with
# a light-grey confidence band; reads clearly in black-and-white and colour.
set.seed(42)
g2 <- ggplot(pair, aes(x = Q4B, y = LPI)) +
  geom_jitter(width = 0.15, height = 0.05, alpha = 0.15, colour = "grey30") +
  geom_smooth(method = "lm", formula = y ~ x, se = TRUE,
              colour = "black", fill = "grey70", linewidth = 1,
              linetype = "solid") +
  scale_x_continuous(breaks = 1:5,
    labels = c("1\nVery bad","2\nFairly bad","3\nNeither","4\nFairly good","5\nVery good")) +
  labs(x = "Q4B  Present living conditions",
       y = "Lived Poverty Index") +   # no on-image title; the Word caption carries the number
  theme_minimal(base_size = 12)
ggsave(file.path(figdir, "fig6-1_scatter_lpi_q4b.png"), g2,
       width = 8, height = 5, dpi = 150)
line("Saved figures/ch06/fig6-1_scatter_lpi_q4b.png")

## ---- 7. Simple linear regression -------------------------------------
rule(); line("SECTION 7  Simple linear regression: lm(LPI ~ Q4B)")

fit <- lm(LPI ~ Q4B, data = pair)
s   <- summary(fit)
b0  <- coef(fit)[1]; b1 <- coef(fit)[2]
line(sprintf("Intercept b0 : %.5f", b0))
line(sprintf("Slope     b1 : %.5f", b1))
line(sprintf("t(slope)     : %.2f", s$coefficients["Q4B", "t value"]))
line(sprintf("R-squared    : %.4f", s$r.squared))
line(sprintf("Adj R-squared: %.4f", s$adj.r.squared))
line(sprintf("F-statistic  : %.2f on %d and %d df",
             s$fstatistic[1], s$fstatistic[2], s$fstatistic[3]))
fp <- pf(s$fstatistic[1], s$fstatistic[2], s$fstatistic[3], lower.tail = FALSE)
line(sprintf("Model p-value: %.3g", fp))
line(sprintf("r^2 equals R^2? Pearson r squared = %.4f", pear$estimate^2))
cat("\nFull summary():\n"); print(s$coefficients)

## ---- 7.1 Standardized vs unstandardized coefficients -----------------
# Unstandardized b1 (above) is for PREDICTION (LPI units per Q4B point).
# Standardized beta is for EXPLANATION / comparing predictor importance:
# either fit on z-scored variables, or beta = b1 * sd(x)/sd(y).
beta_z    <- coef(lm(scale(LPI) ~ scale(Q4B), data = pair))[2]
beta_form <- b1 * sd(pair$Q4B) / sd(pair$LPI)
line(sprintf("sd(Q4B) : %.4f     sd(LPI) : %.4f", sd(pair$Q4B), sd(pair$LPI)))
line(sprintf("Standardized beta (z-scored lm) : %.5f", beta_z))
line(sprintf("Standardized beta (b1 * sx/sy)  : %.5f", beta_form))
line(sprintf("(equals Pearson r? r = %.5f)", pear$estimate))

## ---- 8. Inferential PREVIEW: independent-samples t-test --------------
rule(); line("SECTION 8  PREVIEW (full logic in Chapter 7): t-test LPI by URBRUR")

afro$URBRUR_lab <- factor(afro$URBRUR, levels = c(1, 2),
                          labels = c("Urban", "Rural"))
tt <- t.test(LPI ~ URBRUR_lab, data = afro)          # Welch by default
grp <- tapply(afro$LPI, afro$URBRUR_lab, function(z) mean(z, na.rm = TRUE))
nn  <- tapply(afro$LPI, afro$URBRUR_lab, function(z) sum(!is.na(z)))
line(sprintf("Urban mean LPI : %.4f (n = %d)", grp["Urban"], nn["Urban"]))
line(sprintf("Rural mean LPI : %.4f (n = %d)", grp["Rural"], nn["Rural"]))
line(sprintf("Welch t = %.3f, df = %.1f, p = %.3g",
             tt$statistic, tt$parameter, tt$p.value))
line(sprintf("95%% CI for difference (Urban - Rural): [%.4f, %.4f]",
             tt$conf.int[1], tt$conf.int[2]))

## ---- (LPI-by-URBRUR boxplot not drawn here: shown as Figure 2.3) ------
# The urban/rural LPI boxplot already appears in Chapter 2 as Figure 2.3.
# To avoid a duplicate figure it is not reproduced in Chapter 6; the group
# means and t-test above are what the Section 6.8 text cross-references.

rule(); line("Chapter 6 reproduction complete.")
line(sprintf("R version: %s", R.version.string))
