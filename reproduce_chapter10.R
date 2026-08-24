# =====================================================================
# reproduce_chapter10.R
# Chapter 10 - ANOVA (Analysis of Variance)
# Quantitative Research Methods: A Practical Guide with R and SPSS
# Dr. George Owusu, Department of Geography and Resource Development,
# University of Ghana. v1.0, 2026-07-26.
#
# Reproduces every number, table, and figure in Chapter 10 from the real
# Afrobarometer Round 9 Ghana (2023) data file. No value is hand-entered.
# Run:  Rscript reproduce_chapter10.R   (from the chapter working folder)
# =====================================================================

## ---- 0. Setup: shared cleaning (master brief, standing rule 3) -------
# afro_prep.R loads afrobarometer_gha_r9_2023.sav, strips missing codes
# (8 = Refused, 9 = Don't know, -1 = Missing) to NA, and builds the
# Lived Poverty Index (LPI) exactly as Chapter 8 constructs it, plus the
# 16-level REGION_lab region factor.
WD <- getwd()
if (dir.exists(WD)) setwd(WD)

source("afro_prep.R")           # -> data.frame `afro` with LPI, REGION_lab, ...

suppressMessages({
  library(car)          # leveneTest()
  library(effectsize)   # eta_squared()
  library(ggplot2)
})

figdir <- file.path("figures", "ch10")
if (!dir.exists(figdir)) dir.create(figdir, recursive = TRUE)

options(digits = 7)
line <- function(x) cat(x, "\n")
rule <- function() cat(strrep("-", 68), "\n")

## ---- 1. Recap: the analysis data set ---------------------------------
rule(); line("SECTION 2  Recap of LPI and REGION; the analysis subset")

# Complete cases on both the outcome (LPI) and the grouping factor.
d <- afro[!is.na(afro$LPI) & !is.na(afro$REGION_lab), ]
n_anova <- nrow(d)
k_groups <- nlevels(droplevels(d$REGION_lab))
line(sprintf("Records in file             : %d", nrow(afro)))
line(sprintf("Complete cases (LPI+REGION) : %d", n_anova))
line(sprintf("Number of regions (groups)  : %d", k_groups))
line(sprintf("Grand mean LPI              : %.4f", mean(d$LPI)))

# Per-region n, mean, SD (unequal group sizes -> honest-limits section).
grp <- do.call(rbind, lapply(split(d$LPI, droplevels(d$REGION_lab)), function(z)
  data.frame(n = length(z), mean = mean(z), sd = sd(z))))
grp$region <- rownames(grp)
grp <- grp[order(-grp$mean), c("region", "n", "mean", "sd")]
line("Region-level summary (sorted by mean LPI, descending):")
print(grp, row.names = FALSE, digits = 4)
line(sprintf("Largest region : %s (n = %d)",
             grp$region[which.max(grp$n)], max(grp$n)))
line(sprintf("Smallest region: %s (n = %d)",
             grp$region[which.min(grp$n)], min(grp$n)))

## ---- Figure 10.1: boxplot of LPI by region ---------------------------
ord <- grp$region[order(grp$mean)]            # ascending mean for plotting
d$REGION_ord <- factor(as.character(d$REGION_lab), levels = ord)
# Greyscale-safe: viridis fill is perceptually uniform and legible in B&W;
# the mean diamonds use a white fill with a black border, and the grand-mean
# reference line is a black dashed line (distinguished by dash pattern, not hue).
g1 <- ggplot(d, aes(x = REGION_ord, y = LPI, fill = REGION_ord)) +
  geom_boxplot(width = 0.65, outlier.alpha = 0.20, colour = "grey20") +
  stat_summary(fun = mean, geom = "point", shape = 23, size = 2.2,
               fill = "white", colour = "black", stroke = 0.8) +
  geom_hline(yintercept = mean(d$LPI), colour = "black",
             linetype = "dashed", linewidth = 0.7) +
  scale_fill_viridis_d(guide = "none", option = "D") +
  coord_flip() +
  labs(x = NULL, y = "Lived Poverty Index (0 = never went without, 4 = always)") +
  theme_minimal(base_size = 12)
ggsave(file.path(figdir, "fig10-1_boxplot_lpi_region.png"), g1,
       width = 8.5, height = 6, dpi = 150)
line("Saved figures/ch10/fig10-1_boxplot_lpi_region.png")

## ---- 3/4. The ANOVA arithmetic, by hand, matched to aov() ------------
rule(); line("SECTION 4  Sums of squares from first principles")

grand <- mean(d$LPI)
g <- droplevels(d$REGION_lab)
group_means <- tapply(d$LPI, g, mean)
group_n     <- tapply(d$LPI, g, length)

# Between-group SS: sum over groups of n_j * (mean_j - grand)^2
ss_between <- sum(group_n * (group_means - grand)^2)
# Within-group SS: sum over all obs of (x - its group mean)^2
ss_within  <- sum((d$LPI - group_means[as.character(g)])^2)
ss_total   <- sum((d$LPI - grand)^2)

df_between <- k_groups - 1
df_within  <- n_anova - k_groups
ms_between <- ss_between / df_between
ms_within  <- ss_within  / df_within
F_manual   <- ms_between / ms_within
p_manual   <- pf(F_manual, df_between, df_within, lower.tail = FALSE)

line(sprintf("SS_between = %.4f  (df = %d)", ss_between, df_between))
line(sprintf("SS_within  = %.4f  (df = %d)", ss_within,  df_within))
line(sprintf("SS_total   = %.4f  (= SS_between + SS_within? %s)",
             ss_total, isTRUE(all.equal(ss_total, ss_between + ss_within))))
