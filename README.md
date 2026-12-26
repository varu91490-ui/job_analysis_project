# Indian Tech Job Market Analytics (Power BI + SQL)

An interactive, 3-page Power BI dashboard analyzing the Indian tech hiring landscape across 5,000+ job postings—covering market volume, compensation ladders, in-demand vs. high-paying skills, and employer demand-to-developer supply gaps.

## Key Insights
- **Market Scale:** Tracks ~5K tech job postings representing ~18K total openings, with an average salary of **19.8 LPA** and a median of **13.6 LPA**.
- **Volume vs. Pay Gap:** Core engineering skills (**Python, REST APIs, AWS, SQL, Docker**) drive the largest share of hiring volume, while specialized **AI & GenAI** skills (**Vector DBs, Machine Learning, Deep Learning, RAG, LangChain**) command the highest average pay (~24–27 LPA).
- **Skill Shortage Identification:** Combines employer demand percentages against developer supply percentages to surface high-leverage talent shortages via demand-to-supply ratios.

## Dashboard Preview

### 1. Market Overview
![Market Overview](screenshots/01_market_overview.png)
*Tracks headline KPIs, monthly hiring trends, salary progression across experience levels (Fresher to Lead), work mode distribution, and industry-wise demand.*

### 2. Skills Demand & Salary
![Skills Demand](screenshots/02_skills_demand.png)
*Compares the Top 10 most in-demand skills against the Top 10 highest-paying skills, alongside category-level demand (Treemap) and technical vs. soft skill splits.*

### 3. Skill Gap Analysis
![Skill Gap Analysis](screenshots/03_skill_gap_analysis.png)
*Maps employer demand against developer supply in a bubble scatter plot (Top 15 skills by job volume), ranks the Top 10 talent shortages by ratio, and provides a sortable breakdown table.*

## Data Modeling & Technical Architecture
- **Star Schema Design:**
  - `clean_jobs` (Fact table)
  - `dim_date` (`1:*` to `clean_jobs`)
  - `dim_skills` (`1:*` to `job_skills`)
  - `job_skills` (Bridge table with bidirectional filtering to `clean_jobs` to accurately evaluate skill-level salaries and demand)
  - `vw_skill_gap` (Dedicated aggregated SQL view powering the standalone Skill Gap page)
- **Custom DAX Measures (`_Measures` table):** `Total Jobs`, `Avg Salary (LPA)`, `Median Salary (LPA)`, `Total Openings`, `Avg Openings per Job`, and `Skill Demand %`.

## Tech Stack
- **BI & Visualization:** Power BI Desktop, DAX, Power Query
- **Database & Preparation:** MySQL (SQL views & data modeling)

## How to View Locally
1. Clone this repository:
   ```bash
   git clone [https://github.com/](https://github.com/)<your-username>/<your-repo-name>.git
