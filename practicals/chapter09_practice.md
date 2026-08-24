# Chapter 9 — Practice

Practise choosing and fitting regression models — linear, logistic, and multinomial — and interpreting their coefficients, fit statistics, odds ratios, and diagnostics on the Gapminder data.

## Concept checks

1. An outcome variable is the *type of health facility* a district uses (clinic, health centre, hospital) — three unordered categories. Which regression technique fits, and why not ordinary linear regression?

2. A multiple regression reports **Adjusted R² = 0.66** while one of its predictors has a **VIF of 2,868**. Is the model "good"? What does the high VIF tell you, and what does it *not* affect?

3. In a log-income model, `log(gdpPercap)` has a coefficient of 7.24. A colleague reads this as "each extra dollar adds 7.24 years." Correct them: what does the coefficient actually mean, and how would you express it "per doubling of income"?

4. A binary logistic model reports, for one predictor, an estimate of 18.16 with a **standard error of 1,766.8** and *p* ≈ 0.99. What is almost certainly happening, and why is the coefficient not an effect size?

5. Define the **odds ratio** produced by exponentiating a logistic coefficient. If an odds ratio is 11.3 with a 95% CI of (5.71, 27.69), is the predictor statistically significant? How can you tell from the interval alone?

6. Explain the difference between what the overall **F-test** in a multiple regression tests and what an individual coefficient's **t-test** tests.

7. You must compare two models of the *same* outcome, one with `gdpPercap` and one with `log(gdpPercap)`. Why is comparing their **AIC** legitimate here, but *not* legitimate if one model instead used `log(lifeExp)` as the response?

8. A logistic model reaches **90% classification accuracy**. Before celebrating, what baseline should you compare it against, and why can accuracy alone be misleading?

9. `nls()` and `lm(lifeExp ~ log(gdpPercap))` returned the *same* coefficients (a = 4.95, b = 7.20) for the log fit. Explain why `nls()` was not strictly necessary here, and name a functional form (e.g. exponential, power, logistic-growth) for which `nls()` *would* be needed and `lm()` after transformation would not do.

10. The log model beat the raw-scale model on R² (0.65 vs 0.46) and on AIC (964.52 vs 1027.76), and it also beat the quadratic `poly(gdpPercap, 2)` model (R² 0.574). On **fit, parsimony, and interpretability**, give one reason the log form is preferred over the polynomial.

11. A colleague wants to classify countries into "high / low" longevity and proposes linear discriminant analysis (LDA) instead of logistic regression. State one condition under which LDA can be *more* efficient, and one feature of country-level data (mixing a categorical predictor like `continent` with skewed income) that makes **logistic** the more robust choice here. What does each method model — $P(\text{class}\mid x)$ or $P(x\mid\text{class})$?

12. Write the **softmax** function in words for a four-continent outcome, and explain why softmax is described as a *generalisation* of the binary logistic (sigmoid) function. What happens to softmax when there are exactly two categories?

## Hands-on data tasks

Use `gapminder::gapminder`. These tasks deliberately use a **different setup** from the chapter's worked examples — a single continent, a different year, a different threshold.

1. **Simple linear regression within one continent (2007).** Filter to `year == 2007` and `continent == "Africa"` (52 countries). Fit `lm(lifeExp ~ log(gdpPercap))`. Report the slope, its *p*-value, R², and the 95% confidence interval for the slope. Interpret the slope "per doubling of income" and compare the R² to the all-countries figure of 0.65 in Section 5.2 — what does the difference say about income's explanatory power *within* Africa?

2. **Multiple regression on a different cross-section (1952).** Filter to `year == 1952` (142 countries). Fit `lm(lifeExp ~ log(gdpPercap) + log(pop))`. Report both coefficients with *p*-values, Adjusted R², and the two VIFs. State H₀ and H₁ for `log(gdpPercap)` and give the reject / fail-to-reject decision at α = 0.05. Compare the coefficients to the 2007 values (7.24 and 0.81) — do the signs and rough magnitudes persist?

3. **Binary logistic at a higher threshold (2007).** Build `high75 = as.integer(lifeExp >= 75)` on the 2007 cross-section. Report the group sizes. Fit `glm(high75 ~ log(gdpPercap), family = binomial)`. Report the coefficient and its *p*-value, the **odds ratio with 95% CI**, and — from predicted probabilities thresholded at 0.5 — the confusion matrix and accuracy. Compare the odds ratio to the 70-year model's 11.30: does raising the bar to 75 change the strength of the income effect?

4. **Multinomial on the 1952 cross-section.** From `year == 1952`, drop Oceania and fit `nnet::multinom(continent ~ lifeExp + log(gdpPercap))` with Africa as the reference. Report the relative-risk ratios (exponentiated coefficients) and the Wald *p*-values for `lifeExp` in each contrast, plus the classification accuracy against the largest-class baseline. Which predictor discriminates the continents in 1952 — the same one as in the 2007 model (Section 7.4)?

5. **Fit a non-linear model two ways and read the fitted equation (2007).** On the 2007 cross-section, fit the log form both with `lm(lifeExp ~ log(gdpPercap))` and with `nls(lifeExp ~ a + b*log(gdpPercap), start = list(a = 5, b = 7))`. Confirm that `coef(nlfit)` matches the `lm()` coefficients (about a = 4.95, b = 7.20), and write out the fitted prediction equation. Then fit `lm(lifeExp ~ poly(gdpPercap, 2))` and compare the three fits by R² (and, for the two same-response `lm` models, by `AIC`). State which form you would report and why, referring to fit, parsimony, and interpretability. Interpret the log coefficient "per doubling of income" using log(2) = 0.693.

6. **Choosing the classifier — logistic, LDA, or multinomial.** Using the 2007 data, (a) for the binary outcome `high = as.integer(lifeExp >= 70)`, state whether logistic regression or LDA is the more defensible choice given that one predictor you might add (`continent`) is categorical, and justify it in terms of what each method assumes about the predictors. (b) For the four-category `continent` outcome (Oceania dropped), explain in one or two sentences how the fitted `multinom()` model turns its per-continent scores into predicted probabilities via the **softmax** function, and why the predicted continent is the one with the largest softmax value. No new model fit is required for (b) beyond the Section 7.3 model — reason from its output.

## Capstone

For a longer, paper-style exercise, work one of the five **Projects** in Section 10 of the chapter manual — for example Project 2 (move the benchmark and test sensitivity) or Project 4 (a different year, or the full panel) — following the eight-step template through to a short results note.
