SELECT * FROM hr;

Alter table  hr
change column п»їid emp_id varchar(20) NULL;

describe hr;
select birthdate from `human resources`;

SET sql_safe_updates = 0;

UPDATE hr
SET birthdate = CASE
  WHEN birthdate LIKE '%/%' THEN date_format(str_to_date(birthdate,'%m/%d/%Y'),'%Y-%m-%d')
  WHEN birthdate LIKE '%-%' THEN date_format(str_to_date(birthdate,'%m-%d-%Y'),'%Y-%m-%d')
  ELSE null
end;  

SELECT birthdate FROM hr;

Alter table hr
MODIFY COLUMN birthdate DATE;

describe hr;

UPDATE hr
SET hire_date = CASE
  WHEN hire_date LIKE '%/%' THEN date_format(str_to_date(hire_date,'%m/%d/%Y'),'%Y-%m-%d')
  WHEN hire_date LIKE '%-%' THEN date_format(str_to_date(hire_date,'%m-%d-%Y'),'%Y-%m-%d')
  ELSE null
end;  

Select hire_date From hr;

ALTER TABLE hr
MODIFY COLUMN hire_date DATE;

UPDATE hr
SET termdate = NULL
WHERE termdate = '';


UPDATE hr
SET termdate = date(str_to_date(termdate,'%Y-%m-%d %H:%i:%s UTC'))
WHERE termdate IS NOT NULL AND termdate !='';

ALTER TABLE hr
MODIFY COLUMN termdate DATE;

SELECT termdate FROM hr;
ALTER TABLE hr ADD column age INT;

UPDATE hr
SET age = timestampdiff(YEAR, birthdate,CURDATE());
SELECT birthdate,age FROM hr;
---
SELECT 
    MIN(age) as youngest,
    max(age)  as oldest
From hr;    
---
SELECT count(*) from hr WHERE age < 18;

-- Questions 
-- 1. Gender
SELECT gender,count(*) as count
FROM hr
WHERE age >= 18 
GROUP BY gender;

-- 2.What is the race breakdown of employees in the company?
SELECT race,count(*) as count
From hr
WHERE age >= 18 
GROUP BY race
ORDER by count Desc;

-- 3. What is the age distribution of employees in the company?
Select 
     min(age) as youngest,
     max(age) as oldest
FROM HR WHERE age >= 18;

Select 
    Case
    WHEN age >= 18 AND age <=24 THEN '18-24'
	WHEN age >= 25 AND age <=34 THEN '25-34'
	WHEN age >= 35 AND age <=44 THEN '35-44'
    WHEN age >= 45 AND age <=54 THEN '45-54'
	WHEN age >= 55 AND age <=64 THEN '55-64'
    ELSE '65+'
  END AS age_group,gender,
  count(*) as count
FROM hr
Where age >= 18
GROUP BY age_group,gender
ORDER BY age_group, gender;

-- 4.How many employees work at headquarters versus remote location?
SELECT location, count(*) as count
From hr
Where age >= 18
GROUP BY location;

-- 5.what is the average length of employment for employees who have been terminated?
SELECT
    round(avg(datediff(termdate,hire_date))/365,0) As avg_length_employment
    From hr
    Where termdate <= curdate() And age >= 18;
-- 6. How does the gender distribution vary across departments and job titles?  
  select department, gender,count(*) as count
  From hr
  where age >= 18
  GROUP BY department, gender
  ORDER BY department;
  
 -- 7. what is the distribution of job titles across the company?
 select jobtitle, count(*) as count
 FROM hr
 WHERE age >= 18
 group by jobtitle
 ORDER by jobtitle DESC;
 
 -- 8. Which department has the highest turnover rat?
 SELECT department,
 total_count,
 terminated_count,
 terminated_count/total_count  as termination_rate
 FROM (
      SELECT department,
      count(*) as total_count,
      SUM(case when termdate <= curdate()THEN 1 ELSE 0 END) AS terminated_count
      FROM hr
      Where age >= 18
      GROUP BY department
      )  as subquery
      ORDER BY termination_rate DESC;
      
-- 9.What is the distribution of employees across locations by city and state?
SELECT location_state,count(*) as count
from hr
where age >= 18
group by location_state
order by count desc;

-- 10. how has the company's employee changed over time based on hire and term dates?
select 
      year,
      hires,
      terminations,
      hires - terminations as net_change,
      round((hires - terminations)/hires * 100,2) as net_change_percent
From (  
    select
    YEAR(hire_date)as year,
    count(*) as hires,
    sum(case when termdate <= curdate()THEN 1 ELSE 0 END) AS  terminations
    from hr
    where age >= 18
    group by YEAR(hire_date)
) as subquery
order by year asc;
-- 11.  what is  the tenure distribution for each department?
SELECT department, round(avg(datediff(termdate,hire_date)/365),0) as avg_tenure
from hr
where termdate <= curdate() and age >= 18
group by department;

--