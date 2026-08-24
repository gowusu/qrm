# reproduce_chapter11.R
# Reproduces every number, table, and figure in Chapter 11 —
# "Factor Analysis" — of
# "Quantitative Research Methods: A Practical Guide with R and SPSS".
#
# Usage:
#   setwd("/path/to/qrm")
#   source("reproduce_chapter11.R")
#
# This chapter is DELIBERATELY independent of the qrfactor package and the
# African freshwater dataset. It uses ONLY base R + psych + GPArotation on the
# Afrobarometer Round 9 Ghana trust battery (17 items, Q37...). It never loads
# qrfactor and never reads Africanfreshwater.csv. See master brief, standing
# rule 3 and the Chapter 11 brief's independence requirement.
#
# Depends on the shared cleaning script afro_prep.R, which loads the
# Afrobarometer Round 9 Ghana .sav and builds the cleaned `afro` data frame.

QRM_DIR <- getwd()
setwd(QRM_DIR)

suppressMessages({
  library(haven)
  library(psych)
  library(GPArotation)   # oblique (oblimin) rotation support for psych::fa()
})

stopifnot(!"qrfactor" %in% loadedNamespaces())   # independence guarantee

source("afro_prep.R")   # builds `afro` and `afro_raw`

fig_dir <- file.path(QRM_DIR, "figures", "ch11")
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

rule <- function(txt) cat("\n\n========== ", txt, " ==========\n")

set.seed(42)   # for reproducible fa.parallel simulation

# ---------------------------------------------------------------------------
rule("2. The 17 trust items and their missing-code counts")

trust_items <- c("Q37A","Q37B","Q37C","Q37D","Q37D1_GHA","Q37E","Q37F","Q37G",
                 "Q37H","Q37I","Q37J","Q37K","Q37L_GHA","Q37M_GHA","Q37N_GHA",
                 "Q37O_GHA","Q37P_GHA")

trust_labels <- c(
  Q37A      = "President",
  Q37B      = "Parliament",
  Q37C      = "Electoral Commission",
  Q37D      = "Local govt council",
  Q37D1_GHA = "MMDCE",
  Q37E      = "Ruling party",
  Q37F      = "Opposition parties",
  Q37G      = "Police",
  Q37H      = "Army",
  Q37I      = "Courts",
  Q37J      = "Traditional leaders",
  Q37K      = "Religious leaders",
  Q37L_GHA  = "Ghana Revenue Authority",
  Q37M_GHA  = "Govt information",
  Q37N_GHA  = "Public media",
  Q37O_GHA  = "Private media",
  Q37P_GHA  = "Social media")

cat("Raw dimensions of the released file:\n"); print(dim(afro_raw))
cat("\nMissing-code counts (8/9/-1) per trust item (before recode to NA):\n")
for (v in trust_items) {
  raw <- as.numeric(afro_raw[[v]])
  ncode <- sum(raw %in% c(8, 9, -1))
  cat(sprintf("%-10s %-24s : %4d recoded to NA\n", v, trust_labels[[v]], ncode))
}

# Build the analysis matrix (cleaned items already in `afro`)
trust <- afro[, trust_items]
colnames(trust) <- trust_items

cat("\nRaw Q37A value counts (0-3 plus missing codes):\n")
print(table(as.numeric(afro_raw$Q37A), useNA = "ifany"))

# ---------------------------------------------------------------------------
rule("2.1 Listwise complete-case sample size")
n_full     <- nrow(trust)
complete   <- complete.cases(trust)
n_complete <- sum(complete)
cat(sprintf("Rows in released file          : %d\n", n_full))
cat(sprintf("Complete cases (all 17 items)  : %d\n", n_complete))
cat(sprintf("Dropped to missingness         : %d (%.1f%%)\n",
            n_full - n_complete, 100 * (n_full - n_complete) / n_full))

trust_cc <- trust[complete, ]   # listwise-deleted matrix used throughout

cat("\nItem descriptives on the complete-case matrix:\n")
print(round(describe(trust_cc)[, c("n","mean","sd","median","min","max","skew")], 2))

# ---------------------------------------------------------------------------
rule("3.1 Correlation matrix")
R <- cor(trust_cc)
cat("Correlation matrix (rounded, 2 dp):\n")
print(round(R, 2))
cat(sprintf("\nMean off-diagonal correlation      : %.3f\n",
            mean(R[lower.tri(R)])))
