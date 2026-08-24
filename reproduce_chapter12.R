# reproduce_chapter12.R
# Reproduces every number, table, and figure in Chapter 12 —
# "Non-Parametric Tests (Mann-Whitney U, Wilcoxon Signed-Rank, Kruskal-Wallis,
#  Friedman, Chi-Square Goodness-of-Fit)"
# of "Quantitative Research Methods: A Practical Guide with R and SPSS".
#
# Usage:
#   setwd("/path/to/qrm")
#   source("reproduce_chapter12.R")
#
# Depends on the shared cleaning script afro_prep.R, which loads the Afrobarometer
# Round 9 Ghana .sav and builds the cleaned `afro` data frame (LPI, REGION_lab,
# URBRUR, cleaned Q37 trust battery). See master brief, standing rule 3.

QRM_DIR <- getwd()
setwd(QRM_DIR)

suppressMessages({
  library(haven)
  library(FSA)          # dunnTest (Dunn's post-hoc)
  library(effectsize)   # rank_biserial / rank_epsilon_squared / kendalls_w
})

source("afro_prep.R")   # builds `afro`

fig_dir <- file.path(QRM_DIR, "figures", "ch12")
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

rule <- function(txt) cat("\n\n========== ", txt, " ==========\n")

# URBRUR labels (not in afro_prep.R; add locally, 1 = Urban, 2 = Rural)
afro$URBRUR_lab <- factor(afro$URBRUR, levels = c(1, 2),
                          labels = c("Urban", "Rural"))

# ---------------------------------------------------------------------------
rule("2. Recap: the trust items in play (Q37A/B/G, 0-3 ordinal)")
cat("Raw Q37A value counts (note missing codes 8/9/-1):\n")
print(table(as.numeric(afro_raw$Q37A), useNA = "ifany"))
cat("\nCleaned Q37A (president) value counts:\n")
print(table(afro$Q37A, useNA = "ifany"))
cat("\nCleaned Q37B (parliament) value counts:\n")
print(table(afro$Q37B, useNA = "ifany"))
cat("\nCleaned Q37G (police) value counts:\n")
print(table(afro$Q37G, useNA = "ifany"))
cat(sprintf("\nComplete-case n Q37A = %d, Q37B = %d, Q37G = %d\n",
            sum(!is.na(afro$Q37A)), sum(!is.na(afro$Q37B)), sum(!is.na(afro$Q37G))))
cat(sprintf("Item medians: Q37A = %g, Q37B = %g, Q37G = %g\n",
            median(afro$Q37A, na.rm = TRUE), median(afro$Q37B, na.rm = TRUE),
            median(afro$Q37G, na.rm = TRUE)))
cat(sprintf("Item means:   Q37A = %.4f, Q37B = %.4f, Q37G = %.4f\n",
            mean(afro$Q37A, na.rm = TRUE), mean(afro$Q37B, na.rm = TRUE),
            mean(afro$Q37G, na.rm = TRUE)))

# ---------------------------------------------------------------------------
rule("3. Mann-Whitney U: Q37A (trust president) by URBRUR")
mw_dat <- afro[!is.na(afro$Q37A) & !is.na(afro$URBRUR_lab), ]
cat("Group sizes and medians:\n")
print(aggregate(Q37A ~ URBRUR_lab, data = mw_dat, FUN = function(x)
  c(n = length(x), median = median(x), mean = round(mean(x), 4))))
cat("\nRank-sum by group (mean rank):\n")
mw_dat$rk <- rank(mw_dat$Q37A)
print(aggregate(rk ~ URBRUR_lab, data = mw_dat,
                FUN = function(x) c(n = length(x), mean_rank = round(mean(x), 2),
                                    rank_sum = sum(x))))
mw <- wilcox.test(Q37A ~ URBRUR_lab, data = mw_dat, exact = FALSE)
print(mw)
cat(sprintf("\nW = %.1f, p = %.4g\n", mw$statistic, mw$p.value))

# Figure 1: boxplot Q37A by URBRUR
png(file.path(fig_dir, "fig1_mw_q37a_by_urbrur.png"),
    width = 1600, height = 1100, res = 200)
