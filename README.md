# Hospital Patient & Cost Analytics (MySQL + Tableau)

An end-to-end healthcare data analytics project analyzing **27,891 patient encounters** across **~1,000 patients** (modeled on Massachusetts General Hospital records). Using **MySQL** for relational querying and **Tableau Public** for interactive visualization, this project uncovers multi-year admission trends, encounter duration splits, high-frequency vs. high-cost procedures, payer claim averages, and 30-day patient readmission behavior.

**Live Interactive Tableau Dashboard:**
https://public.tableau.com/app/profile/collins.maina/viz/HospitalAnalyticsDashboard_17970757215580/Dashboard1

---

## Dashboard Preview

![Hospital Analytics Dashboard](dashboard_preview.png)

---

## Dataset & Schema Overview

The relational dataset (`75,592` total records across `4` normalized tables) covers patient visits, procedures, and insurance coverage from 2011 to 2022:

| Table | Description | Key Fields |
| :--- | :--- | :--- |
| **`encounters`** | Patient visits, admission/discharge timestamps, encounter types, and claim costs (`27,891` rows) | `Id`, `START`, `STOP`, `PATIENT`, `PAYER`, `ENCOUNTERCLASS`, `TOTAL_CLAIM_COST`, `PAYER_COVERAGE` |
| **`patients`** | Patient demographics and geographic attributes | `Id`, `BIRTHDATE`, `DEATHDATE`, `FIRST`, `LAST`, `RACE`, `GENDER`, `CITY`, `STATE` |
| **`procedures`** | Medical procedures performed per encounter and base costs (`47,701` rows) | `START`, `STOP`, `PATIENT`, `ENCOUNTER`, `CODE`, `DESCRIPTION`, `BASE_COST` |
| **`payers`** | Insurance providers and coverage organizations | `Id`, `NAME`, `CITY`, `STATE_HEADQUARTERED` |

---

## Business Objectives & Key Findings

### Objective 1: Encounters Overview
* **Multi-Year Volume & Care Mix:** Sliced annual encounters (`2011–2022`) across six encounter classes (`ambulatory`, `outpatient`, `wellness`, `urgentcare`, `emergency`, and `inpatient`) using conditional aggregation (`SUM(CASE WHEN ...)`). Ambulatory and outpatient visits consistently account for the majority of hospital volume, with notable spikes in 2014 and 2021.
* **Encounter Length Distribution:** Calculated exact visit durations using `TIMESTAMPDIFF`:
  * **Under 24 Hours:** `26,739` encounters (**95.87%**)
  * **Over 24 Hours:** `1,152` encounters (**4.13%**)

### Objective 2: Cost & Coverage Insights
* **Zero Payer Coverage:** Evaluated encounters where `PAYER_COVERAGE = 0` to quantify out-of-pocket / uninsured exposure across total hospital visits.
* **Procedure Frequency vs. Cost:**
  * **Most Frequent Procedures:** Routine assessments led volume, topped by *Assessment of health and social care needs* (`4,596` procedures) and *Hospice care* (`4,098` procedures).
  * **Highest Average Cost Procedures:** Specialized surgical and diagnostic procedures drove the highest base costs despite lower volume.
* **Average Claim Cost by Payer:** Joined `encounters` with `payers` to benchmark claim costs—**Medicaid** (`$6,205` avg. claim) and **NO_INSURANCE** (`$5,593` avg. claim) recorded the highest average total claim costs per encounter.

### Objective 3: Patient Behavior & 30-Day Readmissions
* **Quarterly Unique Admissions:** Tracked active unique patient volume per quarter (`YEAR(START)`, `QUARTER(START)`) to monitor longitudinal patient retention and seasonal demand.
* **30-Day Readmission Tracking:** Used window functions (`LEAD(START) OVER (PARTITION BY PATIENT ORDER BY START)`) and `DATEDIFF` to identify patients returning within 30 days of discharge and rank the highest-readmission patients.

---

## Tools & Technical Skills Demonstrated

* **SQL (MySQL):** Multi-table `LEFT JOIN`s, Common Table Expressions (`CTEs`), Window Functions (`LEAD`), Conditional Aggregation (`CASE WHEN`), Date/Time calculations (`TIMESTAMPDIFF`, `DATEDIFF`, `QUARTER`), and local bulk data ingestion.
* **Data Visualization (Tableau Public):** Multi-table data modeling (Relationships), custom calculated fields, table calculations (`Percent of Total`), Top-N filtering, and interactive cross-filtering dashboards.

---

## Repository Structure

```text
├── create_hospital_db.sql             # Database schema setup & data ingestion script
├── hospital_analytics_questions.sql   # Complete MySQL queries for Objectives 1–3
├── dashboard_preview.png              # Screenshot of the Tableau Public dashboard
└── README.md                          # Project documentation & findings
```

---

## How to Run Locally

1. Clone this repository:
   ```bash
   git clone https://github.com/collinsmaina-data/hospital-analytics.git

   ```
2. Load the database into MySQL:
   ```bash
   mysql -u root --local-infile=1 < create_hospital_db.sql
   ```
3. Open `hospital_analytics_questions.sql` in VS Code (with SQLTools) or MySQL Workbench to execute the analysis queries.

---

## Author

**Collins Maina**  
* **Tableau Public:** https://public.tableau.com/app/profile/collins.maina/viz/HospitalAnalyticsDashboard_17970757215580/Dashboard1?publish=yes
* **LinkedIn:** https://linkedin.com/in/collinsmaina1997
* **GitHub:** https://github.com/collinsmaina-data


