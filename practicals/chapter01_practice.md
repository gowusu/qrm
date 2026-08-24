# Chapter 1 — Practice

Practise the conceptual foundations: ways of knowing, the roles variables play, and how to turn an abstract concept into something you can measure. No R is required — these are reasoning and design exercises.

## Concept checks

1. In one sentence each, distinguish **positivism** from **post-positivism**. What single commitment does post-positivism give up?

2. A researcher spends six months living in a fishing community, learning how residents themselves define "a good catch" and "a hard season," and concludes that no single number captures their experience. Which epistemological tradition is this, and what kind of question is it best suited to answer?

3. Define a **variable**, then classify each of the following by the role it plays in the research question *"Do urban and rural Ghanaians differ in material deprivation?"*: (a) `URBRUR`, (b) the Lived Poverty Index, (c) a respondent's level of education if it is related to both.

4. Explain **operationalization** in your own words. Why can two researchers reach different conclusions about "poverty" from the very same population?

5. The Lived Poverty Index is the mean of five necessity items, each scored 0–4. A colleague argues that "going without food" should count more heavily than "going without a cash income." Is the equal-weighting in the LPI a mathematical requirement or a design choice? What does their objection actually target?

6. Afrobarometer records **8 = Refused, 9 = Don't know, -1 = Missing**. What goes wrong if these codes are left in the data before you compute an average, and what does `afro_prep.R` do about it?

7. Read this statement and say what is wrong with it: *"Because the April 2022 survey shows urban respondents are more deprived than rural ones, moving to a city causes deprivation."* Name at least two distinct problems.

8. The released Ghana Round 9 file contains 2,369 records, but the design targeted 2,400. Which number should a result depend on, and why is the gap not an error?

## Hands-on design tasks

These replace R tasks for this conceptual chapter. Use the Afrobarometer Round 9 Ghana variable list.

1. **Classify by level of measurement.** For each of these variables, state whether it is nominal, ordinal, or ratio, and justify in one sentence: `Q101` (gender), `Q3` (direction of the country), `Q1` (age in years), `Q97` (education), `REGION`. Then say which one is the natural candidate for a map.

2. **Write an operationalization statement.** Choose ONE concept — "confidence in elections," "civic engagement," or "economic optimism." Name two to five real Round 9 items you would combine, give each item's response scale, state how you would combine them into one measure, and say how you would handle the 8/9/-1 codes. Finish by naming one thing your measure leaves out that a qualitative study might capture.

3. **Set up a variable pairing.** Propose a research question of the form *"does X differ by / relate to Y?"* using real variable codes. Identify which variable is independent and which is dependent, then name one plausible confounder and explain, in one sentence, how it could distort the relationship.

4. **Averaging audit.** From your answers to task 1, list which of the five variables it would be defensible to report a mean for, and which it would be meaningless to average — and explain the principle that decides this.

## Capstone

Complete the chapter's **Projects 1.1–1.3** (Section 8 of the manual) as short written deliverables: the five-variable measurement-level table (1.1), a half-page operationalization statement naming real variable codes (1.2), and an independent/dependent/confounding paragraph to revisit once Chapter 7's hypothesis-testing machinery is available (1.3).
