# Chapter 10 — Practice

Practise choosing, running, and interpreting a one-way ANOVA: partition variance, check assumptions, size the effect, and follow up with a post-hoc test.

## Concept checks

1. A colleague wants to compare mean household income across five occupation categories and proposes running a *t*-test on every pair. In one or two sentences, say what is wrong with this and what they should do instead.

2. ANOVA is called the analysis of *variance*, yet it tests a hypothesis about *means*. Explain how comparing two variances answers a question about means.

3. State the null and alternative hypotheses for a one-way ANOVA comparing mean Lived Poverty Index across four education levels.

4. An ANOVA output reads `F value = 1.03, Pr(>F) = 0.38`. What do you conclude, and roughly what value would *F* take if the groups were truly identical?

5. Write the formula for $\eta^2$ in words, and interpret an $\eta^2$ of 0.07 using Cohen's rough conventions (0.01 small, 0.06 medium, 0.14 large).

6. Levene's test on your grouping returns *p* = 0.000002. Which ANOVA assumption has failed, and name two defensible ways to proceed.

7. A Tukey HSD row reports `diff = -0.15, lwr = -0.32, upr = 0.02, p adj = 0.09`. Do these two groups differ significantly at the family-wise 5% level? Justify your answer from the interval.

8. You compare a continuous outcome across exactly two groups with `aov()` and get *F* = 4.20. Without running anything else, what would the corresponding independent-samples *t*-statistic be (in magnitude), and why?

## Hands-on data tasks

Use the Afrobarometer Round 9 Ghana data. Set `AFRO_SAV` and `source("afro_prep.R")` to get the cleaned `afro` data frame (LPI, REGION_lab). Load `car` and `effectsize`. Use **different groupings than the chapter's 16-region example.**

1. **LPI across education levels (`Q94`).** `Q94` is "Education of respondent" (0 = No formal schooling … 9 = Post-graduate; missing codes are −1, 98, 99 — clean these to `NA`, *not* the default 8/9). Collapse the ten codes into four ordered levels (e.g. No/informal = 0–1, Primary = 2–3, Secondary = 4–5, Post-secondary+ = 6–9). Produce a per-level table of n, mean, SD; run `aov(LPI ~ EDU)`; check `leveneTest`; report *F*, df, *p*, and $\eta^2$; and if significant run `TukeyHSD`. Which education levels differ, and in which direction does lived poverty move with schooling?

2. **LPI by gender (`Q100`) as an $F = t^2$ check.** `Q100` is gender (1 = Man, 2 = Woman) — never use `Q101`, which is race. Build a two-level gender factor, run `aov(LPI ~ GENDER)`, then `t.test(LPI ~ GENDER, var.equal = TRUE)`. Confirm the identity $F = t^2$. Report $\eta^2$ and state, in substantive terms, whether lived poverty is meaningfully gendered in this sample.

3. **Assumption report.** For the education ANOVA in Task 1, produce the residual Q-Q plot (`qqnorm(residuals(fit)); qqline(...)`) and run `shapiro.test` on the residuals. State whether the normality and equal-variance assumptions hold, and decide whether you would trust the omnibus conclusion. Name the alternative test you would reach for if the result were marginal.

## Capstone

Work the chapter's **Projects** section (Projects 1–4) as full, reproducible one-page reports — especially Project 1 (the urban/rural $F = t^2$ demonstration) and Project 2 (education), which extend the tasks above into complete write-ups with an H0/H1 interpretation pass.
