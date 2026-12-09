# Zepto Festive Demand Plan

This is my SQL, Python and spreadsheet project for reviewing festive stock requirements. I used the sample sales data provided in the assignment. The data is generated for practice, so it is not actual Zepto sales data.

## What I worked on

I started by creating the SQLite database using the given Python data-generation script. After that, I used SQL queries to check the sales data, calculate clean-week baselines and festive category uplifts, and prepare the weekly plan for each SKU. I also created two CSV files for the next part of the project.

For the Python part, I calculated the main values again using the database records and compared them with the SQL results. This helped me check whether my SQL calculations were matching.

Finally, I used the exported CSV files in the spreadsheet to check the eight high-volume SKUs. I calculated the demand variation, cover probability and top-up quantity, and then wrote a short memo with the main findings.

## How to run the project

Run the files in this order:

1. `python3 generate_data.py` — creates the database using the seed and data given in the assignment.
2. Open `zepto_festive.db` in SQLite 3.25 or later.
3. Run `verify.sql`, followed by `01_foundations.sql` to `06_index.sql`.
4. The Part A exports are `sku_plan.csv` and `focus_weeks.csv`.
5. Run `python3 cross_check.py > python_check_output.txt` to create the Python comparison output.
6. Open `zepto_festive_review.xlsx` in Excel or Google Sheets and allow the formulas to calculate.

## Files in this repository

- `generate_data.py` — creates the sample database.
- `zepto_festive.db` — SQLite database used for the analysis.
- `verify.sql` and `01`–`06` SQL files — checks, analysis queries and index comparison.
- `sku_plan.csv` and `focus_weeks.csv` — exported results used in later parts.
- `cross_check.py` and `python_check_output.txt` — Python calculations and their output.
- `zepto_festive_review.xlsx` — spreadsheet risk review.
- `docs/decision_memo.md` — summary of the findings and suggested actions.
- `ai_log.md` — notes on where I used AI assistance and how I checked the output.

## What I learned

While doing this project, I got practice joining tables, using aggregate functions and window functions in SQL, and checking query results with Python. The stock-out part was also important because the recorded sales may be lower than actual demand when an item was unavailable. I understood why it is better to compare clean weeks instead of directly using every week's sales. I also got practice connecting SQL output to a spreadsheet instead of calculating everything separately.