op <- par(mar = c(4.6, 4.6, 3.2, 1.2))
boxplot(Q37A ~ URBRUR_lab, data = mw_dat, col = c("grey45", "grey80"),
        border = "black",
        main = "",   # no on-image title; the Word caption carries the number
        xlab = "Locality", ylab = "Trust in president (0 = not at all, 3 = a lot)")
par(op); dev.off()
cat("Saved figures/ch12/fig1_mw_q37a_by_urbrur.png\n")

# ---------------------------------------------------------------------------
rule("4. Wilcoxon signed-rank: Q37A vs Q37B (paired items, same respondents)")
pair <- afro[!is.na(afro$Q37A) & !is.na(afro$Q37B), ]
cat(sprintf("Paired complete-case n = %d\n", nrow(pair)))
cat(sprintf("Median Q37A (president)  = %g, mean = %.4f\n",
            median(pair$Q37A), mean(pair$Q37A)))
cat(sprintf("Median Q37B (parliament) = %g, mean = %.4f\n",
            median(pair$Q37B), mean(pair$Q37B)))
d <- pair$Q37A - pair$Q37B
cat("\nDistribution of within-respondent differences (Q37A - Q37B):\n")
print(table(d))
cat(sprintf("Positive (pres>parl) = %d, Negative (parl>pres) = %d, Ties = %d\n",
            sum(d > 0), sum(d < 0), sum(d == 0)))
wsr <- wilcox.test(pair$Q37A, pair$Q37B, paired = TRUE, exact = FALSE)
print(wsr)
cat(sprintf("\nV = %.1f, p = %.4g\n", wsr$statistic, wsr$p.value))

# ---------------------------------------------------------------------------
rule("5. Kruskal-Wallis: Q37A (trust president) by REGION")
kw_dat <- afro[!is.na(afro$Q37A) & !is.na(afro$REGION_lab), ]
cat(sprintf("n = %d across %d regions\n",
            nrow(kw_dat), nlevels(droplevels(kw_dat$REGION_lab))))
cat("\nMedian & mean Q37A by region:\n")
agg <- aggregate(Q37A ~ REGION_lab, data = kw_dat, FUN = function(x)
  c(n = length(x), median = median(x), mean = round(mean(x), 3)))
print(agg)
kw <- kruskal.test(Q37A ~ REGION_lab, data = kw_dat)
print(kw)
cat(sprintf("\nH = %.3f, df = %d, p = %.4g\n",
            kw$statistic, kw$parameter, kw$p.value))

# For the Chapter-10 comparison: parametric ANOVA on LPI ~ REGION and
# Kruskal-Wallis on LPI ~ REGION, plus ANOVA on Q37A ~ REGION for completeness.
rule("5b. Chapter-10 comparison: ANOVA vs Kruskal-Wallis on REGION")
lpi_dat <- afro[!is.na(afro$LPI) & !is.na(afro$REGION_lab), ]
aov_lpi <- aov(LPI ~ REGION_lab, data = lpi_dat)
cat("ANOVA LPI ~ REGION (Chapter 10 headline):\n")
print(summary(aov_lpi))
kw_lpi <- kruskal.test(LPI ~ REGION_lab, data = lpi_dat)
cat("\nKruskal-Wallis LPI ~ REGION (same variable, non-parametric):\n")
print(kw_lpi)
cat(sprintf("KW on LPI: H = %.3f, df = %d, p = %.4g\n",
            kw_lpi$statistic, kw_lpi$parameter, kw_lpi$p.value))

# Figure 2: boxplot Q37A by region (ordered by median)
png(file.path(fig_dir, "fig2_kw_q37a_by_region.png"),
    width = 2000, height = 1200, res = 200)
op <- par(mar = c(8.5, 4.6, 3.2, 1.2))
ord <- with(kw_dat, reorder(REGION_lab, Q37A, median))
boxplot(Q37A ~ ord, data = kw_dat, las = 2, col = "grey70",
        border = "black",
        main = "",   # no on-image title; the Word caption carries the number
        xlab = "", ylab = "Trust in president (0-3)")
par(op); dev.off()
cat("Saved figures/ch12/fig2_kw_q37a_by_region.png\n")

