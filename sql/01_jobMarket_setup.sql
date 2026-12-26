CREATE DATABASE job_market_analytics;
USE job_market_analytics;

SELECT COUNT(*) AS total_rows FROM raw_jobs;
DESCRIBE raw_jobs;
SELECT Job_ID, Job_Title, Experience_Level, Salary_LPA, Skills_Required, Date_Posted
FROM raw_jobs
LIMIT 5;
SELECT DISTINCT Experience_Level
FROM raw_jobs;


DROP TABLE IF EXISTS clean_jobs;

CREATE TABLE clean_jobs AS
SELECT
    TRIM(Job_ID) AS job_id,
    TRIM(Job_Title) AS job_title,
    TRIM(Company) AS company,
    TRIM(Company_Type) AS company_type,
    TRIM(Industry) AS industry,
    TRIM(City) AS city,
    TRIM(Location_Tier) AS location_tier,
    TRIM(Experience_Level) AS experience_level,
    CASE TRIM(Experience_Level)
        WHEN 'Fresher (0-1 yr)'  THEN 1
        WHEN 'Junior (1-3 yrs)'  THEN 2
        WHEN 'Mid (3-6 yrs)'     THEN 3
        WHEN 'Senior (6-10 yrs)' THEN 4
        WHEN 'Lead (10+ yrs)'    THEN 5
        ELSE 6
    END AS exp_sort_order,
    TRIM(Job_Type) AS job_type,
    TRIM(Work_Mode) AS work_mode,
    Salary_LPA AS salary_lpa,
    TRIM(Education_Required) AS education_required,
    Openings AS openings,
    Applicants AS applicants,
    Company_Rating AS company_rating,
    CAST(TRIM(Date_Posted) AS DATE) AS posted_date
FROM raw_jobs;


SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT job_id) AS unique_jobs,
    MIN(posted_date) AS earliest_date,
    MAX(posted_date) AS latest_date
FROM clean_jobs;




-- 4. Split comma-separated skills into a clean job_skills table
DROP TABLE IF EXISTS job_skills;

CREATE TABLE job_skills AS
SELECT DISTINCT
    TRIM(r.Job_ID) AS job_id,
    TRIM(
        SUBSTRING_INDEX(
            SUBSTRING_INDEX(r.Skills_Required, ',', nums.n),
            ',',
            -1
        )
    ) AS skill_name
FROM raw_jobs r
JOIN (
    SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
    UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8
    UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12
) AS nums
    ON nums.n <= 1 + (CHAR_LENGTH(r.Skills_Required) - CHAR_LENGTH(REPLACE(r.Skills_Required, ',', '')))
WHERE r.Skills_Required IS NOT NULL
  AND TRIM(r.Skills_Required) != '';


-- Check total split skill rows and unique skills
SELECT
    COUNT(*) AS total_skill_mentions,
    COUNT(DISTINCT skill_name) AS unique_skills
FROM job_skills;

-- Preview the Top 15 most demanded skills
SELECT
    skill_name,
    COUNT(*) AS job_count
FROM job_skills
GROUP BY skill_name
ORDER BY job_count DESC
LIMIT 15;


-- 5. View all 109 unique skills alphabetically before categorizing them
SELECT
    skill_name,
    COUNT(*) AS job_count
FROM job_skills
GROUP BY skill_name
ORDER BY skill_name ASC;



-- 6. Build the dim_skills lookup (Dimension) table for Technical vs Soft and Categories
DROP TABLE IF EXISTS dim_skills;

CREATE TABLE dim_skills AS
SELECT DISTINCT
    skill_name,
    CASE
        WHEN skill_name IN (
            'Agile', 'User Research', 'Roadmapping', 'Requirements Gathering',
            'Product Strategy', 'Team Leadership', 'Hiring', 'OKRs',
            'People Management', 'Publications'
        ) THEN 'Soft & Business'
        ELSE 'Technical'
    END AS skill_type,
    CASE
        WHEN skill_name IN ('Python', 'Java', 'JavaScript', 'TypeScript', 'C++', 'Kotlin', 'Swift', 'R', 'Solidity')
            THEN 'Programming Languages'
        WHEN skill_name IN ('SQL', 'Power BI', 'Excel', 'Tableau', 'Statistics', 'Data Visualization', 'Pandas', 'DAX', 'Data Modeling', 'A/B Testing')
            THEN 'Data, BI & Analytics'
        WHEN skill_name IN ('PostgreSQL', 'MongoDB', 'Firebase', 'Redis', 'Airflow', 'ETL', 'dbt', 'Spark', 'Kafka', 'Core Data')
            THEN 'Data Engineering & Databases'
        WHEN skill_name IN ('TensorFlow', 'NLP', 'Deep Learning', 'PyTorch', 'Scikit-learn', 'LLMs', 'Vector DBs', 'Machine Learning', 'OpenAI API', 'Prompt Engineering', 'RAG', 'LangChain', 'MLOps', 'MLflow', 'HuggingFace', 'Transformers', 'YOLO', 'OpenCV', 'BERT', 'SpaCy')
            THEN 'AI, ML & GenAI'
        WHEN skill_name IN ('AWS', 'Docker', 'Kubernetes', 'Terraform', 'Linux', 'Git', 'CI/CD', 'Azure', 'Jenkins', 'Ansible', 'GCP')
            THEN 'Cloud & DevOps'
        WHEN skill_name IN ('REST APIs', 'React', 'Node.js', 'Next.js', 'FastAPI', 'HTML/CSS', 'Microservices', 'Django', 'Redux', 'Hibernate', 'Maven', 'Spring Boot', 'Express.js', 'Tailwind CSS', 'CSS')
            THEN 'Backend & Web Dev'
        WHEN skill_name IN ('Figma', 'Android SDK', 'Jetpack Compose', 'Wireframing', 'Adobe XD', 'Prototyping', 'Xcode', 'SwiftUI')
            THEN 'Mobile & UI/UX Design'
        WHEN skill_name IN ('System Design', 'JIRA', 'Algorithms', 'Data Structures', 'Manual Testing', 'API Testing', 'Postman', 'Selenium', 'Code Review', 'Network Security', 'Ethical Hacking', 'Penetration Testing', 'SIEM')
            THEN 'CS, QA & Security'
        WHEN skill_name IN ('Web3.js', 'Smart Contracts', 'Ethereum')
            THEN 'Blockchain & Web3'
        WHEN skill_name IN ('Agile', 'User Research', 'Roadmapping', 'Requirements Gathering', 'Product Strategy', 'Team Leadership', 'Hiring', 'OKRs', 'People Management', 'Publications')
            THEN 'Soft, Product & Leadership'
        ELSE 'Other'
    END AS skill_category
FROM job_skills;


-- Verify every single skill got categorized cleanly (we expect 0 in 'Other')
SELECT
    skill_type,
    skill_category,
    COUNT(*) AS num_skills
FROM dim_skills
GROUP BY skill_type, skill_category
ORDER BY skill_type, num_skills DESC;
