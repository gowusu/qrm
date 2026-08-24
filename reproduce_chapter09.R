# =====================================================================
# reproduce_chapter09.R
# Chapter 9 - Multiple Linear Regression; Logistic Regression
#             (Binary and Multinomial)
# Quantitative Research Methods: A Practical Guide with R and SPSS
# Dr. George Owusu, Department of Geography and Resource Development,
# University of Ghana. v1.0  2026-07-26
#
# Runs every analysis and regenerates every figure reported in
# chapter09_manual.md. Data: the Gapminder dataset (gapminder R
# package; Gapminder Foundation, CC-BY 4.0). Primary analysis is the
# 2007 cross-section of 142 independent countries.
#
# Usage:
#   & "C:/Program Files/R/R-4.6.0/bin/Rscript.exe" reproduce_chapter09.R
# =====================================================================

## ---- 0. Setup -------------------------------------------------------
options(width = 100)
set.seed(2026)   # only the VIF-demonstration near-duplicate uses RNG

fig_dir <- file.path("figures", "ch09")
if (!dir.exists(fig_dir)) dir.create(fig_dir, recursive = TRUE)

suppressMessages(library(gapminder)) # provides the dataset
suppressMessages(library(car))       # vif()
suppressMessages(library(nnet))      # multinom()
suppressMessages(library(ggplot2))   # annotated non-linear plot

# Greyscale-safe drawing constants: figures must read clearly in B&W.
# Distinct grey shades + line types are used instead of hue.
col_pts  <- "grey45"   # data points
col_line <- "black"    # primary fitted line
lty_lin  <- 1          # solid  = linear fit
lty_log  <- 2          # dashed = log / non-linear fit

## ---- 1. Load data and build the 2007 cross-section ------------------
cat("\n\n########## SECTION 2: GETTING THE DATA ##########\n")
d <- as.data.frame(gapminder::gapminder)
cat("\n==== FULL PANEL DIMENSIONS ====\n"); print(dim(d))
cat("\n==== NAMES ====\n"); print(names(d))

d07 <- subset(d, year == 2007)
d07 <- droplevels(d07)
cat("\n==== 2007 CROSS-SECTION: n ====\n"); print(nrow(d07))
cat("\n==== continents in 2007 ====\n"); print(table(d07$continent))
cat("\n==== HEAD (2007) ====\n")
print(head(d07))
cat("\n==== SUMMARY (2007 analysis vars) ====\n")
print(summary(d07[c("lifeExp", "gdpPercap", "pop")]))

# Export the 2007 cross-section for the SPSS parallel track
write.csv(d07, "gapminder_2007.csv", row.names = FALSE)
cat("\n(wrote gapminder_2007.csv for the SPSS section)\n")

## ---- 2. Simple linear regression -----------------------------------
cat("\n\n########## SECTION 3: SIMPLE LINEAR REGRESSION ##########\n")
m1 <- lm(lifeExp ~ gdpPercap, data = d07)
cat("\n---- summary(m1): lifeExp ~ gdpPercap ----\n")
print(summary(m1))
cat("\n---- confint(m1) ----\n"); print(confint(m1))
cat("\n---- correlation lifeExp vs raw gdpPercap ----\n")
print(round(cor(d07$lifeExp, d07$gdpPercap), 4))

# Scatter with fitted line
png(file.path(fig_dir, "fig1_scatter_life_gdp.png"),
    width = 1600, height = 1200, res = 200)
plot(d07$gdpPercap, d07$lifeExp,
     xlab = "GDP per capita (US$, 2007)",
     ylab = "Life expectancy (years)",
     main = "",   # no on-image title; the Word caption carries the number
     pch = 19, col = col_pts)
abline(m1, col = col_line, lwd = 2, lty = lty_lin)
dev.off()

# Diagnostic plots
png(file.path(fig_dir, "fig2_diagnostics_m1.png"),
    width = 1800, height = 1400, res = 200)
par(mfrow = c(2, 2))
plot(m1)
par(mfrow = c(1, 1))
dev.off()