# ---------------------------------------------------------------------------
rule("6. Dunn's post-hoc test (Holm and Bonferroni adjusted)")
dunn <- dunnTest(Q37A ~ REGION_lab, data = kw_dat, method = "holm")
res <- dunn$res
res <- res[order(res$P.adj), ]
cat("Total pairwise comparisons:", nrow(res), "\n")
cat("Number significant at Holm-adjusted p < 0.05:", sum(res$P.adj < 0.05), "\n\n")
cat("Significant region pairs (Holm p < 0.05):\n")
print(res[res$P.adj < 0.05, ], row.names = FALSE)
# Bonferroni for cross-reference
dunn_b <- dunnTest(Q37A ~ REGION_lab, data = kw_dat, method = "bonferroni")
cat(sprintf("\nFor comparison, Bonferroni: %d of %d pairs significant at p < 0.05\n",
            sum(dunn_b$res$P.adj < 0.05), nrow(dunn_b$res)))

# ---------------------------------------------------------------------------
rule("7. Friedman: Q37A / Q37B / Q37G (three institutions, complete cases)")
fr_dat <- afro[!is.na(afro$Q37A) & !is.na(afro$Q37B) & !is.na(afro$Q37G),
               c("Q37A", "Q37B", "Q37G")]
fr_mat <- as.matrix(fr_dat)
cat(sprintf("Complete-case n (all three items) = %d\n", nrow(fr_mat)))
cat("\nMedian and mean per institution:\n")
cat(sprintf("Q37A president  : median = %g, mean = %.4f\n",
            median(fr_mat[, "Q37A"]), mean(fr_mat[, "Q37A"])))
cat(sprintf("Q37B parliament : median = %g, mean = %.4f\n",
            median(fr_mat[, "Q37B"]), mean(fr_mat[, "Q37B"])))
cat(sprintf("Q37G police     : median = %g, mean = %.4f\n",
            median(fr_mat[, "Q37G"]), mean(fr_mat[, "Q37G"])))
cat("\nMean within-respondent rank per institution (1 = lowest, 3 = highest):\n")
ranks <- t(apply(fr_mat, 1, rank))
print(round(colMeans(ranks), 4))
fr <- friedman.test(fr_mat)
print(fr)
cat(sprintf("\nFriedman chi-square = %.3f, df = %d, p = %.4g\n",
            fr$statistic, fr$parameter, fr$p.value))

# Post-hoc: pairwise Wilcoxon signed-rank with Holm correction
cat("\nPost-hoc pairwise Wilcoxon signed-rank (Holm-adjusted p):\n")
pw <- function(a, b) wilcox.test(fr_mat[, a], fr_mat[, b],
                                 paired = TRUE, exact = FALSE)$p.value
raw_p <- c("A_vs_B" = pw("Q37A", "Q37B"),
           "A_vs_G" = pw("Q37A", "Q37G"),
           "B_vs_G" = pw("Q37B", "Q37G"))
adj_p <- p.adjust(raw_p, method = "holm")
print(data.frame(pair = names(raw_p), raw_p = signif(raw_p, 4),
                 holm_p = signif(adj_p, 4)), row.names = FALSE)

# Figure 3: boxplot of the three institutions
png(file.path(fig_dir, "fig3_friedman_three_institutions.png"),
    width = 1600, height = 1100, res = 200)
op <- par(mar = c(4.6, 4.6, 3.2, 1.2))
boxplot(fr_dat, names = c("President", "Parliament", "Police"),
        col = c("grey35", "grey60", "grey85"), border = "black",
        main = "",   # no on-image title; the Word caption carries the number
        ylab = "Trust (0 = not at all, 3 = a lot)")
par(op); dev.off()
cat("Saved figures/ch12/fig3_friedman_three_institutions.png\n")

# ---------------------------------------------------------------------------
rule("8. Chi-square goodness-of-fit: REGION observed vs 2021 census shares")
obs <- table(afro$REGION_lab)
cat("Observed sample counts by region:\n"); print(obs)
cat(sprintf("Total sample n with region = %d\n", sum(obs)))

