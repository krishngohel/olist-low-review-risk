# Which Olist orders should customer experience contact first?

BAN 5003 Final Project, Stage 2 (UTSA, Dr. Eric Bachura). Solo submission: Krishn Gohel.

**Question.** At the moment a carrier picks up an order, can we rank orders by their risk of ending in a 1- or 2-star review, so that proactive outreach goes to the riskiest few first? Sponsor (hypothetical): Marina Alves, VP Customer Experience at Olist.

**Headline.** On the four most recent months of data (orders purchased 2018-05-01 onward, never seen in training), the 5% of orders our model ranks riskiest ended in a 1- or 2-star review **33.8% of the time, against a 10.0% base rate (3.4x lift)**. Anchor number: **33.8% precision in the top 5%** (R5).

Scope and definitions: delivered orders with a carrier-pickup date, a customer-delivery date and at least one review, using each order's latest review. That is 95,823 orders, of which 12,272 (12.8%) are low-review (score of 1 or 2). Features are limited to what is known at carrier pickup. The delivery date is used only to define the population and never selected as a feature.

## 1. Install

Requires Python 3.12 or newer (the versions in `requirements.txt` were frozen on 3.13; `numpy` and `scipy` need 3.12+) and, to rebuild the data from scratch, PostgreSQL 16.

```bash
git clone <repo-url> && cd <repo-folder>
python -m venv venv
source venv/bin/activate          # Windows: venv\Scripts\activate
pip install -r requirements.txt
```

Randomness: `SEED = 42` is defined in `src/olist_utils.py`. The notebook calls `np.random.seed(42)` and every scikit-learn estimator, and the comment sampling, uses `random_state=42`. All paths are relative to the repo root.

## 2. Data load

The analysis reads from the Olist Postgres dump (`olist_postgres.dump`, the course-provided file, not committed). Restore it unmodified into schema `olist`:

```bash
createdb olist
pg_restore --no-owner --dbname=olist olist_postgres.dump
psql --dbname=olist -c "ANALYZE;"      # required: refreshes planner statistics; skipping it can make sql/02 run for many minutes
export DATABASE_URL=postgresql+psycopg2://<user>:<password>@localhost:5432/olist   # Windows PowerShell: $env:DATABASE_URL="..."
```

All data pulls live in `sql/` and are run from Python by `run_sql_file()` in `src/olist_utils.py`. They run against the `olist` schema as restored, with no schema changes:

| File | What it pulls | Rows |
|---|---|---|
| `sql/01_sample_query.sql` | Population query from the Stage 1 proposal | 95,823 |
| `sql/02_model_table.sql` | One row per order: pickup-time features and the `low_review` label | 95,823 |
| `sql/03_low_review_comments.sql` | Comment text on in-scope 1-2 star reviews, for the AI step | 9,234 |

The notebook asserts the 95,823 row count. If no database is reachable it falls back to the committed snapshots in `data/` (`model_table.csv.gz`, `low_review_comments.csv.gz`), which the notebook rewrites from the database whenever it can connect. The dump stores some Portuguese text double-encoded; the notebook repairs this when reading comments and leaves the dump untouched.

## 3. Run the analysis

```bash
jupyter nbconvert --to notebook --execute --inplace notebooks/01_analysis.ipynb
```

or open `notebooks/01_analysis.ipynb` and choose Kernel > Restart & Run All (about one minute). The notebook builds features, splits by time (train: purchases before 2018-05-01, 70,581 orders; test: 2018-05-01 onward, 25,242 orders), tunes a logistic regression baseline and a gradient boosted model with `TimeSeriesSplit` on the training period only, and evaluates on the test period.

Model choice was fixed before looking at test results: keep gradient boosting only if its cross-validated top-5% precision beats the baseline by at least 2 percentage points. It did not (44.7% vs 44.1%, a 0.7 point gap), so the **logistic regression is the chosen model**. For transparency, gradient boosting scored higher on the test period (37.2% precision in the top 5%), but that was not the rule we committed to and it is reported as a side result, not the headline.

## 4. Where results live

Every number in the Stage 3 write-up comes from a labeled notebook cell and a file in `outputs/`.

| Number | Value | Notebook cell | File |
|---|---|---|---|
| R1: orders in scope; sample query rows | 95,823 | Step 1 | `outputs/headline_numbers.json` |
| R2: low-review orders; overall base rate | 12,272; 12.8% | Step 1 | `outputs/headline_numbers.json` |
| R3: train / test sizes; base rates | 70,581 / 25,242; 13.8% / 10.0% | Step 2 | `outputs/headline_numbers.json` |
| R4: CV top-5% precision, GB vs logistic; model chosen | 44.7% vs 44.1%; logistic | Step 3 | `outputs/cv_results.csv` |
| R5: test precision in top 5%, lift, recall | 33.8%; 3.4x; 16.9% (1,262 flagged orders) | Step 4 | `outputs/metrics.csv` |
| R5 (supporting): ROC AUC, average precision (chosen model) | 0.636; 0.209 | Step 4 | `outputs/metrics.csv` |
| R5 (side result): gradient boosting test precision in top 5% | 37.2% | Step 4 | `outputs/metrics.csv` |
| R6: precision at top 1, 2, 5, 10, 20% | chart and table | Step 4 | `outputs/precision_at_k.png`, `outputs/precision_at_k.csv` |
| R7: low-review rate among flagged orders by risk flag | table | Step 5 | `outputs/flagged_segments.csv` |
| Per-order test scores | | Step 5 | `outputs/test_predictions.csv` |
| Sample of comments used as AI input | 25 comments | Step 6 | `outputs/low_review_comment_sample.csv` |

Honest caveats: the test-period base rate (10.0%) is lower than the training period (13.8%), because the low-review rate fell in later months, so the headline compares against the test base rate, not the overall 12.8%. ROC AUC of 0.636 is modest: the model ranks the very top well but is not a strong overall classifier.

## AI use

Component: Claude (claude-sonnet-5-5) drafts proactive outreach emails for each risk flag and summarizes themes in past low-review Portuguese comments. It takes text in and returns text out, and it never produces numbers. All figures come from the notebook.

Prompts, the model's unedited responses, and edits are saved in `ai/prompts/`:

- `2026-11-29_comment_themes.md`
- `2026-11-29_outreach_emails.md`

Each prompt has the five parts (role, context, task, constraints, output format) and a refuse-if constraint.

Use of AI in building this repository: the initial versions of the SQL files, `src/olist_utils.py`, the notebook, the AI prompts and responses, and this README were drafted with Claude (Claude Sonnet 5.5). The proposal, the choice of question, and the review of results are the author's. The author re-ran the notebook and checked the key results, checked the English translations of the comment themes against the source Portuguese comments, and reworded the draft outreach emails.
