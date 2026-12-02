# Clinical document access: analysis code

Analysis code for a retrospective study of how clinical documents (reports for imaging, laboratory tests, cardiology and other procedures) are accessed in a hospital electronic patient record. The study uses audit logs from 2018 to 2021 and covers about 6.36 million access events on about 2.75 million reports.

The study looks at:

- **Document half-life.** Measured as t50/t90, the time until 50% or 90% of all views of a report have happened.
- **Access phenotypes.** Each report is classed as Fast Single, Fast Repeated, Moderate or Late Access.
- **Long-tail access.** How much access happens late, at 7, 30, 90 days and beyond.
- **Survival models.** Time to first access.
- **Classifier.** Predicts at report level when the last access will happen.

## Data availability

**No data is included in this repository.** The audit logs contain pseudonymised patient, report and user identifiers and cannot be shared. All notebook outputs have been removed for the same reason. The notebooks show the full analysis code, but running them needs the original data loaded into PostgreSQL.

The code also expects some inputs that are not distributed:

| Input | Description |
|---|---|
| Raw audit-log exports (`url_*`, `con_*`, `INT_*`, `URG_*`, `hdi_*`, `MCDT`, `DOC_*` `.xls` files) | Tab-separated exports from the hospital information system. |
| `code/atos_medicos.xlsx` | The hospital's procedure-code catalogue. Columns: `COD_ACTO`, `DESIGNACAO`, `GRUPO`, `GRANDE_GRUPO`. It maps procedure codes to clinical categories. |

Key variables in the event table `new_table_combined_data2`:

- `ID_EPISODIO`: the report, which is the unit of analysis.
- `NUM_SEQUENCIAL`: the patient. Used for grouped splits and clustered inference.
- `DATA_EPISODIO`: the report date.
- `DTA_ACESSO_INICIAL` / `DTA_ACESSO_UTENTE`: the access timestamps.
- `COD_TIPO_EPISODIO`: the procedure code.
- `IDADE`: age at report time.
- `UTILIZADOR` / `SESSIONID`: user and session. Used only in sensitivity analyses.

## Repository layout

```
code/                     notebooks, R script and Python environment
paper/revision_assets/    label translations used by the R figure script
paper/                    generated results land here (ignored by git)
```

The notebooks find their paths from the repository root (`ROOT/code`, `ROOT/paper/...`), so keep this layout.

## Environment

```bash
cd code
uv sync                            # Python 3.12 environment from pyproject.toml / uv.lock
```

The notebooks connect to a local PostgreSQL database named `analise_documentos` on `localhost:5432`. The connection settings are at the top of each notebook.

Main libraries:

- Python: pandas, SQLAlchemy/psycopg2, lifelines, statsmodels, scikit-learn, matplotlib/seaborn.
- R: base graphics and `jsonlite`.

## Notebooks

This repository contains only the code behind the published results. Earlier exploratory notebooks are not included. Some cells in `corrected_figures_and_sensitivity.ipynb` carry `original_cells` metadata that names those earlier notebooks. It records where the code was adapted from and is not needed to run anything.

| # | Notebook | Purpose |
|---|---|---|
| 1 | `create-data.ipynb` | Imports the raw `.xls` audit-log exports into PostgreSQL, one table per file. Then builds `new_table_combined_data2`, a `SELECT DISTINCT` union of the 2018–2022 `url_*` access tables. Both analysis notebooks read from this table. The raw tables are never modified. |
| 2 | `harmonized_reviewer_analyses.ipynb` | The harmonised analysis. Analytical definitions are fixed before execution: report = `ID_EPISODIO`, patient = `NUM_SEQUENCIAL`, all eligible events kept, and no second `DISTINCT`. It runs exact event extraction, cohort audit, report-level aggregation, temporal-utility tiers (Table 4), repeated-access sensitivity analyses and the report-level last-access classifier on a patient-grouped held-out set (Table 3, Figure 6), including a period sensitivity analysis. It also fits a category-adjusted spline for age with patient-clustered inference (Figure 7). Result tables are exported to `paper/harmonized_results/`. |
| 3 | `corrected_figures_and_sensitivity.ipynb` | Produces the descriptive figures and supplementary sensitivity analyses on the same cohort. It covers half-life distributions and categories (Figures 1–2, Table 1), access phenotypes (Figures 3–4), and event-level long tails, global and by category (Table 2, Figure 5). It also covers hospital-subgroup summaries (inputs to Figure S1) and the period long-tail sensitivity analysis (Figures S3–S4). It also refits the age spline and adds pairwise age contrasts with confidence intervals. Cohort checks stop execution if the known cohort changes. Outputs go to `paper/corrected_figures_results/`. |

To reproduce the results, load the data (notebook 1), then run notebooks 2 and 3 with **Restart Kernel and Run All**.

## R script

`code/layout_subgroup_figure_english.R` draws Figure S1: median t50/t90 with interquartile ranges for the hospital subgroups of Laboratory Tests, Imaging and Cardiology. It reads the CSVs exported by notebooks 2 and 3 and the English labels in `paper/revision_assets/subgroup_labels_en.json`. Run it from the repository root after both notebooks.
