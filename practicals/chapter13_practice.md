# Chapter 13 — Practice

Practise auditing AI-assisted quantitative work: read AI-drafted interpretations of this book's real earlier-chapter results, run them through the seven-point verification checklist, spot the misapplied test, and catch the fabricated statistic. Every AI example below is a **constructed illustration** of a documented pattern — not a captured live exchange — exactly as the chapter labels them. No new R is required; the real numbers you check against come from Chapters 6, 8, and 10.

## Concept checks

1. State the central claim of the chapter in one sentence: what is the *only* reliable way to catch an AI assistant being wrong, and why does that place this chapter last?
2. Name the three tasks AI genuinely helps with (Section 2) and the three ways it fails (Section 3), one line each.
3. Why does an AI explain a **hard error** (e.g. `'y' must be numeric`) more reliably than a **warning** (e.g. "Chi-squared approximation may be incorrect")? Which of the two is the more dangerous situation, and why?
4. A `chisq.test()` run on the *raw* `URBRUR` × `Q3` (before recoding) returns **df = 3, X² = 1.205, p = 0.752** and only a warning — no error. Explain what has gone wrong and what the correct df should be. Which checklist item catches this?
5. An AI reports "χ² = 6.84, p = 0.009" for a test it was never given the data to run. Nothing about those numbers looks unusual. Which single checklist item is the defence, and what is the real reproduced value it would fail against?
6. Why is a Pearson correlation on `REGION` (`cor.test(afro$REGION, afro$URBRUR)`, r = 0.21, p = 2e-25) meaningless even though R returns a confident result? Name the variable's level of measurement and the test that *is* appropriate for two nominal variables.
7. Distinguish **statistical** from **practical** significance using the real ANOVA numbers F(15, 2352) = 22.15, p < 2e-16, η² = 0.124. Why is "region strongly determines lived poverty" an over-reach?
8. Why does the chapter confine AI to a single closing chapter and use no AI prompts in Chapters 1–12? State the argument in one or two sentences.

## Hands-on tasks (AI-audit / verification — no new R)

Each task gives a **constructed AI illustration** to audit against real book results. Use the seven-point checklist of Section 4. Where a task asks for the real value, use the figures established in the earlier chapters (do not accept the AI's).

1. **Audit an AI-drafted regression interpretation.** The simple regression `lm(LPI ~ Q4B)` (Chapter 6) has real output **slope = −0.14128, R² = 0.0536**, with p < 0.001 in the full output.

   > **[AI-DRAFTED INTERPRETATION — constructed illustration, to be audited]**
   > "The regression shows that better living conditions cause lower lived poverty. Because R² = 0.054, the model is a strong fit and explains most of the variation in poverty. The slope of −0.14 is significant, so present living conditions are the main driver of lived poverty in Ghana."

   Mark each claim as **correct**, **over-reached**, or **wrong**, giving the checklist item that catches it. Then rewrite the paragraph as a correct interpretation. (Hint: consider the causal language, the reading of R² = 0.054, and the "main driver" claim.)

2. **Spot the misapplied test.** A learner wants to test whether **lived poverty differs across Ghana's 16 regions** and asks an AI, giving only the variable names.

   > **[AI SUGGESTION — constructed illustration]**
   > "Use an independent-samples t-test comparing lived poverty across regions: `t.test(LPI ~ REGION_lab, data = afro)`."

   State (a) what is wrong with this recommendation and which checklist item catches it; (b) what R actually does when this is run; (c) the correct test, the chapter that establishes it, and the real headline result that test returns on this variable pair.

3. **Catch the fabricated statistic.** An AI, not given the data, reports the following about the `URBRUR` × `Q3` association.

   > **[AI-GENERATED CLAIM — constructed illustration]**
   > "The Chi-square test of urban/rural residence against view of the country's direction is significant (χ² = 6.84, p = 0.009), so urban and rural residents differ meaningfully in outlook."

   Produce a two-row "AI claim vs. real value" table (χ², p, conclusion) using the real reproduced numbers from Section 2.1 / Chapter 8. State whether the fabrication merely differs numerically or **reverses the substantive conclusion**, and write the correct one-sentence interpretation with H₀/H₁ named.

4. **Audit a p-value interpretation for a *different* result.** Take the ANOVA of LPI across the 16 regions, real output **F(15, 2352) = 22.15, p < 2e-16, η² = 0.124** (Chapter 10).

   > **[AI-DRAFTED INTERPRETATION — constructed illustration]**
   > "The ANOVA is highly significant (p < 0.001), so we can be more than 99.9% confident the null hypothesis is false — there is less than a 0.1% chance the regions have equal mean poverty. This proves region strongly determines lived poverty."

   List the **three** distinct Chapter 7 errors this paragraph commits (name each), give the checklist item(s) that catch them, and rewrite the interpretation correctly in reject/fail-to-reject terms with the effect size read properly.

## Capstone

Attempt the chapter's **Projects** section (1–6), which centre on *auditing* AI-assisted work rather than producing new results: audit an AI-drafted interpretation of an earlier result line by line against the seven-point checklist (Project 1); provoke and document a misapplied-test recommendation, tracing the catch to a specific chapter (Project 2); reproduce at least three AI-reported statistics to demonstrate why an unreproduced number cannot be trusted (Project 3); reflect on how poorly an interpretation's *confidence* predicts its *correctness* (Project 4); run the SPSS-versus-R cross-check on the `URBRUR` × `Q3` Chi-square (Project 5, required for SPSS-first readers); and show how a better-specified prompt yields a better answer — but only a reader who already knows the measurement levels can specify it (Project 6). Each is a short written deliverable grounded in your own audit of real numbers.
