# reproduce_chapter13.R
# Chapter 13 — "The Role of AI in Quantitative Research Methods" of
# "Quantitative Research Methods: A Practical Guide with R and SPSS".
#
# Chapter 13 introduces NO new statistical results of its own: every ground-truth
# number it uses is reproduced by the existing scripts reproduce_chapter06.R,
# reproduce_chapter08.R, and reproduce_chapter10.R. What this script reproduces is
# only the *confirmations* the chapter makes when it checks AI-generated examples
# against real output:
#   (1) that the default (Yates) chisq.test on URBRUR x Q3 gives Ch.8's 0.257 / p=0.612;
#   (2) the REAL warnings and errors the chapter shows AI explaining or catching.
#
# Usage:
#   setwd("/path/to/qrm")
#   source("reproduce_chapter13.R")

QRM_DIR <- getwd()
setwd(QRM_DIR)
suppressMessages(library(haven))
source("afro_prep.R")   # builds cleaned `afro` and raw `afro_raw`

rule <- function(txt) cat("\n\n========== ", txt, " ==========\n")

# ---------------------------------------------------------------------------
rule("Section 2.1 — AI-scaffolded Chi-square code, run for real")
# The default code a "write R code for a chi-square between URBRUR and Q3" prompt
# yields uses chisq.test()'s default Yates correction for a 2x2 table.
urb <- factor(afro$URBRUR, levels = c(1, 2), labels = c("Urban", "Rural"))
dir <- factor(afro$Q3,     levels = c(1, 2), labels = c("Wrong direction", "Right direction"))
tab1 <- table(URBRUR = urb, Q3 = dir)
print(tab1)
cs_default <- chisq.test(tab1)                 # Yates (R default for 2x2)
print(cs_default)
cat(sprintf("Default (Yates): X2 = %.3f, df = %d, p = %.3f\n",
            cs_default$statistic, cs_default$parameter, cs_default$p.value))
cs_nocorr <- chisq.test(tab1, correct = FALSE) # SPSS-Pearson match
cat(sprintf("Uncorrected    : X2 = %.3f, df = %d, p = %.3f\n",
            cs_nocorr$statistic, cs_nocorr$parameter, cs_nocorr$p.value))
cat("Both fail to reject H0 (independence). Matches Chapter 8.\n")

# ---------------------------------------------------------------------------
rule("Section 2.2 — REAL warning: chisq.test on UNCLEANED Q3 (codes 8/9 still in)")
tabraw <- table(URBRUR = as.numeric(afro_raw$URBRUR),
                Q3     = as.numeric(afro_raw$Q3))
cat("Uncleaned cross-tab (note phantom columns 8 = Refused, 9 = Don't know):\n")
print(tabraw)
w <- withCallingHandlers(
  chisq.test(tabraw),
  warning = function(w) { cat("REAL WARNING TEXT:", conditionMessage(w), "\n")
                          invokeRestart("muffleWarning") })
cat(sprintf("Uncleaned (WRONG) result: X2 = %.3f, df = %d, p = %.3f\n",
            w$statistic, w$parameter, w$p.value))
cat("Contrast with the correct df = 1, p = 0.612 above.\n")

# ---------------------------------------------------------------------------
rule("Section 2.2 — REAL hard error: type mismatch feeding a factor to cor()")
err_cor <- tryCatch(cor(afro$LPI, factor(afro$Q4B)),
                    error = function(e) conditionMessage(e))
cat("REAL ERROR TEXT:", err_cor, "\n")

# ---------------------------------------------------------------------------
rule("Section 3.2 — Misapplied test #1: Pearson on nominal codes RUNS (no guardrail)")
cpt <- cor.test(afro$URBRUR, afro$REGION, method = "pearson")
cat(sprintf("cor.test(URBRUR, REGION): r = %.4f, p = %.3g  <-- meaningless (nominal codes)\n",
            cpt$estimate, cpt$p.value))

rule("Section 3.2 — Misapplied test #2: t-test on 16-group REGION IS caught by R")
err_t <- tryCatch(t.test(LPI ~ REGION_lab, data = afro),
                  error = function(e) conditionMessage(e))
cat("REAL ERROR TEXT:", err_t, "\n")

# ---------------------------------------------------------------------------
rule("Section 3.1 / 3.3 — Ground-truth numbers AI drafts are checked against")
m <- lm(LPI ~ Q4B, data = afro)
cat(sprintf("Regression lm(LPI ~ Q4B): slope = %.5f, R^2 = %.4f\n",
            coef(m)[2], summary(m)$r.squared))
av <- aov(LPI ~ REGION_lab, data = afro)
ss <- summary(av)[[1]][, "Sum Sq"]
fv <- summary(av)[[1]][["F value"]][1]
cat(sprintf("ANOVA LPI ~ REGION: F = %.2f, eta^2 = %.4f\n", fv, ss[1] / sum(ss)))
cat(sprintf("LPI: mean = %.4f, SD = %.4f, n = %d\n",
            mean(afro$LPI, na.rm = TRUE), sd(afro$LPI, na.rm = TRUE),
            sum(!is.na(afro$LPI))))

rule("DONE — Chapter 13 confirmations reproduced")
