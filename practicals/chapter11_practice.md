# Chapter 11 — Practice

Practise carrying an exploratory factor analysis from raw items through suitability tests, a factor-count decision, rotation, naming, and reliability.

## Concept checks

1. In one sentence, distinguish **factor analysis** from a **composite index** in terms of who assigns the weights and whether structure is asserted or discovered.
2. A colleague runs a factor analysis on a battery whose items correlate around 0.05 on average. What will the KMO likely show, and why is factoring inappropriate here?
3. State Bartlett's test of sphericity in H₀/H₁ terms. What exactly is the "identity matrix" the null claims, and what does rejecting it license?
4. Bartlett's test returns p < .001 on a sample of n = 2,169. Why is a significant Bartlett result *necessary but not sufficient* evidence that a battery is worth factoring?
5. The **Kaiser rule** suggests 3 factors and **parallel analysis** suggests 5 for the same battery. Which is generally more defensible when one very large first eigenvalue is present, and why?
6. Explain the difference between an **orthogonal** (varimax) and an **oblique** (oblimin) rotation. Given a factor-correlation matrix with values from 0.33 to 0.65, which rotation is honest, and what would the other one hide?
7. In an oblique solution SPSS prints both a **Pattern Matrix** and a **Structure Matrix**. Which one do you name and interpret, and why are structure-matrix values systematically larger?
8. An item has a communality of h² = 0.27 and a single loading of 0.36. What does that tell you about how much of the item is shared with the common factors versus unique to itself?
9. Distinguish **exploratory (EFA)** from **confirmatory (CFA)** factor analysis: which one fixes the number of factors and the item-to-factor assignment in advance, and which lets the correlations reveal them? State in one sentence what question each answers.
10. This chapter runs an EFA. Name the specific next step the chapter says would properly *confirm* the discovered five-factor trust structure, and explain why that step needs an independent sample rather than the same one.
11. For each research aim, say whether **EFA** or **CFA** is the appropriate tool and why: (a) "A prior study established that these nine items form three named subscales; I want to test whether that same three-factor model fits my new data." (b) "I have a fresh 20-item battery, no prior model, and want to learn how many dimensions underlie it and which items express each."
12. The `Q37` items are four-point **ordinal** ratings, yet the chapter applies a Pearson-based (parametric) factor analysis that assumes interval-level, continuous data. State the two conditions under which this approximation is considered defensible, and name the more rigorous alternative for very short or strongly skewed scales.

## Hands-on data tasks

Use the Afrobarometer Round 9 Ghana file via `source("afro_prep.R")` and load `psych` and `GPArotation`. The **government-performance battery** — `Q46A`–`Q46Q`, plus `Q46R_GHA` and `Q46S_GHA` (19 items) — is coded **1 = Very badly … 4 = Very well**, with 8/9/−1 as missing codes to clean. These items are *not* built by `afro_prep.R`; load them from `afro_raw`. This is a *different* battery than the chapter's 17 trust items.

1. **Test suitability.** Clean the 8/9/−1 codes on all 19 `Q46` items, keep complete cases only, and report the analysis **n**. Compute the mean off-diagonal correlation, the overall **KMO**, and **Bartlett's test** (χ², df, p). State Bartlett's H₀/H₁ and give the explicit reject / fail-to-reject verdict. Is this battery factorable?

2. **Decide the number of factors.** Report the eigenvalues and the count above 1 (Kaiser rule). Run `fa.parallel(..., fm = "ml")` and note its suggestion. Fit ML/oblimin solutions from 2 to 6 factors and tabulate TLI, RMSEA, and BIC. Where Kaiser and parallel analysis disagree, choose a number and justify it in one short paragraph using the fit evidence.

3. **Extract, rotate, name.** Fit your chosen solution with `fa(..., fm = "ml", rotate = "oblimin")`. Print the rotated pattern matrix with loadings below 0.30 suppressed, and read the variable labels (`attr(afro_raw$Q46A, "label")`, etc.). Name each factor from its dominant items, flag any cross-loading or weak item, and report the cumulative variance explained.

4. **Reliability.** Group each item with the factor it loads highest on, run `psych::alpha()` on each group, and report the raw alpha per factor. Which factors clear 0.70? Which factor carries the ambiguous item, and does its alpha reflect that?

## Capstone

Work **Project 1 — Factor-analyse the government-performance battery** from Section 11 of the chapter manual as a 4–6 page reproducible report, following the eight-step template there (suitability paragraph, scree/parallel figure, rotated loading table, named factors, alpha per factor). Optionally extend with **Project 3** by feeding one factor score into an ANOVA across regions.
