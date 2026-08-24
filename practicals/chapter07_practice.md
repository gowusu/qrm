# Chapter 7 — Practice

Practise stating hypotheses, spotting the classic p-value and confidence-interval misreadings, and carrying an independent-samples t-test through to an explicit verdict on variables the chapter did not use.

## Concept checks

1. State the null and alternative hypotheses for a two-group mean comparison **both formally** (in symbols) and **in plain language**. Why are they statements about the *population*, not the sample?
2. A colleague writes: "The p-value was 0.002, so there is only a 0.2% chance the null hypothesis is true." State **what is wrong** with this, and give the correct one-sentence reading of $p = 0.002$.
3. A 95% confidence interval for a difference in means is [0.15, 0.62]. A student says: "There is a 95% probability the true difference lies between 0.15 and 0.62." Explain **why this is the wrong interpretation**, and write the correct one.
4. Fill in the 2×2 error table: rejecting a **true** null is a ____ error (probability ____); failing to reject a **false** null is a ____ error (probability ____). Which one does **statistical power** measure the *complement* of?
5. Two studies test the same true effect. Study A has 30 per group, Study B has 1,200 per group. Both fail to reach $p < 0.05$ in A but easily do in B. Explain, using **power**, why a non-significant result from a *small* study says very little.
6. Explain the difference between **statistical significance** and **practical significance**. Why can a result have $p < 10^{-15}$ and still describe a *modest* effect? Which statistic would you report to convey the size of the effect?
7. A t-test returns `df = 1827.0` (non-integer in the Welch case is normal, but here it is printed as a round number). Another returns `p-value < 2.2e-16`. Explain what the `2.2e-16` figure actually is, and why it is **not** the same as $p = 0$.
8. You run 20 independent hypothesis tests, all of genuinely null effects, at $\alpha = 0.05$. Roughly how many would you *expect* to come out "significant" by chance alone, and what is this problem called?

## Hands-on data tasks

Use the Afrobarometer Round 9 Ghana data. Set `AFRO_SAV` and `source("afro_prep.R")` to build the cleaned `afro` data.frame (Section 1.1). These tasks use **different variables than the chapter's LPI-by-residence example** — here you compare a *single* deprivation item across residence.

1. **A single deprivation item by residence (`Q6A`, going without food).** Build the analysis frame with complete cases on `Q6A` and `URBRUR`; label `URBRUR` 1 = Urban, 2 = Rural.
   a. Report the per-group **n, mean, and SD** (`tapply`).
   b. State $H_0$ and $H_1$ **formally and in plain language** for the mean of `Q6A` across urban and rural residents.
   c. Run `t.test(Q6A ~ URBRUR, data = ...)` (Welch). Report **t, df, p, and the 95% CI**.
   d. Give the explicit **reject / fail-to-reject** verdict at $\alpha = 0.05$, and interpret the CI *without* the misreading from Concept check 3.
   e. Compute **Cohen's d** (pooled-SD formula, Section 9) and state whether the effect is small, medium, or large.

2. **A second item, for contrast (`Q6D`, going without cooking fuel).** Repeat the full procedure of Task 1 for `Q6D ~ URBRUR`: descriptives, $H_0$/$H_1$, Welch t-test, verdict, CI, and Cohen's d.

3. **Compare and reflect.** Put the two items side by side. Both p-values fall below 0.05, yet one gap is far more substantial than the other. Using the **Cohen's d** values, explain how this illustrates the difference between **statistical** and **practical** significance, and state one thing the small p-value for `Q6D` does **not** license you to say.

## Capstone

Attempt the chapter's **Projects** section (7.1–7.4): contrast a single-item t-test with the composite-LPI result (7.1); replicate the chapter's test and then apply survey weights (7.2); run a confidence-interval coverage simulation and relate it to the correct CI interpretation (7.3); and test a different grouping variable, contrasting your t-test verdict with Chapter 8's chi-square result on the same variable (7.4). Each is a short, paper-style deliverable following the eight-step template.