cat(sprintf("Min / Max off-diagonal correlation : %.3f / %.3f\n",
            min(R[lower.tri(R)]), max(R[lower.tri(R)])))

# Figure 1: correlation heatmap (17x17)
png(file.path(fig_dir, "fig11-1_corr_heatmap.png"),
    width = 1700, height = 1550, res = 200)
op <- par(mar = c(8.5, 8.5, 3.0, 1.0))
ord <- 1:length(trust_items)
# Perceptually uniform viridis palette: monotone in lightness, so the heatmap
# reads correctly in colour AND in greyscale. All correlations are positive
# (0.24-0.83, diagonal 1), so a 0-1 sequential scale is the honest choice.
pal <- hcl.colors(101, palette = "Viridis")
image(x = seq_along(trust_items), y = seq_along(trust_items),
      z = t(R[rev(ord), ord]), col = pal, zlim = c(0, 1),
      axes = FALSE, xlab = "", ylab = "",
      main = "")   # no on-image title; the Word caption carries the number
labs <- paste0(trust_items, " (", trust_labels[trust_items], ")")
axis(1, at = seq_along(trust_items), labels = labs, las = 2, cex.axis = 0.55)
axis(2, at = seq_along(trust_items), labels = rev(labs), las = 2, cex.axis = 0.55)
box()
# colour key
par(op); dev.off()
cat("Saved figures/ch11/fig11-1_corr_heatmap.png\n")

# ---------------------------------------------------------------------------
rule("3.2 Kaiser-Meyer-Olkin (KMO) measure of sampling adequacy")
kmo <- KMO(R)
cat(sprintf("Overall KMO (MSA) = %.3f\n", kmo$MSA))
cat("\nPer-item MSA:\n")
print(round(sort(kmo$MSAi), 3))

# ---------------------------------------------------------------------------
rule("3.3 Bartlett's test of sphericity (HYPOTHESIS TEST)")
# H0: the population correlation matrix is an identity matrix (all off-diagonal
#     correlations = 0; items unrelated; factor analysis inappropriate).
# H1: it is not an identity matrix (items are correlated).
bart <- cortest.bartlett(R, n = n_complete)
cat(sprintf("Chi-square = %.1f\n", bart$chisq))
cat(sprintf("df         = %d\n",  bart$df))
cat(sprintf("p-value    = %.3g\n", bart$p.value))

# ---------------------------------------------------------------------------
rule("4.1 Eigenvalues and the Kaiser rule (> 1)")
ev <- eigen(R)$values
cat("Eigenvalues of the 17x17 correlation matrix:\n")
print(round(ev, 3))
cat(sprintf("\nNumber of eigenvalues > 1 (Kaiser rule): %d\n", sum(ev > 1)))
cat(sprintf("Variance captured by component 1: %.1f%%\n", 100 * ev[1] / sum(ev)))
cat(sprintf("Cumulative variance, first 4 components: %.1f%%\n",
            100 * sum(ev[1:4]) / sum(ev)))

# ---------------------------------------------------------------------------
rule("4.2 Scree plot + parallel analysis (Figure 2)")
# Run the parallel analysis silently, then draw a custom greyscale-safe scree
# plot: distinct LINE TYPES (solid vs dashed), point shapes (filled circle vs
# open triangle) and grey shades so the two curves separate in B&W and colour.
fp <- fa.parallel(trust_cc, fa = "fa", fm = "ml", n.iter = 100, plot = FALSE)

png(file.path(fig_dir, "fig11-2_scree_parallel.png"),
    width = 1700, height = 1150, res = 200)
op <- par(mar = c(4.6, 4.6, 3.2, 1.2))
obs <- fp$fa.values          # observed factor eigenvalues
sim <- fp$fa.sim             # mean eigenvalues of simulated random data
kx  <- seq_along(obs)
plot(kx, obs, type = "b", pch = 16, lty = 1, lwd = 2, col = "grey15",
     ylim = range(0, obs, sim), xlab = "Factor number", ylab = "Eigenvalue",
     main = "")   # no on-image title; the Word caption carries the number
