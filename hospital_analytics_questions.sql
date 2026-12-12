-- Connect to database (MySQL only)


-- OBJECTIVE 1: ENCOUNTERS OVERVIEW

-- a. How many total encounters occurred each year?
SELECT YEAR(START) AS yr, COUNT(*) AS total_encounters
FROM hospital_db.encounters
GROUP BY yr
ORDER BY yr;


-- b. For each year, what percentage of all encounters belonged to each encounter class
-- (ambulatory, outpatient, wellness, urgent care, emergency, and inpatient)?
SELECT YEAR(START) AS yr,
       ROUND(SUM(CASE WHEN ENCOUNTERCLASS = 'ambulatory' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS ambulatory,
       ROUND(SUM(CASE WHEN ENCOUNTERCLASS = 'outpatient' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS outpatient,
       ROUND(SUM(CASE WHEN ENCOUNTERCLASS = 'wellness' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS wellness,
       ROUND(SUM(CASE WHEN ENCOUNTERCLASS = 'urgentcare' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS urgent_care,
       ROUND(SUM(CASE WHEN ENCOUNTERCLASS = 'emergency' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS emergency,
       ROUND(SUM(CASE WHEN ENCOUNTERCLASS = 'inpatient' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS inpatient
FROM hospital_db.encounters
GROUP BY yr
ORDER BY yr;



-- c. What percentage of encounters were over 24 hours versus under 24 hours?
SELECT SUM(CASE WHEN TIMESTAMPDIFF(HOUR, START, STOP) >= 24 THEN 1 ELSE 0 END) AS over_24_hrs_count,
       SUM(CASE WHEN TIMESTAMPDIFF(HOUR, START, STOP) < 24 THEN 1 ELSE 0 END) AS under_24_hrs_count,
       ROUND(SUM(CASE WHEN TIMESTAMPDIFF(HOUR, START, STOP) >= 24 THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS over_24_hrs_pct,
       ROUND(SUM(CASE WHEN TIMESTAMPDIFF(HOUR, START, STOP) < 24 THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS under_24_hrs_pct
FROM hospital_db.encounters;


-- OBJECTIVE 2: COST & COVERAGE INSIGHTS

-- a. How many encounters had zero payer coverage, and what percentage of total encounters does this represent?
SELECT SUM(CASE WHEN PAYER_COVERAGE = 0 THEN 1 ELSE 0 END) AS zero_coverage_count,
       ROUND(SUM(CASE WHEN PAYER_COVERAGE = 0 THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS zero_coverage_pct
FROM hospital_db.encounters;


-- b. What are the top 10 most frequent procedures performed and the average base cost for each?
SELECT CODE,
       DESCRIPTION,
       COUNT(*) AS num_procedures,
       AVG(BASE_COST) AS avg_base_cost
FROM hospital_db.procedures
GROUP BY CODE, DESCRIPTION
ORDER BY num_procedures DESC
LIMIT 10;


-- c. What are the top 10 procedures with the highest average base cost and the number of times they were performed?
SELECT CODE,
       DESCRIPTION,
       AVG(BASE_COST) AS avg_base_cost,
       COUNT(*) AS num_procedures
FROM hospital_db.procedures
GROUP BY CODE, DESCRIPTION
ORDER BY avg_base_cost DESC
LIMIT 10;



-- d. What is the average total claim cost for encounters, broken down by payer?
SELECT p.NAME AS payer_name,
       AVG(e.TOTAL_CLAIM_COST) AS avg_total_claim_cost
FROM hospital_db.encounters e
LEFT JOIN hospital_db.payers p
       ON e.PAYER = p.Id
GROUP BY p.NAME
ORDER BY avg_total_claim_cost DESC;

-- OBJECTIVE 3: PATIENT BEHAVIOR ANALYSIS

-- a. How many unique patients were admitted each quarter over time?
SELECT YEAR(START) AS yr,
       QUARTER(START) AS qtr,
       COUNT(DISTINCT PATIENT) AS num_unique_patients
FROM hospital_db.encounters
GROUP BY yr, qtr
ORDER BY yr, qtr;


-- b. How many patients were readmitted within 30 days of a previous encounter?
WITH next_encounters AS (
    SELECT PATIENT,
           START,
           STOP,
           LEAD(START) OVER (PARTITION BY PATIENT ORDER BY START) AS next_start
    FROM hospital_db.encounters
)
SELECT COUNT(DISTINCT PATIENT) AS num_readmitted_patients
FROM next_encounters
WHERE DATEDIFF(next_start, STOP) < 30;



-- c. Which patients had the most readmissions?
WITH next_encounters AS (
    SELECT PATIENT,
           START,
           STOP,
           LEAD(START) OVER (PARTITION BY PATIENT ORDER BY START) AS next_start
    FROM hospital_db.encounters
)
SELECT ne.PATIENT,
       p.FIRST,
       p.LAST,
       COUNT(*) AS num_readmissions
FROM next_encounters ne
LEFT JOIN hospital_db.patients p
       ON ne.PATIENT = p.Id
WHERE DATEDIFF(ne.next_start, ne.STOP) < 30
GROUP BY ne.PATIENT, p.FIRST, p.LAST
ORDER BY num_readmissions DESC;

-- Final Project Question
-- Answer the following question to validate your completed project.
-- How many readmissions did the patient with the 5th most readmissions have?

WITH next_encounters AS (
    SELECT PATIENT,
           START,
           STOP,
           LEAD(START) OVER (PARTITION BY PATIENT ORDER BY START) AS next_start
    FROM hospital_db.encounters
)
SELECT ne.PATIENT,
       p.FIRST,
       p.LAST,
       COUNT(*) AS num_readmissions
FROM next_encounters ne
LEFT JOIN hospital_db.patients p
       ON ne.PATIENT = p.Id
WHERE DATEDIFF(ne.next_start, ne.STOP) <= 30
GROUP BY ne.PATIENT, p.FIRST, p.LAST
ORDER BY num_readmissions DESC
LIMIT 10;