## ---- 3. Multiple linear regression ---------------------------------
cat("\n\n########## SECTION 4: MULTIPLE LINEAR REGRESSION ##########\n")
m2 <- lm(lifeExp ~ log(gdpPercap) + log(pop), data = d07)
cat("\n---- summary(m2): lifeExp ~ log(gdpPercap) + log(pop) ----\n")
print(summary(m2))
cat("\n---- confint(m2) ----\n"); print(confint(m2))

cat("\n---- correlation log(gdpPercap) vs log(pop) ----\n")
print(round(cor(log(d07$gdpPercap), log(d07$pop)), 4))

cat("\n---- car::vif(m2) : the healthy case ----\n")
print(vif(m2))

# VIF DEMONSTRATION: add a deliberately near-duplicate predictor
# (log GDP rescaled + tiny noise) to show what collinearity does.
d07$logGDP_dup <- 2 * log(d07$gdpPercap) + 5 + rnorm(nrow(d07), 0, 0.05)
cat("\n---- correlation log(gdpPercap) vs constructed near-duplicate ----\n")
print(round(cor(log(d07$gdpPercap), d07$logGDP_dup), 5))
m2_demo <- lm(lifeExp ~ log(gdpPercap) + log(pop) + logGDP_dup, data = d07)
cat("\n---- summary(m2_demo): with near-duplicate predictor ----\n")
print(summary(m2_demo))
cat("\n---- car::vif(m2_demo) : the INFLATED case (demonstration) ----\n")
print(vif(m2_demo))

# Pairs plot
png(file.path(fig_dir, "fig3_pairs_predictors.png"),
    width = 1800, height = 1600, res = 200)
pairs(d07[c("lifeExp", "gdpPercap", "pop")],
      pch = 19, col = col_pts,
      main = "")   # no on-image title; the Word caption carries the number
dev.off()

## ---- 3b. Standardized (beta) coefficients (Section 9.4.6) -----------
cat("\n---- standardized vs unstandardized coefficients (m2) ----\n")
cat("unstandardized:\n"); print(round(coef(m2), 4))
d07$z_life <- as.numeric(scale(d07$lifeExp))
d07$z_lgdp <- as.numeric(scale(log(d07$gdpPercap)))
d07$z_lpop <- as.numeric(scale(log(d07$pop)))
m2z <- lm(z_life ~ z_lgdp + z_lpop, data = d07)
cat("standardized (beta):\n"); print(round(coef(m2z), 4))

## ---- 4. Non-linear / transformation --------------------------------
cat("\n\n########## SECTION 5: NON-LINEAR / TRANSFORMATION ##########\n")
m_lin  <- lm(lifeExp ~ gdpPercap,      data = d07)   # == m1
m_log  <- lm(lifeExp ~ log(gdpPercap), data = d07)
cat("\n---- summary(m_log): lifeExp ~ log(gdpPercap) ----\n")
print(summary(m_log))
cat("\n---- correlation lifeExp vs log(gdpPercap) ----\n")
print(round(cor(d07$lifeExp, log(d07$gdpPercap)), 4))
cat("\n---- R^2: raw-scale vs log-predictor (same response) ----\n")
cat("raw gdpPercap R^2 =", round(summary(m_lin)$r.squared, 4),
    "  log(gdpPercap) R^2 =", round(summary(m_log)$r.squared, 4), "\n")
cat("\n---- AIC comparison (same response = lifeExp) ----\n")
print(AIC(m_lin, m_log))

# quadratic for the overfitting caution
m_poly <- lm(lifeExp ~ poly(gdpPercap, 2), data = d07)
cat("\n---- summary(m_poly): quadratic in raw gdpPercap ----\n")
print(summary(m_poly))

png(file.path(fig_dir, "fig4_transformation.png"),
    width = 1800, height = 900, res = 200)
par(mfrow = c(1, 2))
plot(d07$gdpPercap, d07$lifeExp, pch = 19, col = col_pts,
     xlab = "GDP per capita (US$)", ylab = "Life expectancy",
     main = "Raw scale (curved)")
abline(m_lin, col = col_line, lwd = 2, lty = lty_lin)          # solid = linear
gseq <- seq(min(d07$gdpPercap), max(d07$gdpPercap), length.out = 300)
lines(gseq, predict(m_log, newdata = data.frame(gdpPercap = gseq)),
      col = col_line, lwd = 2, lty = lty_log)                  # dashed = log fit