lines(kx, sim, type = "b", pch = 2, lty = 2, lwd = 2, col = "grey55")
abline(h = 0, col = "grey80")
legend("topright", bty = "n", lwd = 2, lty = c(1, 2), pch = c(16, 2),
       col = c("grey15", "grey55"),
       legend = c("Actual data (FA eigenvalues)",
                  "Simulated random data (parallel analysis)"))
par(op); dev.off()
cat("Saved figures/ch11/fig11-2_scree_parallel.png\n")
cat(sprintf("\nParallel analysis suggests number of FACTORS = %d\n", fp$nfact))
cat(sprintf("Parallel analysis suggests number of COMPONENTS = %d\n", fp$ncomp))

# ---------------------------------------------------------------------------
rule("4.3 Model-fit comparison across 3, 4, 5 factors (informs the decision)")
fa3 <- fa(trust_cc, nfactors = 3, fm = "ml", rotate = "oblimin")
fa4 <- fa(trust_cc, nfactors = 4, fm = "ml", rotate = "oblimin")
fa5 <- fa(trust_cc, nfactors = 5, fm = "ml", rotate = "oblimin")
cat(sprintf("3-factor: TLI = %.3f, RMSEA = %.3f, BIC = %.1f, cum.var = %.1f%%\n",
            fa3$TLI, fa3$RMSEA[1], fa3$BIC, 100*max(fa3$Vaccounted[3,])))
cat(sprintf("4-factor: TLI = %.3f, RMSEA = %.3f, BIC = %.1f, cum.var = %.1f%%\n",
            fa4$TLI, fa4$RMSEA[1], fa4$BIC, 100*max(fa4$Vaccounted[3,])))
cat(sprintf("5-factor: TLI = %.3f, RMSEA = %.3f, BIC = %.1f, cum.var = %.1f%%\n",
            fa5$TLI, fa5$RMSEA[1], fa5$BIC, 100*max(fa5$Vaccounted[3,])))
cat("\nDECISION: retain 5 factors. Parallel analysis suggests 5; fit indices\n")
cat("improve monotonically and clearly favour 5 (lowest BIC, RMSEA < 0.05,\n")
cat("TLI ~ 0.97); and the 5-factor solution is fully interpretable with no\n")
cat("degenerate single-item factor. Kaiser's rule (3) is retained as the more\n")
cat("conservative alternative and discussed honestly in the prose.\n")

# ---------------------------------------------------------------------------
rule("5. Extraction (ML) + oblique rotation (oblimin), 5 factors [RETAINED]")
set.seed(42)                     # stable ML labels for the retained solution
faR <- fa(trust_cc, nfactors = 5, fm = "ml", rotate = "oblimin")
L    <- unclass(faR$loadings)
fnames <- colnames(L)            # psych's factor labels (order/label is arbitrary)
cat("Factor loadings (pattern matrix), 5-factor ML/oblimin, sorted, cutoff .30:\n")
print(faR$loadings, cutoff = 0.30, sort = TRUE)

cat("\nFull pattern matrix (rounded 2dp, no cutoff):\n")
print(round(L, 2))

cat("\nFactor intercorrelations (Phi) - justify oblique rotation:\n")
print(round(faR$Phi, 3))
cat(sprintf("Phi off-diagonal range: %.3f to %.3f\n",
            min(faR$Phi[lower.tri(faR$Phi)]), max(faR$Phi[lower.tri(faR$Phi)])))

cat("\nProportion of variance explained (from fa object):\n")
print(round(faR$Vaccounted, 3))

cat("\nCommunalities (h2) and uniquenesses (u2):\n")
print(round(data.frame(h2 = faR$communality, u2 = faR$uniqueness), 3))