# Ghana 2021 Population & Housing Census regional populations (GSS, verified).
census_pop <- c(
  "Western"       = 2060585, "Western North" = 880921,  "Central" = 2859821,
  "Greater Accra" = 5455692, "Volta"         = 1659040, "Oti"     = 747248,
  "Eastern"       = 2925653, "Ashanti"       = 5440463, "Ahafo"   = 564668,
  "Bono"          = 1208649, "Bono East"     = 1203400, "Northern" = 2310939,
  "Savannah"      = 653266,  "North East"    = 658946,  "Upper East" = 1301226,
  "Upper West"    = 901502)
cat(sprintf("\nCensus total population = %d (should be 30,832,019)\n", sum(census_pop)))
# Align census vector to the factor level order used by obs
census_pop <- census_pop[levels(afro$REGION_lab)]
exp_prop <- census_pop / sum(census_pop)
cat("\nExpected proportions (census shares):\n")
print(round(exp_prop, 4))
cat("\nExpected counts under census-share hypothesis:\n")
print(round(exp_prop * sum(obs), 1))

gof <- chisq.test(as.numeric(obs), p = exp_prop)
print(gof)
cat(sprintf("\nGoF (census shares): X-squared = %.2f, df = %d, p = %.4g\n",
            gof$statistic, gof$parameter, gof$p.value))
cat("\nContribution to chi-square per region (largest = biggest mismatch):\n")
contrib <- (as.numeric(obs) - gof$expected)^2 / gof$expected
names(contrib) <- names(obs)
print(round(sort(contrib, decreasing = TRUE), 1))

# Even-split alternative for cross-reference / SPSS EXPECTED=EQUAL
gof_eq <- chisq.test(as.numeric(obs))
cat(sprintf("\nFor cross-reference, even-split hypothesis (EXPECTED=EQUAL): X-squared = %.2f, df = %d, p = %.4g\n",
            gof_eq$statistic, gof_eq$parameter, gof_eq$p.value))

# Figure 4: observed vs expected counts
png(file.path(fig_dir, "fig4_gof_observed_vs_expected.png"),
    width = 2000, height = 1200, res = 200)
op <- par(mar = c(8.5, 4.6, 3.2, 1.2))
m <- rbind(Observed = as.numeric(obs), Expected = exp_prop * sum(obs))
colnames(m) <- names(obs)
barplot(m, beside = TRUE, las = 2, col = c("grey35", "grey85"),
        border = "black", density = c(-1, 30), angle = c(0, 45),
        main = "",   # no on-image title; the Word caption carries the number
        ylab = "Number of respondents", legend.text = TRUE,
        args.legend = list(x = "topright", bty = "n",
                           density = c(-1, 30), angle = c(0, 45),
                           fill = c("grey35", "grey85")))
par(op); dev.off()
cat("Saved figures/ch12/fig4_gof_observed_vs_expected.png\n")

# ---------------------------------------------------------------------------
rule("9. Effect sizes for the three rank tests (effectsize package)")
# Mann-Whitney (Sec 3.5): rank-biserial correlation
rb <- rank_biserial(Q37A ~ URBRUR_lab, data = mw_dat)
cat("Mann-Whitney (Q37A by URBRUR) rank-biserial r:\n"); print(rb)
cat(sprintf("  r = %.4f  (interpretation: %s)\n",
            rb$r_rank_biserial, interpret_rank_biserial(rb$r_rank_biserial)))
# Kruskal-Wallis (Sec 5.6): rank epsilon-squared (CI is bootstrapped; seed for reproducibility)
set.seed(2026)
es <- rank_epsilon_squared(Q37A ~ REGION_lab, data = kw_dat)
cat("\nKruskal-Wallis (Q37A by REGION) rank epsilon-squared:\n"); print(es)
cat(sprintf("  epsilon^2 = %.4f  (interpretation: %s)\n",
            es$rank_epsilon_squared, interpret_epsilon_squared(es$rank_epsilon_squared)))
# Friedman (Sec 7.6): Kendall's W (CI is bootstrapped; seed for reproducibility)
set.seed(2026)
kw_w <- kendalls_w(fr_mat)
cat("\nFriedman (Q37A/Q37B/Q37G) Kendall's W:\n"); print(kw_w)
cat(sprintf("  W = %.4f  (interpretation: %s)\n",
            kw_w$Kendalls_W, interpret_kendalls_w(kw_w$Kendalls_W)))

rule("DONE — every figure written to figures/ch12/")
