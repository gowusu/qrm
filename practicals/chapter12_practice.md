# Chapter 12 — Practice

Practise matching each non-parametric test to its measurement situation, running it, and reading its output — using trust items and grouping variables that differ from the chapter's worked examples.

## Concept checks

1. A colleague has an ordinal outcome (a single 0–3 survey item) and wants to compare **two independent groups** (men vs women). Which test should they use, and what is its parametric twin?

2. Fill in the chapter's organising pattern: "Wilcoxon signed-rank is to Friedman as Mann-Whitney is to ______." Explain in one sentence what distinguishes the left pair from the right pair.

3. A student reports: "The Kruskal-Wallis test was significant (*p* < .001), so region A is significantly more trusting than region B." What is wrong with this statement, and what extra step is needed to support a claim about a specific pair of regions?

4. Explain the difference between the Chi-square **test of independence** (Chapter 8) and the Chi-square **goodness-of-fit** test (Chapter 12). Where do the expected counts come from in each?

5. A Mann-Whitney test returns *p* = 0.74 with a rank-biserial effect size of *r* = −0.007. Write one sentence interpreting these two numbers together. Why is reporting the effect size alongside the *p*-value useful here?

6. In a Wilcoxon signed-rank comparison of two trust items, 1,528 of 2,355 respondents gave the two items the *same* score. What happens to those tied cases in the test, and why does the manual argue a **sign test** might sometimes be preferable when ties are this heavy?

7. A goodness-of-fit test on Ghana's regional sample composition returns *p* = 0.55 against the 2021 census distribution but *p* < 10⁻¹⁶ against an even (equal-region) split, using the **same observed counts**. Explain how the same data can "fit perfectly" and "fit terribly," and what this teaches about choosing the expected distribution.

8. Why does the chapter deliberately run rank tests on **single raw trust items** (Q37A, Q37B, Q37G) rather than on the composite Lived Poverty Index that Chapter 10 fed to ANOVA?

## Hands-on data tasks

Use `source("afro_prep.R")` to obtain the cleaned `afro` data frame. Gender is `Q100` (1 = Man, 2 = Woman); add it and a locality label with:

```r
afro$Q100   <- clean_afro(afro_raw$Q100)
afro$GENDER <- factor(afro$Q100, levels = c(1, 2), labels = c("Man", "Woman"))
afro$URBRUR_lab <- factor(afro$URBRUR, levels = c(1, 2), labels = c("Urban", "Rural"))
```

1. **Mann-Whitney — trust in parliament by gender.** Using trust in parliament (`Q37B`, 0–3) as the outcome and `GENDER` as the grouping variable, describe the median and mean rank for each group, then run `wilcox.test(Q37B ~ GENDER, data = ..., exact = FALSE)` and compute the rank-biserial effect size. State $H_0$ and $H_1$, give the reject / fail-to-reject decision, and say in plain language whether men and women differ in trust in parliament. (This uses a *different item and a different grouping variable* than Section 3's Q37A-by-locality example.)

2. **Kruskal-Wallis — trust in the police across region.** Using trust in the police (`Q37G`, 0–3) as the outcome and `REGION_lab` as the grouping variable, produce a per-region summary (n, median, mean) sorted by mean, run `kruskal.test(Q37G ~ REGION_lab, data = ...)`, and compute rank epsilon-squared. State $H_0$ and $H_1$, give the decision, and comment on which regions sit at the top and bottom. Contrast the effect size with the omnibus *p*-value: is the effect large or small? (This uses a *different trust item* than Section 5's Q37A example.)

3. **Chi-square goodness-of-fit — gender vs a 50/50 benchmark.** Tabulate `GENDER` and test whether the sample's gender split matches a stated **50/50** population distribution: `chisq.test(table(afro$GENDER), p = c(0.5, 0.5))`. Report the observed and expected counts, the statistic, df, *p*, and Cohen's *w*. State and justify the expected distribution first, state $H_0$/$H_1$, give the decision, and say what a non-significant result means for the representativeness of the sample by sex. (This uses a *different variable and benchmark* than Section 8's region-vs-census example.)

## Capstone

For a longer, paper-style exercise, work through the chapter's **Projects** section (Section 11) — in particular Project 1 (Mann-Whitney on food deprivation `Q6A` by locality) and Project 5 (a goodness-of-fit representativeness check plus the parametric-vs-non-parametric write-up), following the eight-step template and producing a short reproducible report for each.
