# Chapter 4 — Practice

Practise classifying and justifying sampling techniques, spotting sampling bias, and reasoning about the margin of error. No R is required; a calculator is enough for the arithmetic.

## Concept checks

1. Define **population**, **sampling frame**, and **sample** in one sentence each, and explain what a "coverage gap" is.
2. What single property distinguishes a **probability** sample from a **non-probability** sample, and why does that property matter for computing a margin of error?
3. Distinguish **random selection** from **random assignment**. Which does Afrobarometer use, and which kind of validity does it buy?
4. Name the four probability techniques and, in a phrase each, the core idea of each.
5. Afrobarometer applies a **gender quota** at the final stage but is still a probability sample. Explain why this is *not* the same thing as **quota sampling** in the non-probability sense.
6. Cluster sampling and stratified sampling both divide the frame into subgroups. State the key difference in how each then samples, and what each is trying to buy (coverage vs economy).
7. A survey reports a margin of error of ±2 percentage points at 95% confidence and boasts a very low non-response rate. A colleague says "so the result must be accurate." What is wrong with that inference?

## Hands-on tasks (design / classification — no R)

1. **Choose and justify a technique for each scenario.** For each of the following, name which of the eight techniques best fits, and justify in two or three sentences (state the target population, the likely frame, and why the technique fits):
   a. Estimating the prevalence of a health behaviour among adults in one Ghanaian region, to within about ±3 points at 95% confidence, on a fixed field budget.
   b. Understanding the working conditions of informal cross-border traders, for whom no register exists.
   c. Selecting the electoral officers of a few strategically chosen districts (one urban, one remote, one that saw a disputed result) to study how electoral administration works.
   d. A quick pre-test of the wording of a new questionnaire before full fieldwork.
   e. Auditing quality by inspecting every 20th item coming off a production line after a random start.

2. **Critique a flawed sampling description and name the bias.** For each description, state (i) which technique it is, (ii) whether every unit had a known non-zero selection probability, (iii) the specific bias introduced, and (iv) the population it can *defensibly* speak about versus the one it *claims* to:
   a. An online opinion poll open to anyone who visits a news website, reported as "what Ghanaians think."
   b. Interviews with shoppers outside one Accra mall, reported as trust in government among "Accra residents."
   c. A market-research firm samples 500 urban Ghanaians matched to the census on age and sex, filling each cell with the most approachable people available, reported as representative of urban Ghana.

3. **Margin-of-error reasoning.** Using $SE = \sqrt{p(1-p)/n}$ and 95% margin $\approx 1.96 \times SE$:
   a. Compute the worst-case ($p = 0.5$) 95% margin of error for a simple random sample of **n = 600** (a single-region subsample). Show the formula and the number.
   b. A team wants to *halve* that margin. Roughly what sample size do they now need, and why?
   c. Explain in one or two sentences why quoting this margin on a **convenience** sample of 600 would be misleading, and name one **non-sampling** error the margin ignores entirely.

## Capstone

Attempt the chapter's **Projects** section (4.1–4.3): design a full stratified, multi-stage, clustered sampling strategy for a stated scenario and justify its sample size (4.1); critique three flawed sampling descriptions in a one-page note (4.2); and reconstruct Afrobarometer's Round 9 Ghana design stage by stage from the documentation (4.3). Each is a short written deliverable arguing from the sampling ideas above.