legend("bottomright", c("linear", "log fit"),
       col = col_line, lwd = 2, lty = c(lty_lin, lty_log), bty = "n", cex = 0.8)
plot(log(d07$gdpPercap), d07$lifeExp, pch = 19, col = col_pts,
     xlab = "log(GDP per capita)", ylab = "Life expectancy",
     main = "Log scale (straightened)")
abline(m_log, col = col_line, lwd = 2, lty = lty_log)
par(mfrow = c(1, 1))
dev.off()

## ---- 4b. nls() fit + annotated non-linear ggplot (Section 9.5.5) ----
cat("\n---- nls(): non-linear least squares, same log-linear form ----\n")
nlfit <- nls(lifeExp ~ a + b * log(gdpPercap), data = d07,
             start = list(a = 5, b = 7))
print(round(coef(nlfit), 4))

# Annotate the fitted equation directly onto the life-exp vs GDP scatter.
b_log <- coef(m_log)
eqn <- sprintf("lifeExp = %.2f + %.2f log(gdpPercap)   (R^2 = %.2f)",
               b_log[1], b_log[2], summary(m_log)$r.squared)
p_nl <- ggplot(d07, aes(gdpPercap, lifeExp)) +
  geom_point(shape = 16, colour = col_pts, size = 2) +
  stat_smooth(method = "lm", formula = y ~ log(x), se = FALSE,
              colour = col_line, linewidth = 1, linetype = "solid") +
  # Anchor the equation to the empty lower-right corner, right-aligned, so the
  # full label (including the R^2 term) stays inside the panel and is not clipped.
  annotate("text", x = max(d07$gdpPercap), y = 43, label = eqn,
           hjust = 1, size = 4) +
  labs(x = "GDP per capita (US$, 2007)", y = "Life expectancy (years)") +
  theme_bw()
ggsave(file.path(fig_dir, "fig5_nonlinear_annotated.png"),
       p_nl, width = 8, height = 6, dpi = 200)

## ---- 5. Binary logistic regression ---------------------------------
cat("\n\n########## SECTION 6: BINARY LOGISTIC REGRESSION ##########\n")
d07$high <- as.integer(d07$lifeExp >= 70)
cat("\n---- constructed binary outcome (lifeExp >= 70) ----\n")
print(table(high = d07$high))

# Model with log(gdpPercap) only, then + continent
cat("\n---- continent x high (checks for separation) ----\n")
print(table(continent = d07$continent, high = d07$high))

m4a <- glm(high ~ log(gdpPercap), family = binomial, data = d07)
cat("\n---- summary(m4a): high ~ log(gdpPercap) ----\n")
print(summary(m4a))
cat("\n---- odds ratio exp(coef) with 95% CI (m4a) ----\n")
print(round(cbind(OR = exp(coef(m4a)), exp(confint(m4a))), 4))

m4 <- glm(high ~ log(gdpPercap) + continent, family = binomial, data = d07)
cat("\n---- summary(m4): high ~ log(gdpPercap) + continent ----\n")
print(summary(m4))

cat("\n---- odds ratios exp(coef) with 95% CI (m4) ----\n")
or_tab <- cbind(OR = exp(coef(m4)), exp(confint(m4)))
print(round(or_tab, 4))

# Confusion matrix at 0.5 threshold (m4)
p_hat <- predict(m4, type = "response")
pred_class <- as.integer(p_hat > 0.5)
cm <- table(Predicted = pred_class, Actual = d07$high)
cat("\n---- confusion matrix (threshold 0.5, m4) ----\n")
print(cm)
acc <- sum(diag(cm)) / sum(cm)
cat("\naccuracy:", round(acc, 4), "\n")

# AIC comparisons
m_null <- glm(high ~ 1, family = binomial, data = d07)
cat("\n---- AIC: null vs logGDP-only vs full(+continent) ----\n")
print(AIC(m_null, m4a, m4))

# McFadden pseudo-R^2 for the full model
mcf <- 1 - as.numeric(logLik(m4) / logLik(m_null))
cat("\n---- McFadden pseudo-R^2 (m4) ----\n"); print(round(mcf, 4))
mcf_a <- 1 - as.numeric(logLik(m4a) / logLik(m_null))
cat("---- McFadden pseudo-R^2 (m4a, logGDP only) ----\n"); print(round(mcf_a, 4))