# ---------------------------------------------------------------------------
rule("6. Naming factors from the loading pattern")
# Assign each item to the factor on which it loads highest (|loading|)
best <- apply(abs(L), 1, which.max)
# psych's ML labels permute between runs, so name each factor by its dominant
# (highest-loading) item rather than by the arbitrary ML label string. A
# content group is defined for ALL 17 items so no factor's top item is unmapped.
signature_name <- c(
  Q37N_GHA  = "Media & information sources",
  Q37O_GHA  = "Media & information sources",
  Q37M_GHA  = "Media & information sources",
  Q37P_GHA  = "Media & information sources",
  Q37D      = "Local government & sub-national authorities",
  Q37D1_GHA = "Local government & sub-national authorities",
  Q37A      = "Executive & ruling establishment",
  Q37E      = "Executive & ruling establishment",
  Q37B      = "Executive & ruling establishment",
  Q37C      = "Executive & ruling establishment",
  Q37F      = "Executive & ruling establishment",
  Q37J      = "Traditional & religious authority",
  Q37K      = "Traditional & religious authority",
  Q37I      = "Coercive & legal institutions (rule of law)",
  Q37G      = "Coercive & legal institutions (rule of law)",
  Q37H      = "Coercive & legal institutions (rule of law)",
  Q37L_GHA  = "Coercive & legal institutions (rule of law)")
factor_of <- character(length(fnames)); names(factor_of) <- fnames
for (k in seq_along(fnames)) {
  fn <- fnames[k]
  items_k <- trust_items[best == k]
  top_item <- items_k[which.max(abs(L[items_k, k]))]
  nm <- signature_name[[top_item]]
  factor_of[fn] <- nm
  cat(sprintf("\n%s = %s :\n", fn, nm))
  for (it in items_k)
    cat(sprintf("   %-10s %-24s loading = %+.2f\n",
                it, trust_labels[[it]], L[it, k]))
}
cat("\nNotable cross-loadings (any |loading| >= .30 on a 2nd factor):\n")
for (it in trust_items) {
  hi <- sort(abs(L[it, ]), decreasing = TRUE)
  if (length(hi) >= 2 && hi[2] >= 0.30)
    cat(sprintf("   %-10s %-24s: %s\n", it, trust_labels[[it]],
                paste(sprintf("%s=%+.2f", names(hi)[1:2],
                              L[it, names(hi)[1:2]]), collapse = ", ")))
}

# Identify the media/information factor BY CONTENT (its label may be any MLk).
media_fac <- names(factor_of)[factor_of == "Media & information sources"][1]
cat(sprintf("\nFactor carrying the media/information items: %s\n", media_fac))

# ---------------------------------------------------------------------------
rule("7. Factor scores (Figure 3 = histogram of Factor ML1 = media/information)")
scores <- faR$scores
cat("Head of factor-score matrix:\n"); print(round(head(scores), 3))
cat("\nSummary of each factor score:\n"); print(round(apply(scores, 2, summary), 3))
cat("\nSD of each factor score:\n"); print(round(apply(scores, 2, sd), 3))
cat("\nCorrelations among the estimated factor scores:\n")
print(round(cor(scores), 3))

png(file.path(fig_dir, "fig11-3_score_hist.png"),
    width = 1600, height = 1100, res = 200)
op <- par(mar = c(4.6, 4.6, 3.2, 1.2))
# Single-hue grey fill + black dashed mean line: reads identically in B&W.
hist(scores[, media_fac], breaks = 30, col = "grey70", border = "grey30",
     main = "",   # no on-image title; the Word caption carries the number
     xlab = "Estimated factor score (standardised, mean 0, SD ~ 1)",
     ylab = "Number of respondents")
abline(v = mean(scores[, media_fac]), col = "black", lwd = 2, lty = 2)
legend("topright", bty = "n", lty = 2, lwd = 2, col = "black", legend = "Mean = 0")
par(op); dev.off()
cat("Saved figures/ch11/fig11-3_score_hist.png\n")

# ---------------------------------------------------------------------------
rule("8. Reliability: Cronbach's alpha per retained factor")
# Group items by highest loading (data-driven), then alpha each group of >=2
for (k in seq_along(fnames)) {
  fn <- fnames[k]
  items_k <- trust_items[best == k]
  if (length(items_k) >= 2) {
    a <- psych::alpha(trust_cc[, items_k], warnings = FALSE)
    cat(sprintf("\n%s (%s)\n   items: %s\n   raw_alpha = %.3f\n",
                fn, factor_of[[fn]], paste(items_k, collapse = ", "),
                a$total$raw_alpha))
  } else {
    cat(sprintf("\n%s has only %d item(s) - alpha not defined\n",
                fn, length(items_k)))
  }
}

rule("DONE - every figure written to figures/ch11/, no qrfactor loaded")
cat("Loaded namespaces include qrfactor? ",
    "qrfactor" %in% loadedNamespaces(), "\n")
