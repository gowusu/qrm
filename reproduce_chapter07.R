# =====================================================================
# reproduce_chapter07.R
# Quantitative Research Methods: A Practical Guide with R and SPSS
# Chapter 7 — Hypothesis Testing
# Author: Dr. George Owusu, Department of Geography and Resource
#         Development, University of Ghana.  v1.0  (2026-07-26)
#
# Runs every number and regenerates every figure used in
# chapter07_manual.md against the real Afrobarometer Round 9 Ghana
# data file.  Source afro_prep.R for the shared cleaned `afro` frame.
#
#   Rscript reproduce_chapter07.R
# =====================================================================

QRM <- getwd()
AFRO_SAV <- file.path(QRM, "afrobarometer_gha_r9_2023.sav")
source(file.path(QRM, "afro_prep.R"))     # -> data.frame `afro` with LPI, URBRUR, ...

FIGDIR <- file.path(QRM, "figures", "ch07")
dir.create(FIGDIR, showWarnings = FALSE, recursive = TRUE)

# ---------------------------------------------------------------------
# 1. The running example: LPI by urban/rural residence
#    (completes the Chapter 6, Section 8 preview)
# ---------------------------------------------------------------------
d <- afro[!is.na(afro$LPI) & !is.na(afro$URBRUR), c("LPI", "URBRUR")]
d$URBRUR <- factor(d$URBRUR, levels = c(1, 2), labels = c("Urban", "Rural"))

cat("\n--- Group descriptives (LPI by residence) ---\n")
grp <- with(d, tapply(LPI, URBRUR, function(x)
  c(n = length(x), mean = mean(x), sd = sd(x))))
print(do.call(rbind, grp))

n1 <- sum(d$URBRUR == "Urban"); n2 <- sum(d$URBRUR == "Rural")
m1 <- mean(d$LPI[d$URBRUR == "Urban"]); m2 <- mean(d$LPI[d$URBRUR == "Rural"])
s1 <- sd(d$LPI[d$URBRUR == "Urban"]);   s2 <- sd(d$LPI[d$URBRUR == "Rural"])

# ---------------------------------------------------------------------
# 2. The worked independent-samples t-test (Welch, R default)
# ---------------------------------------------------------------------
cat("\n--- Welch two-sample t-test ---\n")
tt <- t.test(LPI ~ URBRUR, data = d)   # Urban - Rural (factor order)
print(tt)
cat(sprintf("t = %.3f | df = %.1f | p = %.3g\n",
            tt$statistic, tt$parameter, tt$p.value))
cat(sprintf("Difference (Urban - Rural) = %.4f\n", m1 - m2))
cat(sprintf("95%% CI for the difference: [%.4f, %.4f]\n",
            tt$conf.int[1], tt$conf.int[2]))

# Pooled (Student) version for the cross-software / SPSS comparison
tt_pooled <- t.test(LPI ~ URBRUR, data = d, var.equal = TRUE)
cat(sprintf("\nStudent pooled t = %.3f | df = %d | p = %.3g | CI [%.4f, %.4f]\n",
            tt_pooled$statistic, tt_pooled$parameter, tt_pooled$p.value,
            tt_pooled$conf.int[1], tt_pooled$conf.int[2]))

# ---------------------------------------------------------------------
# 3. Effect size: Cohen's d (pooled SD)  -> practical significance
# ---------------------------------------------------------------------
sp <- sqrt(((n1 - 1) * s1^2 + (n2 - 1) * s2^2) / (n1 + n2 - 2))
cohen_d <- (m1 - m2) / sp
cat(sprintf("\nPooled SD = %.4f | Cohen's d = %.3f\n", sp, cohen_d))
cat(sprintf("Raw difference as %% of the 0-4 LPI range: %.1f%%\n",
            100 * abs(m1 - m2) / 4))

# ---------------------------------------------------------------------
# 4. A worked confidence interval, computed by hand (matches t.test)
# ---------------------------------------------------------------------
se_diff <- sqrt(s1^2 / n1 + s2^2 / n2)             # Welch standard error
welch_df <- (s1^2/n1 + s2^2/n2)^2 /
  ((s1^2/n1)^2/(n1 - 1) + (s2^2/n2)^2/(n2 - 1))    # Welch-Satterthwaite df
tcrit <- qt(0.975, welch_df)
ci_lo <- (m1 - m2) - tcrit * se_diff
ci_hi <- (m1 - m2) + tcrit * se_diff
cat(sprintf("\nBy hand: SE = %.4f | df = %.1f | t* = %.3f | CI [%.4f, %.4f]\n",
            se_diff, welch_df, tcrit, ci_lo, ci_hi))

# =====================================================================
# 5. FIGURE 1 — Central Limit Theorem simulation
#    Population = the REAL, right-skewed LPI distribution (n = 2368).
#    Draw many samples at n = 5, 30, 100; plot the sampling
#    distribution of the sample mean at each size.
# =====================================================================
set.seed(2026)                         # reproducibility
pop  <- afro$LPI[!is.na(afro$LPI)]     # the real population of scores
mu   <- mean(pop); sigma <- sd(pop)
Nrep <- 5000                           # number of samples per size
sizes <- c(5, 30, 100)

sampling_means <- lapply(sizes, function(nn)
  replicate(Nrep, mean(sample(pop, nn, replace = TRUE))))
