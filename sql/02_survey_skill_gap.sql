USE job_market_analytics;

-- 1. Check how many rows imported into raw_survey_skills
SELECT COUNT(*) AS total_survey_items
FROM raw_survey_skills;

-- 2. See which of our 109 job skills match the survey automatically
SELECT
    d.skill_name,
    s.seeker_count,
    s.supply_pct
FROM dim_skills d
INNER JOIN raw_survey_skills s
    ON LOWER(d.skill_name) = LOWER(s.survey_skill_name)
ORDER BY s.supply_pct DESC;

-- 3. Check exact survey spelling for famous skills that often have longer names
SELECT
    survey_skill_name,
    supply_pct
FROM raw_survey_skills
WHERE survey_skill_name LIKE '%AWS%'
   OR survey_skill_name LIKE '%Amazon%'
   OR survey_skill_name LIKE '%Azure%'
   OR survey_skill_name LIKE '%Google Cloud%'
   OR survey_skill_name LIKE '%Express%'
   OR survey_skill_name LIKE '%Power BI%'
   OR survey_skill_name LIKE '%Tableau%'
   OR survey_skill_name LIKE '%Excel%'
   OR survey_skill_name LIKE '%LangChain%'
   OR survey_skill_name LIKE '%Hugging%';



-- 4. Standardize survey skill names to match dim_skills exactly (31 skills)
DROP TABLE IF EXISTS clean_survey_skills;

CREATE TABLE clean_survey_skills AS
SELECT
    d.skill_name,
    s.seeker_count,
    s.total_respondents,
    s.supply_pct
FROM (
    SELECT
        CASE TRIM(survey_skill_name)
            WHEN 'Amazon Web Services (AWS)' THEN 'AWS'
            WHEN 'Microsoft Azure'           THEN 'Azure'
            WHEN 'Google Cloud'              THEN 'GCP'
            WHEN 'Express'                   THEN 'Express.js'
            ELSE TRIM(survey_skill_name)
        END AS mapped_skill_name,
        seeker_count,
        total_respondents,
        supply_pct
    FROM raw_survey_skills
) s
INNER JOIN dim_skills d
    ON LOWER(s.mapped_skill_name) = LOWER(d.skill_name);



-- 5. Create a live SQL View comparing Employer Demand vs. Job Seeker Supply
CREATE OR REPLACE VIEW vw_skill_gap AS
SELECT
    d.skill_name,
    d.skill_category,
    COUNT(DISTINCT js.job_id) AS demand_jobs,
    ROUND(COUNT(DISTINCT js.job_id) * 100.0 / (SELECT COUNT(*) FROM clean_jobs), 2) AS demand_pct,
    cs.seeker_count,
    cs.supply_pct,
    ROUND(
        (COUNT(DISTINCT js.job_id) * 100.0 / (SELECT COUNT(*) FROM clean_jobs)) - cs.supply_pct,
        2
    ) AS raw_gap_pct,
    ROUND(
        (COUNT(DISTINCT js.job_id) * 100.0 / (SELECT COUNT(*) FROM clean_jobs)) / cs.supply_pct,
        2
    ) AS demand_to_supply_ratio
FROM clean_survey_skills cs
INNER JOIN dim_skills d
    ON cs.skill_name = d.skill_name
INNER JOIN job_skills js
    ON d.skill_name = js.skill_name
GROUP BY
    d.skill_name,
    d.skill_category,
    cs.seeker_count,
    cs.supply_pct;

-- 6. Preview the Top 10 tightest (least crowded) vs. most crowded skills
SELECT *
FROM vw_skill_gap
ORDER BY demand_to_supply_ratio DESC;
