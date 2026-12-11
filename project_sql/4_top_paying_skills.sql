/*
Question: What are the top skills based on salary?
-Look at the average salary associated with each skill for Data Analyst positions
-Focuses on roles with specified salaries, regardless of location
-Why? It reveals how different skills impact salary levels for Data Analysts
*/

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

/*
-Specialised engineering skills pay most. Solidity (~$179K), Couchbase, Golang, and DevOps tools like Terraform, VMware and Puppet (~$130K to $148K) outrank analyst tools. Pay rises as the work shifts from analysing data to building and running systems. Ignore SVN ($400K), which is almost certainly an outlier from very few postings.
-Niche beats common. Rarer skills (Solidity, DataRobot, Kafka) earn more than widely held ML libraries like PyTorch and Keras (~$125K to $127K). SQL doesn't appear at all, which fits it being a baseline requirement rather than a pay differentiator.
-Take these as directional. The list gives averages without job counts, so a few postings could inflate any figure. The best route looks like SQL, Python and a BI tool as the base, then a specialisation in cloud/DevOps, streaming data or ML tooling.

[
  {
    "skill_id": 224,
    "skills": "svn",
    "avg_salary": "400000.00"
  },
  {
    "skill_id": 38,
    "skills": "solidity",
    "avg_salary": "179000.00"
  },
  {
    "skill_id": 65,
    "skills": "couchbase",
    "avg_salary": "160515.00"
  },
  {
    "skill_id": 206,
    "skills": "datarobot",
    "avg_salary": "155485.50"
  },
  {
    "skill_id": 27,
    "skills": "golang",
    "avg_salary": "155000.00"
  },
  {
    "skill_id": 109,
    "skills": "mxnet",
    "avg_salary": "149000.00"
  },
  {
    "skill_id": 119,
    "skills": "dplyr",
    "avg_salary": "147633.33"
  },
  {
    "skill_id": 73,
    "skills": "vmware",
    "avg_salary": "147500.00"
  },
  {
    "skill_id": 212,
    "skills": "terraform",
    "avg_salary": "146733.83"
  },
  {
    "skill_id": 250,
    "skills": "twilio",
    "avg_salary": "138500.00"
  },
  {
    "skill_id": 220,
    "skills": "gitlab",
    "avg_salary": "134126.00"
  },
  {
    "skill_id": 98,
    "skills": "kafka",
    "avg_salary": "129999.16"
  },
  {
    "skill_id": 222,
    "skills": "puppet",
    "avg_salary": "129820.00"
  },
  {
    "skill_id": 100,
    "skills": "keras",
    "avg_salary": "127013.33"
  },
  {
    "skill_id": 101,
    "skills": "pytorch",
    "avg_salary": "125226.20"
  }
]
*/