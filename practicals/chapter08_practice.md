# Chapter 8 — Practice

Practise building and validating a composite index, and testing whether two categorical variables are associated.

## Concept checks

1. In one sentence, distinguish a **composite index** from a **factor analysis** in terms of *who decides the weights*.
2. Afrobarometer codes a "Don't know" as 9 and a refusal as 8. Explain, with a concrete example, what goes wrong if you average a 0–4 item without first converting 8 and 9 to `NA`.
3. What is **Cronbach's alpha** measuring, and what is the conventional rule-of-thumb threshold for treating a set of items as one acceptable research scale?
4. A colleague reports an inter-item correlation matrix where every pair correlates above 0.95 and alpha is 0.98. Why might this be a *problem* rather than a triumph?
5. Write the null (H₀) and alternative (H₁) hypotheses for a Chi-square test of independence between region of residence and whether a household owns a mobile phone.
6. A 2×2 Chi-square gives χ² = 0.04, df = 1, p = 0.85. State the verdict in explicit reject / fail-to-reject terms and say what it means substantively.
7. Two tests both yield p < 0.001. Test A has Cramér's V = 0.05; Test B has V = 0.42. Which association is stronger, and why does the p-value not settle this?
8. R prints "Chi-squared approximation may be incorrect." What triggers this message, and what is the disciplined response (name the fallback test)?

## Hands-on data tasks

Use the Afrobarometer Round 9 Ghana file via `source("afro_prep.R")`. The government-performance battery (`Q46A`–`Q46Q`, plus `Q46R_GHA` and `Q46S_GHA`) is coded **1 = Very badly, 2 = Fairly badly, 3 = Fairly well, 4 = Very well**, with 8/9/-1 as missing codes to clean. (These items are *not* built by `afro_prep.R`; load them from `afro_raw`.)

1. **Build a government-performance index.** Clean the 8/9/-1 codes on all 19 `Q46` items, then build a mean index with `rowMeans(..., na.rm = FALSE)` (listwise within the battery). Report the complete-case **n**, the **mean**, **SD**, **median**, and **skewness**, and draw a histogram. Is the distribution skewed, and in which direction? How does the mean compare to the LPI's 0.92 (remembering these two scales run on different ranges)? No H₀/H₁ pass is needed — this is descriptive.

2. **Check its reliability.** Run `psych::alpha()` on the 19 cleaned `Q46` items. Report the **raw alpha** and the **average inter-item correlation**. Is alpha ≥ 0.70? Given how many items the battery has, comment on whether a very high alpha here should impress you.

3. **Chi-square on a recoded performance item — a different pair than URBRUR × Q3.** Recode `Q46A` (handling the economy) into two categories: **Badly** (1–2) vs **Well** (3–4). Cross-tabulate against `URBRUR`. State H₀ and H₁; build the 2×2 table and inspect row proportions; check the expected counts are ≥ 5; run `chisq.test()`; and compute **Cramér's V**. Give the explicit reject / fail-to-reject verdict *and* the effect size in one combined sentence.

4. **Scale it up (optional).** Repeat Task 3 with `REGION` in place of `URBRUR`, giving a 16×2 table. Note how many expected counts fall below 5, decide whether to corroborate with `fisher.test(..., simulate.p.value = TRUE)`, and compare the Cramér's V to the URBRUR version.

## Capstone

Work **Project 1** (a government-performance index) and **Project 2** (Chi-square on a recoded performance item) from Section 8 of the chapter manual as short reproducible reports, following the eight-step template there.
