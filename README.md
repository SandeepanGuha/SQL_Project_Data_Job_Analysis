# SQL Project: Data Job Market Analysis

## Introduction

Dive into the data analyst job market. This project uses SQL to explore **top-paying jobs**, **the skills those jobs ask for**, **the most in-demand skills**, **the skills that pay the most**, and **where high demand meets high salary**.

SQL queries are in the [project_sql](/project_sql/) folder.

## Background

I wanted a clear, data-backed answer to a practical question: *which skills should an aspiring data analyst learn to be both employable and well paid?*

The data contains job postings with titles, companies, salaries, locations and the skills each posting requires. I answered the question with five SQL queries, each building on the last:

1. What are the top-paying data analyst jobs?
2. What skills do those top-paying jobs require?
3. What skills are most in demand overall?
4. Which skills are associated with the highest salaries?
5. Which skills are both high-demand and high-paying (the best ones to learn)?

## Tools I Used

- **SQL**: the core language for querying and analysing the job data.
- **PostgreSQL**: the database system used to store and query the postings.
- **Visual Studio Code**: the editor for writing and running queries.
- **Git & GitHub**: version control and sharing the scripts and analysis.

## The Analysis

Each query targets one aspect of the data analyst job market.

### 1. Top-Paying Data Analyst Jobs

I filtered data analyst postings with a stated average yearly salary and ranked them from highest to lowest, keeping the top results.

```sql
-- project_sql/1_top_paying_jobs.sql
SELECT
    job_id,
    job_title,
    name as company_name,
    job_location,
    job_schedule_type,
    salary_year_avg,
    job_posted_date
FROM 
    job_postings_fact
LEFT JOIN company_dim ON job_postings_fact.company_id=company_dim.company_id
WHERE 
    job_title_short='Data Analyst' 
    AND salary_year_avg IS NOT NULL
    AND job_location='Anywhere'
ORDER BY salary_year_avg DESC
LIMIT 10
```

**Findings**
- The top-paying roles range from roughly **$184K to $256K** a year.
- The highest is the **Associate Director, Data Insights** role at **AT&T (~$255.8K)**, followed by a **Data Analyst, Marketing** role at **Pinterest (~$232K)** and a data analyst role at **UCLA Health (~$217K)**.
- Titles vary widely, from Data Analyst to Principal Data Analyst to Director, so the highest pay comes with seniority as much as with the analyst label.

![Top-paying data analyst jobs](project_sql/assets/q1_top_paying_jobs.png)

### 2. Skills for Top-Paying Jobs

I joined the top-paying jobs from query 1 with the skills table to see what those employers actually ask for.

```sql
-- project_sql/2_top_paying_job_skills.sql
WITH top_paying_jobs AS(
    SELECT
        job_id,
        job_title,
        name as company_name,
        salary_year_avg
    FROM 
        job_postings_fact
    LEFT JOIN company_dim ON job_postings_fact.company_id=company_dim.company_id
    WHERE 
        job_title_short='Data Analyst' 
        AND salary_year_avg IS NOT NULL
        AND job_location='Anywhere'
    ORDER BY salary_year_avg DESC
    LIMIT 10
)

SELECT
    top_paying_jobs.job_id,
    job_title,
    company_name,
    salary_year_avg,
    skills
FROM 
    top_paying_jobs
INNER JOIN skills_job_dim ON skills_job_dim.job_id=top_paying_jobs.job_id
INNER JOIN skills_dim ON skills_job_dim.skill_id=skills_dim.skill_id
ORDER BY 
    salary_year_avg DESC
```

**Findings** (8 jobs, 66 skill entries)

| Skill | Jobs (of 8) |
|---|---|
| SQL | 8 |
| Python | 7 |
| Tableau | 6 |
| R | 4 |
| Excel, Pandas, Snowflake | 3 each |

- **SQL appears in every top-paying job** and Python in nearly all, so they are the baseline.
- **Tableau** is far more common than Power BI (6 jobs vs 2) among these roles.
- **Cloud and data platforms** (Snowflake, Azure, AWS, Databricks, PySpark) show up mostly in the highest-paying listings.
- **Collaboration tools** (Jira, Confluence, Bitbucket, Atlassian) appear together, pointing to team-based, agile environments.
- Seniority and skill count go together: the AT&T role lists **14 skills**, the most, and pays the most.

### 3. Most In-Demand Skills

I counted how often each skill appears across all data analyst postings to find what employers want most.

```sql
-- project_sql/3_top_demanded_skills.sql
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
```

**Findings** (top 5 skills by number of postings)

| Skill | Postings |
|---|---|
| SQL | 92,628 |
| Excel | 67,031 |
| Python | 57,326 |
| Tableau | 46,554 |
| Power BI | 39,468 |

- **SQL is the most demanded skill by a clear margin**, appearing in about 38% more postings than Excel in second place.
- **Excel is still a major requirement**, ahead of Python, so spreadsheet fundamentals matter alongside coding.
- **Tableau and Power BI both rank in the top 5**, so a BI tool is a standard expectation.

### 4. Skills Based on Salary

I calculated the average salary for each skill to see which ones are linked to the highest pay.

