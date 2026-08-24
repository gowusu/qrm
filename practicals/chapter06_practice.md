# Chapter 6 — Practice

Practise describing a variable, correlating two variables (Pearson and Spearman), fitting a simple regression, and taking a first look at an inferential test — using the Afrobarometer Round 9 Ghana (2023) data.

## Concept checks

1. A variable's **mean is 0.92** and its **median is 0.80**. What does the gap between them tell you about the shape of the distribution, and which direction is the longer tail?

2. Explain in one sentence why the standard-deviation formula divides by $n-1$ rather than $n$.

3. A colleague reports a **coefficient of variation of 86%** for the LPI. What is the coefficient of variation, and what does a value this large say about the variable relative to its own mean?

4. For each pairing, say whether **Pearson's $r$** is strictly appropriate, or whether **Spearman's $\rho$** is the safer choice, and why:
   (a) age in years vs. income in cedis; (b) a 1–5 "satisfaction" rating vs. a 1–7 "trust" rating; (c) region (nominal) vs. LPI.

5. A study reports **$r = -0.23$** between two variables, with **$p = 3\times10^{-30}$**. A reader concludes "the relationship is strong." What is wrong with that conclusion, and how would you correctly describe the strength?

6. In a simple regression of LPI on Q4B, the slope is **−0.141** and $R^2 = 0.054$. State (a) what the slope means in the LPI's own units, and (b) what fraction of the variation in LPI the model leaves unexplained.

7. Why is it that in a **simple** (one-predictor) regression, $R^2$ equals the square of the Pearson correlation, and the model $F$ equals the slope $t$ squared?

8. An analyst writes: "Q4B predicts LPI, so improving how people feel about their living conditions will reduce their material poverty." Identify the inferential error and name the design feature of Afrobarometer Round 9 that makes the claim unsupportable.

9. In the regression of LPI on Q4B the **unstandardized** slope is **−0.1413** and the **standardized** beta is **−0.2316**. (a) Which of the two would you use to *predict* a respondent's LPI from their Q4B rating, and why? (b) Which would you use to *compare* the importance of Q4B against a second predictor measured in different units, and why? (c) Given the standardized beta of −0.2316, what is the Pearson correlation between LPI and Q4B, and how do you know without recomputing it?

## Hands-on data tasks

Load the data first: set `AFRO_SAV` if needed, then `source("afro_prep.R")` to build the cleaned `afro` data frame (with `LPI`, `Q1`, `Q3`, `Q4B`, `URBRUR`, …).

1. **Describe age, then correlate and regress it against lived poverty.** Using `afro$Q1` (respondent age in years, ratio-level) and `afro$LPI`:
   (a) Report the **mean, standard deviation, median, and range** of age.
   (b) Compute **both Pearson and Spearman** correlations between LPI and age (`cor.test(..., method = "pearson")` and `"spearman"`). Report each coefficient and its *p*-value, and how many complete pairs entered the analysis.
   (c) Fit the simple regression `lm(LPI ~ Q1, data = ...)` and report the intercept, slope, $R^2$, and the model $F$ with its *p*-value.
   (d) **Interpret.** Is the association significant? Because Q1 is ratio-level, note that no ordinal caveat applies here. Contrast what you find with the LPI–Q4B example worked in the chapter, and state the H0/H1 for the correlation, deferring the formal reject/fail-to-reject language to Chapter 7.

2. **Preview an inferential test on a new grouping.** The chapter previewed an urban/rural *t*-test. Repeat the idea with `Q3` (perceived direction of the country: 1 = wrong direction, 2 = right direction) as the grouping variable and `LPI` as the test variable:
   (a) Build a labelled factor for `Q3` and run `t.test(LPI ~ Q3lab, data = afro)`.
   (b) Report the **two group means and their ns**, the **Welch $t$, df, and *p*-value**, and the **95% confidence interval** for the difference.
   (c) **Read at face value only**: which group reports higher lived poverty, and by how much on the 0–4 scale? State the H0 ("the two groups have equal mean LPI in the population") plainly, then explicitly defer the full inferential interpretation to Chapter 7.

3. **Compute standardized and unstandardized coefficients on the LPI–Q4B model.** Using the complete-case pair (`pair <- afro[complete.cases(afro$LPI, afro$Q4B), c("LPI", "Q4B")]`):
   (a) Fit `fit <- lm(LPI ~ Q4B, data = pair)` and read off the **unstandardized** slope $b_1$ from `coef(fit)`. Confirm it is −0.1413.
   (b) Compute the **standardized** beta two ways: `coef(lm(scale(LPI) ~ scale(Q4B), data = pair))[2]` (z-scored regression) and `coef(fit)[2] * sd(pair$Q4B) / sd(pair$LPI)` (the formula $\beta^{*} = b_1 \times s_x/s_y$). Confirm both give −0.2316.
   (c) **Interpret each in one sentence**: the unstandardized slope in the LPI's raw 0–4 units, and the standardized beta in standard-deviation units.
   (d) Verify that the standardized beta equals the Pearson correlation from the chapter (`cor(pair$LPI, pair$Q4B)`), and explain why the two must coincide in a single-predictor regression. State when the standardized beta would carry information beyond $r$.

## Capstone

For a longer, paper-style exercise, work **Project 6.1** (correlation and regression of LPI on age) and **Project 6.4** (the preview *t*-test on a new grouping) from the Projects section of the chapter manual, writing each up as a one-page report with the relevant figure, the fitted results, and a careful interpretation that includes the causation caveat.