names(sampling_means) <- sizes

png(file.path(FIGDIR, "fig07_1_clt_simulation.png"),
    width = 1600, height = 1300, res = 170)
op <- par(mfrow = c(2, 2), mar = c(4, 4, 3, 1))

# Panel A: the population itself
hist(pop, breaks = 40, col = "grey75", border = "white", freq = FALSE,
     main = "(a) Population: real LPI scores",
     xlab = "Lived Poverty Index (0-4)")
abline(v = mu, col = "firebrick", lwd = 2)
legend("topright", bty = "n", cex = 0.8,
       legend = sprintf("mean = %.3f\nSD = %.3f\nright-skewed", mu, sigma))

# Panels B-D: sampling distribution of the mean at each n
labs <- c("(b)", "(c)", "(d)")
for (i in seq_along(sizes)) {
  nn <- sizes[i]; sm <- sampling_means[[as.character(nn)]]
  hist(sm, breaks = 40, col = "steelblue3", border = "white", freq = FALSE,
       main = sprintf("%s Sampling dist. of mean, n = %d", labs[i], nn),
       xlab = "Sample mean of LPI", xlim = range(unlist(sampling_means)))
  # theoretical normal curve predicted by the CLT
  se_theory <- sigma / sqrt(nn)
  curve(dnorm(x, mu, se_theory), add = TRUE, col = "firebrick", lwd = 2)
  abline(v = mu, col = "firebrick", lty = 2)
  legend("topright", bty = "n", cex = 0.75,
         legend = sprintf("obs SE = %.3f\nCLT SE = %.3f",
                          sd(sm), se_theory))
}
par(op); dev.off()

cat("\n--- CLT simulation: observed vs CLT-predicted standard error ---\n")
for (nn in sizes) {
  sm <- sampling_means[[as.character(nn)]]
  cat(sprintf("n = %3d : obs SE = %.4f | CLT SE (sigma/sqrt n) = %.4f | mean of means = %.4f\n",
              nn, sd(sm), sigma / sqrt(nn), mean(sm)))
}

# =====================================================================
# 6. FIGURE 2 — The test visualised
#    (a) LPI densities for the two groups with group means
#    (b) the null t-distribution with the observed t in the tail
# =====================================================================
png(file.path(FIGDIR, "fig07_2_ttest_sampling.png"),
    width = 1600, height = 700, res = 170)
op <- par(mfrow = c(1, 2), mar = c(4, 4, 3, 1))

# Panel A: the two group distributions
du <- density(d$LPI[d$URBRUR == "Urban"])
dr <- density(d$LPI[d$URBRUR == "Rural"])
plot(dr, col = "firebrick", lwd = 2, main = "(a) LPI by residence",
     xlab = "Lived Poverty Index (0-4)", ylim = c(0, max(du$y, dr$y)))
lines(du, col = "steelblue3", lwd = 2)
abline(v = m1, col = "steelblue3", lty = 2)
abline(v = m2, col = "firebrick", lty = 2)
legend("topright", bty = "n", cex = 0.8, lwd = 2,
       col = c("steelblue3", "firebrick"),
       legend = c(sprintf("Urban mean = %.3f", m1),
                  sprintf("Rural mean = %.3f", m2)))

# Panel B: null sampling distribution of t with observed value
tobs <- as.numeric(tt$statistic); dfw <- as.numeric(tt$parameter)
curve(dt(x, dfw), from = -11, to = 11, n = 1000, lwd = 2,
      main = "(b) Null distribution of t, with observed t",
      xlab = "t", ylab = "density")
# two-tailed 5% rejection regions
tc <- qt(0.975, dfw)
xx <- seq(-11, -tc, length.out = 200)
polygon(c(xx, rev(xx)), c(dt(xx, dfw), rep(0, length(xx))),
        col = adjustcolor("grey50", 0.5), border = NA)
xx <- seq(tc, 11, length.out = 200)
polygon(c(xx, rev(xx)), c(dt(xx, dfw), rep(0, length(xx))),
        col = adjustcolor("grey50", 0.5), border = NA)
abline(v = tobs, col = "firebrick", lwd = 2)
text(tobs, 0.15, sprintf("observed t = %.2f", tobs),
     pos = 4, col = "firebrick", cex = 0.85)
par(op); dev.off()

cat("\nFigures written to:", FIGDIR, "\n")

# ---------------------------------------------------------------------
# 7. (Optional) Power demonstration for Section 3.1
#    How power of the two-sample t-test changes with per-group n,
#    holding the observed effect fixed (delta = |m1 - m2|, sd = pooled).
# ---------------------------------------------------------------------
cat("\n--- Power vs per-group n (observed effect: delta = |m1-m2|, sd = pooled) ---\n")
delta_obs <- abs(m1 - m2)
for (nn in c(20, 50, 100)) {
  pw <- power.t.test(n = nn, delta = delta_obs, sd = sp, sig.level = 0.05)$power
  cat(sprintf("n per group = %4d : power = %.4f\n", nn, pw))
}
n_harm <- 2 / (1/n1 + 1/n2)            # harmonic-mean group size of the real data
pw_real <- power.t.test(n = n_harm, delta = delta_obs, sd = sp, sig.level = 0.05)$power
cat(sprintf("realised (harmonic n = %.0f per group) : power = %.6f\n", n_harm, pw_real))

cat("Done.\n")