line(sprintf("MS_between = %.4f", ms_between))
line(sprintf("MS_within  = %.4f", ms_within))
line(sprintf("F = MS_between / MS_within = %.4f", F_manual))
line(sprintf("p-value = %.4g", p_manual))

## ---- 6. Running the ANOVA with aov() ---------------------------------
rule(); line("SECTION 6  aov(LPI ~ REGION_lab) and summary()")

fit <- aov(LPI ~ REGION_lab, data = d)
sfit <- summary(fit)
print(sfit)
tabaov <- sfit[[1]]
line(sprintf("F value from aov(): %.2f on %d and %d df; Pr(>F) = %.4g",
             tabaov[1, "F value"], tabaov[1, "Df"], tabaov[2, "Df"],
             tabaov[1, "Pr(>F)"]))
line(sprintf("Hand-computed F (%.4f) matches aov() F (%.4f): %s",
             F_manual, tabaov[1, "F value"],
             isTRUE(all.equal(unname(F_manual), unname(tabaov[1, "F value"])))))

## ---- Effect size: eta-squared ----------------------------------------
rule(); line("SECTION 6b  Effect size: eta-squared")
es <- eta_squared(fit, partial = FALSE)
print(es)
eta2_manual <- ss_between / ss_total
line(sprintf("Manual eta^2 = SS_between / SS_total = %.4f", eta2_manual))
line(sprintf("Percent of LPI variance explained by region: %.1f%%",
             100 * eta2_manual))

## ---- 5. Assumption checks --------------------------------------------
rule(); line("SECTION 5  Assumption checks")

# (a) Normality of residuals: Shapiro-Wilk. Base shapiro.test() errors for
#     n > 5000; here n = 2368, so it runs on the full residual vector.
res <- residuals(fit)
line(sprintf("Residual n = %d (< 5000, so shapiro.test runs directly)",
             length(res)))
sw <- shapiro.test(res)
line(sprintf("Shapiro-Wilk on residuals: W = %.4f, p = %.4g",
             sw$statistic, sw$p.value))

# (b) Q-Q plot of residuals (Figure 10.2)
png(file.path(figdir, "fig10-2_qqplot_residuals.png"),
    width = 7, height = 6, units = "in", res = 150)
# Greyscale-safe: dark-grey points against a solid black reference line;
# the two elements are separated by fill/weight, not colour hue.
qqnorm(res, main = "",   # no on-image title; the Word caption carries the number
       pch = 20, col = "grey40")
qqline(res, col = "black", lwd = 2, lty = 1)
dev.off()
line("Saved figures/ch10/fig10-2_qqplot_residuals.png")

# (c) Homogeneity of variance: Levene's test (car), centred on the median.
lev <- leveneTest(LPI ~ REGION_lab, data = d)
line(sprintf("Levene's test (median-centred): F(%d, %d) = %.4f, p = %.4g",
             lev[1, "Df"], lev[2, "Df"], lev[1, "F value"], lev[1, "Pr(>F)"]))

# (d) Welch ANOVA: variance-robust omnibus test (Levene rejected equal var).
welch <- oneway.test(LPI ~ REGION_lab, data = d, var.equal = FALSE)
line(sprintf("Welch ANOVA: F = %.4f on %.2f and %.2f df, p = %.4g",
             welch$statistic, welch$parameter[1], welch$parameter[2],
             welch$p.value))
line(sprintf("Family-wise error of 120 raw pairwise tests at a=0.05: 1 - 0.95^120 = %.4f",
             1 - 0.95^120))

## ---- 7. Post-hoc: Tukey HSD ------------------------------------------
rule(); line("SECTION 7  Tukey HSD post-hoc comparisons")

tk <- TukeyHSD(fit)
tt <- as.data.frame(tk$REGION_lab)
tt$pair <- rownames(tt)
n_pairs <- nrow(tt)                              # C(16,2) = 120
sig <- tt[tt[["p adj"]] < 0.05, ]
sig <- sig[order(sig[["p adj"]]), ]
line(sprintf("Total pairwise comparisons : %d  (= choose(16,2))", n_pairs))
line(sprintf("Significant at adj p < 0.05: %d", nrow(sig)))
line("Ten most significant region pairs (largest reliable gaps):")
print(head(sig[, c("pair", "diff", "lwr", "upr", "p adj")], 10),
      row.names = FALSE, digits = 4)
line(sprintf("Widest single gap: %s, diff = %.3f",
             tt$pair[which.max(abs(tt$diff))], tt$diff[which.max(abs(tt$diff))]))

## ---- 8. Sanity check for Projects: 2-group ANOVA == t-test^2 ---------
rule(); line("SECTION 11 (project) URBRUR: ANOVA on 2 groups equals t^2")
afro$URBRUR_lab <- factor(afro$URBRUR, levels = c(1, 2),
                          labels = c("Urban", "Rural"))
fit2 <- aov(LPI ~ URBRUR_lab, data = afro)
F2 <- summary(fit2)[[1]][1, "F value"]
tt2 <- t.test(LPI ~ URBRUR_lab, data = afro, var.equal = TRUE)  # pooled t
line(sprintf("2-group ANOVA F   : %.4f", F2))
line(sprintf("Pooled t-test t   : %.4f  ->  t^2 = %.4f", tt2$statistic, tt2$statistic^2))
line(sprintf("F equals t^2?     : %s",
             isTRUE(all.equal(unname(F2), unname(tt2$statistic^2)))))

rule(); line("Chapter 10 reproduction complete.")
line(sprintf("R version: %s", R.version.string))
