/*
Question: What are the most in-demand skills for data analysts?
-Identify the top 5 in-demand skills for a data analyst
-Focus on all job postings
-Why? Retrieves top 5 skills with highest demand in job market
*/

SELECT
    skills_dim.skill_id,
    skills,
    COUNT(*) AS skill_count
FROM
    job_postings_fact
INNER JOIN skills_job_dim ON skills_job_dim.job_id=job_postings_fact.job_id
INNER JOIN skills_dim ON skills_dim.skill_id=skills_job_dim.skill_id
WHERE
    job_title_short='Data Analyst'
GROUP BY skills_dim.skill_id
ORDER BY skill_count DESC
LIMIT 5