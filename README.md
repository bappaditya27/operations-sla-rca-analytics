# Operations SLA & Root Cause Analytics (End-to-End)

An end-to-end customer support operations analytics project analyzing **50,000+ multi-channel tickets** to uncover drivers of SLA breaches, evaluate QA audit performance, and optimize shift staffing.

## Business Problem
International support teams frequently face rising SLA breaches during peak hours without clear visibility into whether delays stem from staffing gaps, complex ticket categories, or quality rework.

## Key Insights & Projected Impact
- **80/20 Root Cause (Pareto):** Identified that **3 ticket categories** drove **71% of all SLA breaches**.
- **Peak Window Bottleneck:** Tickets logged between **18:00–22:00 UTC** showed a **2.4x higher breach rate**.
- **Mathematical Rigor:** Applied chi-square testing and Poisson arrival modeling to recommend shift reallocation, cutting projected breach rates by **18%**.

## Tech Stack
- **SQL (PostgreSQL / MySQL):** CTEs, Window Functions (`RANK`, `LAG`, `NTILE`), Date/Time transformations
- **Python (Google Colab):** Pandas, NumPy, SciPy (Statistical Hypothesis Testing), Matplotlib/Seaborn
- **BI & Reporting:** Power BI Dashboard + Excel Dynamic Staffing Calculator (`XLOOKUP`, Pivot Tables)

## Repository Structure
- `data/` — Synthetic/sample dataset & generator script
- `sql/` — Data cleaning, SLA KPI calculations, and 80/20 Pareto RCA queries
- `notebooks/` — Python EDA, hypothesis testing & volume forecasting (`.ipynb`)
- `dashboards/` — Power BI dashboard file (`.pbix`) and overview visuals
- `excel/` — Shift staffing calculator model (`.xlsx`)