# ROC AUC via rank identity AUC = U / (n1 * n0), full model
y <- d07$high; n1 <- sum(y == 1); n0 <- sum(y == 0)
U <- sum(rank(p_hat)[y == 1]) - n1 * (n1 + 1) / 2
auc <- U / (n1 * n0)
cat("\n---- ROC AUC (rank identity, m4) ----\n"); print(round(auc, 4))
# AUC for the logGDP-only model too
p_hat_a <- predict(m4a, type = "response")
Ua <- sum(rank(p_hat_a)[y == 1]) - n1 * (n1 + 1) / 2
cat("---- ROC AUC (m4a, logGDP only) ----\n"); print(round(Ua / (n1 * n0), 4))

# Fitted probability curve over log(gdpPercap) (continent = Africa ref)
png(file.path(fig_dir, "fig6_logistic_curve.png"),
    width = 1600, height = 1200, res = 200)
gseq2 <- seq(min(d07$gdpPercap), max(d07$gdpPercap), length.out = 300)
pp <- predict(m4a, newdata = data.frame(gdpPercap = gseq2), type = "response")
plot(log(d07$gdpPercap), d07$high, pch = 19, col = col_pts,
     xlab = "log(GDP per capita)", ylab = "P(life expectancy >= 70)",
     main = "")   # no on-image title; the Word caption carries the number
lines(log(gseq2), pp, col = col_line, lwd = 2, lty = lty_lin)
abline(h = 0.5, lty = 3)
dev.off()

## ---- 6. Multinomial logistic regression ----------------------------
cat("\n\n########## SECTION 7: MULTINOMIAL LOGISTIC REGRESSION ##########\n")
# Drop Oceania (n = 2) -> 4 natural, unordered continent categories
d07m <- droplevels(subset(d07, continent != "Oceania"))
cat("\n---- continent categories after dropping Oceania ----\n")
print(table(d07m$continent))
cat("n =", nrow(d07m), "\n")

m5 <- multinom(continent ~ lifeExp + log(gdpPercap), data = d07m, trace = FALSE)
cat("\n---- summary(m5) ----\n")
print(summary(m5))

# z tests / p-values
z <- summary(m5)$coefficients / summary(m5)$standard.errors
pv <- 2 * (1 - pnorm(abs(z)))
cat("\n---- z statistics ----\n"); print(round(z, 4))
cat("\n---- p-values ----\n"); print(round(pv, 4))

cat("\n---- relative risk ratios exp(coef) ----\n")
print(round(exp(coef(m5)), 4))

# classification accuracy
pred_m5 <- predict(m5)
cm5 <- table(Predicted = pred_m5, Actual = d07m$continent)
cat("\n---- multinomial confusion matrix ----\n")
print(cm5)
cat("\naccuracy:", round(sum(diag(cm5)) / sum(cm5), 4), "\n")

# AIC vs intercept-only multinomial
m5_null <- multinom(continent ~ 1, data = d07m, trace = FALSE)
cat("\n---- AIC: full vs intercept-only multinomial ----\n")
print(AIC(m5, m5_null))

## ---- 7. Large-n extension: full panel (Section 8b) ------------------
cat("\n\n########## SECTION 8b: LARGE-N PANEL EXTENSION ##########\n")
cat("\nFull panel n =", nrow(d), " (all country-years)\n")
cat("Distinct countries =", length(unique(d$country)),
    "; years each =", nrow(d) / length(unique(d$country)), "\n")
m_panel <- lm(lifeExp ~ log(gdpPercap) + log(pop), data = d)
cat("\n---- summary(m_panel): SAME model on all 1704 rows ----\n")
print(summary(m_panel))
cat("\nNOTE: this pools 12 observations per country -> residuals are NOT\n")
cat("independent (same country repeated). Panel / clustered-SE methods\n")
cat("are the proper tool; reported here only to show conclusions persist\n")
cat("at larger n. See Section 8b of the chapter.\n")

## ---- 8. Session info ------------------------------------------------
cat("\n\n==== SESSION INFO ====\n")
print(sessionInfo())
cat("\nDONE.\n")
