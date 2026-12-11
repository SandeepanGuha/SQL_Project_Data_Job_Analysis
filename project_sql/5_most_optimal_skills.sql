/*
Question: What are the most optimal skills to learn(high demand and high paying)?
-Identify skills in high demand and associated with high average salaries for Data Analyst roles
-Concentrates on remote positions with specified salaries
-Why? Targets skills that offer job security and financial benefits
*/

WITH skills_demand AS(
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
        AND salary_year_avg IS NOT NULL
        AND job_work_from_home=TRUE
    GROUP BY skills_dim.skill_id
)    ,average_salary AS(
    SELECT
        skills_dim.skill_id,
        skills,
        ROUND(AVG(salary_year_avg),2) AS avg_salary
    FROM job_postings_fact
    INNER JOIN skills_job_dim ON skills_job_dim.job_id=job_postings_fact.job_id
    INNER JOIN skills_dim ON skills_dim.skill_id=skills_job_dim.skill_id
    WHERE 
        job_title_short='Data Analyst'
        AND salary_year_avg IS NOT NULL
        AND job_work_from_home=TRUE
    GROUP BY skills_dim.skill_id
)    

SELECT 
    skills_demand.skill_id,
    skills_demand.skills,
    skill_count,
    avg_salary
FROM 
    skills_demand
INNER JOIN average_salary ON skills_demand.skill_id=average_salary.skill_id
WHERE skill_count>10
ORDER BY
    avg_salary DESC,
    skill_count DESC
LIMIT 25