```sql
-- project_sql/4_top_paying_skills.sql
SELECT
    --job_postings_fact.job_id,
    --job_title,
    skills_dim.skill_id,
    skills,
    ROUND(AVG(salary_year_avg),2) AS avg_salary
FROM job_postings_fact
INNER JOIN skills_job_dim ON skills_job_dim.job_id=job_postings_fact.job_id
INNER JOIN skills_dim ON skills_dim.skill_id=skills_job_dim.skill_id
WHERE 
    job_title_short='Data Analyst'
    AND salary_year_avg IS NOT NULL
GROUP BY skills_dim.skill_id
ORDER BY avg_salary DESC
LIMIT 15
```

**Findings** (top average salaries)

| Skill | Avg salary |
|---|---|
| SVN | $400,000 |
| Solidity | $179,000 |
| Couchbase | $160,515 |
| DataRobot | $155,486 |
| Golang | $155,000 |
| MXNet | $149,000 |
| dplyr | $147,633 |
| VMware | $147,500 |
| Terraform | $146,734 |
| Twilio | $138,500 |
| GitLab | $134,126 |
| Kafka | $129,999 |
| Puppet | $129,820 |
| Keras | $127,013 |
| PyTorch | $125,226 |

- **Specialised engineering skills pay most**: blockchain (Solidity), backend (Golang), databases (Couchbase, Kafka) and DevOps tools (Terraform, VMware, Puppet) outrank typical analyst tools.
- **Rarer skills beat common ones.** Widely held ML libraries like PyTorch and Keras sit at the bottom of this list.
- **SVN ($400K) is an outlier.** It is a legacy tool and the figure most likely comes from very few postings, so I did not read much into it.
- SQL does not appear here, which fits it being a requirement for almost every job rather than something that raises pay.

![Top-paying skills](project_sql/assets/q4_top_paying_skills.png)

### 5. Most Optimal Skills to Learn

I combined demand (query 3) and average salary (query 4) to find skills that are both in demand and well paid.

```sql
-- project_sql/5_optimal_skills.sql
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
```

**Findings** (selected skills, ranked by average salary)

| Skill | Postings | Avg salary |
|---|---|---|
| Go | 27 | $115,320 |
| Confluence | 11 | $114,210 |
| Hadoop | 22 | $113,193 |
| Snowflake | 37 | $112,948 |
| Azure | 34 | $111,225 |
| BigQuery | 13 | $109,654 |
| AWS | 32 | $108,317 |
| Java | 17 | $106,906 |
| Oracle | 37 | $104,534 |
| Looker | 49 | $103,795 |
| Python | 236 | $101,397 |
| R | 148 | $100,499 |
| Tableau | 230 | $99,288 |
| SAS | 63 | $98,902 |

- **Cloud and big-data skills offer the best balance of demand and pay.** Snowflake (37 postings, ~$113K), Azure (34, ~$111K) and AWS (32, ~$108K) combine solid demand with above-average salaries.
- **Python, R and Tableau have by far the most postings** (236, 148 and 230) but sit around $99K to $101K, so they are high demand with average pay.
- **Programming languages beyond Python pay more.** Go (~$115K) and Java (~$107K) earn more than the core analytics tools, but with far fewer postings.
- **Small samples need caution.** Confluence has only 11 postings, so its high average is less reliable than Snowflake's or Azure's.
- The counts here are much lower than in Query 3 because this query only covers postings that list a salary.

![Most optimal skills](project_sql/assets/q5_optimal_skills.png)

## What I Learned

- **Building queries step by step.** Using CTEs so one query's output feeds the next (top jobs → their skills).
- **Joining multiple tables** (job postings, skills link table, skills table) to connect jobs with the skills they require.
- **Aggregation for insight**, with `COUNT()`, `AVG()` and `GROUP BY` to turn raw postings into demand and salary figures.
- **Reading data critically.** Averages without sample sizes can mislead (SVN is a clear example), and a skill's average pay also reflects the seniority of the jobs that list it.
- **Turning a vague question into an analysis.** Breaking "what should I learn?" into five focused, answerable queries.

## Conclusion

### Insights

1. **SQL and Python are the foundation.** SQL is the most demanded skill overall (92,628 postings) and appears in every top-paying job, with Python in nearly all of them.
2. **Add a BI tool.** Tableau and Power BI are both in the top 5 for demand, and Tableau is the most common among top-paying roles.
3. **Specialise to earn more.** The highest average salaries go to niche engineering skills such as cloud and DevOps tooling, streaming and NoSQL databases, and blockchain. The best balance of demand and pay comes from cloud and data platforms like Snowflake, Azure and AWS.
4. **Seniority drives pay.** The best-paid roles are principal and director level and list more skills.
5. **Treat small samples with care.** The top-paying set is only a handful of jobs, so the results are directional rather than conclusive.

### Closing Thoughts

This project sharpened my SQL skills and gave me a data-backed view of the job market. For anyone targeting data analyst roles, the path is clear: master SQL and Python, add a BI tool, then specialise in an in-demand area to stand out. Skills and salaries keep changing, so this analysis is best repeated on fresh data.
