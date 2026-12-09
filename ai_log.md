# AI-Assisted Work Log

I used an AI assistant to help me organise the written part of this project. I supplied numbers that I had already checked from the SQL output, Python cross-check and spreadsheet. I asked for help with wording only, not with calculating the results. I reviewed the draft and changed it where it did not match the data or the assignment instructions.

## Exact prompt used

**Task:** Draft the Context, Insight and Recommendation sections of a short festive stocking decision memo.

**Context:** Use only these verified values: category commitments vs planned weekly units — Dry Fruits & Gifting 6,090 vs 5,894; Pooja & Decor 7,030 vs 7,356; Snacks & Beverages 10,250 vs 10,116; Sweets & Mithai 9,800 vs 10,290. Festive stock-out incidence is 22.50%; regular incidence is 6.01%. Three Focus-List SKUs (20, 6 and 10) are Covered; five are Top-up needed. Hold-back category gaps are -3.37%, -2.77%, -1.15% and +2.12%, respectively. No Focus SKU is marked Review by the 0.5 × SD mean–median rule.

**Constraints:** Writing only; do not recalculate or change the supplied numbers. Name the benchmark for every comparison. Do not invent causes or say that a basic shape check proves normality. Use simple, neutral wording. Each recommendation must start with an action verb and include an owner role and due date.

**Format:** Give me Headline, Context, Insight and Recommendation sections, followed by a separate Limitations section with at least three specific limitations. Keep the first four sections within 250 words combined.

## Problems I found in the first draft and what I changed in the prompt

1. **The comparison was not clear.** The draft said commitments were "strong" but did not say what they were being compared with. I added the exact committed and planned figures and the instruction to name the benchmark for every comparison.
2. **It guessed a reason for the gap.** The draft mentioned supplier delays, but the dataset does not contain supplier-delay information. I added the instruction not to invent causes and to write "cause unknown" when the data cannot explain a gap.
3. **It overstated the shape check.** The draft treated the absence of `Review` flags as proof that demand was normal. I added a constraint saying that the mean–median check is only a basic screen and cannot prove normality.

## Validation note

- **Title:** Zepto Festive Demand Plan — SQL, Python and Spreadsheet Stocking-Risk Review.
- **Sources:** Assignment brief, generated SQLite database, SQL exports, Python cross-check output and spreadsheet formulas.
- **AI usage:** Used for organising and drafting memo wording; calculations were done in SQL, Python and spreadsheet formulas.
- **Manual checks performed:** Checked table counts and season counts; checked category totals, stock-out incidence, Focus List IDs and running total; compared clean-week and all-week uplifts; checked hold-back gaps; ran the Python cross-check; checked CSV row counts and workbook formulas and conditional formatting.
- **Changes made:** Added clear comparison benchmarks, removed the unsupported supplier-delay explanation, stated "cause unknown" where appropriate and qualified the bell-curve statement.
- **Analysis limits:** Simulated sales history; small clean-week samples; assumption that last year's uplift repeats; normal-distribution approximation; no promotion, location or supplier-capacity data.

## What I understood from the task

I understood that recorded sales are not always the same as customer demand. If an item is out of stock, fewer units may be sold even when customers want more. Using only clean weeks helps reduce this problem, although it does not remove every limitation in the data.
