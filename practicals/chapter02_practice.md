# Chapter 2 — Practice

Practise classifying variables by level of measurement, choosing the right display, and producing and reading frequency tables, charts, and group summaries in R.

## Concept checks

1. Define the four levels of measurement and give the one property that separates each level from the one below it.
2. A survey records each respondent's **region of residence** as a code from 260 to 275. Is it legitimate to report the *mean* of these codes? Why or why not, and what is the correct summary?
3. Trust in the president (`Q37A`) is coded 0 = not at all, 1 = just a little, 2 = somewhat, 3 = a lot. Which level of measurement is this, and which single assumption are you making if you compute its mean?
4. Which level of measurement does each of these require, and why: (a) Pearson correlation, (b) the Chi-square test, (c) a rank-based non-parametric test?
5. The LPI histogram (Figure 2.1) shows the mean (0.92) sitting to the *right* of the median (0.80). What does that tell you about the shape of the distribution, and which summary should you prefer to report on its own?
6. Explain the difference between a **histogram** and a **bar chart**. When is it acceptable to sort the bars by size, and when must you keep the categories in their natural order?
7. A colleague maps mean poverty by region and concludes "the North East is Ghana's poorest region" from the single darkest polygon on the map. Give two distinct reasons (from the chapter's cautions) why this reading needs qualifying.
8. Read this output and say what it means in one sentence: `tapply` returns `Urban 0.79`, `Rural 1.12` for mean LPI. Does this, on its own, establish that rural areas are poorer in the population? Why or why not?

## Hands-on data tasks

Load the data first: set `AFRO_SAV` if needed, then `source("afro_prep.R")` to obtain the cleaned `afro` data frame. Use variables **different** from the chapter's worked examples.

1. **Frequency table and bar chart for a different variable.** Using `Q4B` (perceived present living conditions, 1 = very bad to 5 = very good), build a frequency table with counts and valid percentages (recode any missing codes 8/9/-1 to `NA` — `afro_prep.R` already does this). Then draw a bar chart of the five categories. Report the modal category and the valid n, and state whether the distribution is skewed and in which direction. Because `Q4B` is ordinal, keep the categories in their natural 1→5 order rather than sorting by count — explain why.

2. **Classify measurement levels.** For each of these six variables, state the level of measurement (nominal / ordinal / interval / ratio), the summaries it permits (count only? median? mean?), and a one-line justification: `REGION`, `URBRUR` (urban/rural), `Q100` (gender: 1 = man, 2 = woman), `Q4B` (living conditions, 1–5), `Q1` (age in years), `Q37B` (trust in parliament, 0–3). Confirm two of your classifications in R using `class()` and by checking whether `summary()` returns a sensible mean.

3. **Compute a mean by group.** Does lived poverty differ by gender? Recode `Q100` to labelled Man/Woman, then use `tapply()` to report the **mean and median LPI** for each group, together with each group's valid n. Describe the difference in plain terms and compare its size with the urban/rural gap in Figure 2.3. State explicitly that this task only *describes* the difference — the formal test of two group means is the independent-samples t-test (Chapter 7).

## Capstone

For the longer, paper-style exercise, complete the chapter's **Projects** (Section 7): Project 2.1 (classify and defend six variables), Project 2.2 (frequency table and choropleth for `Q4B`), or Project 2.3 (compare the LPI across two groups with a boxplot). Each is a short written deliverable in which every number and figure is produced by running real code against the Afrobarometer Round 9 Ghana file.
