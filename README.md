# HR Churn Analysis: What Drives High-Performing Employees to Quit?

An exploratory SQL and data storytelling project analyzing **14,999 historical employee records** to uncover the primary drivers of employee attrition, compare high-performer churn against the broader workforce, and deliver actionable retention recommendations.

---

## Business Questions
1. **What are the main drivers of employee churn?**
2. **Do high-performing employees leave for different reasons than the broader workforce?**
3. **What targeted interventions can leadership implement to reduce high-performer attrition?**

---

## Defining "High Performers"

Using the dataset's baseline average evaluation score (`0.716`), employees were segmented into **High Performers** (`10,167` employees, `67.8%` of the dataset) if they met at least one of the following KPI criteria:
* **Above-Average Evaluation:** `last_evaluation > 0.716`
* **Established Tenure:** `time_spend_company >= 4` years
* **High Workload / Engagement:** `number_project >= 5` projects

```sql
-- Calculate baseline average evaluation score
SELECT AVG(last_evaluation) AS avg_evaluation
FROM hrdata;
-- Result: 0.7161

-- Segment workforce into High vs. Low Performers in a master table
CREATE TABLE masterhrdata AS
SELECT *,
    CASE
        WHEN last_evaluation > 0.716
          OR time_spend_company >= 4
          OR number_project >= 5 THEN 'High Performer'
        ELSE 'Low Performer'
    END AS Performer
FROM hrdata;
```

---

## SQL Analysis & Key Results

### 1. Workplace Accidents vs. High-Performer Churn
```sql
SELECT work_accident, churn, COUNT(*) AS employee_count
FROM masterhrdata
WHERE Performer = 'High Performer'
GROUP BY 1, 2;
```

| Work Accident | Retained (`0`) | Churned (`1`) | Total High Performers | Churn Rate |
| :--- | :---: | :---: | :---: | :---: |
| **No (`0`)** | 6,703 | 1,920 | 8,623 | **22.3%** |
| **Yes (`1`)** | 1,448 | 96 | 1,544 | **6.2%** |

* **Insight:** Workplace accidents do not drive attrition—high performers involved in an accident actually churned at a significantly lower rate (`6.2%`) than those without (`22.3%`), indicating strong post-incident support.

---

### 2. Company Tenure & The "Year 4–5 Cliff"
```sql
SELECT
    CASE
        WHEN time_spend_company >= 7 THEN 'Long Duration (7+ yrs)'
        WHEN time_spend_company >= 4 THEN 'Medium Duration (4-6 yrs)'
        ELSE 'Short Duration (<= 3 yrs)'
    END AS Duration,
    churn,
    COUNT(*) AS employee_count
FROM masterhrdata
WHERE Performer = 'High Performer'
GROUP BY 1, 2;
```

| Tenure Tier | Retained (`0`) | Churned (`1`) | Total High Performers | Churn Rate |
| :--- | :---: | :---: | :---: | :---: |
| **Short Duration (`2–3 yrs`)** | 4,771 | 84 | 4,855 | **1.7%** |
| **Medium Duration (`4–6 yrs`)** | 2,816 | 1,932 | 4,748 | **40.7%** |
| **Long Duration (`7–10 yrs`)** | 564 | 0 | 564 | **0.0%** |

* **Year-by-Year Breakdown:** High-performer churn is minimal in **Year 2 (`2.0%`)** and **Year 3 (`1.6%`)**, spikes sharply in **Year 4 (`34.8%`)**, peaks in **Year 5 (`56.6%` — 833 left vs. 640 stayed)**, and remains elevated in **Year 6 (`29.1%`)**. Once employees pass Year 6, retention reaches **100%**.

---

### 3. Performance Evaluation Scores vs. Churn (All Employees)
```sql
SELECT
    CASE
        WHEN last_evaluation >= 0.8 THEN 'Great Evaluation (0.80+)'
        WHEN last_evaluation >= 0.5 THEN 'Fair Evaluation (0.50-0.79)'
        ELSE 'Poor Evaluation (< 0.50)'
    END AS Evaluation,
    churn,
    COUNT(*) AS employee_count
FROM masterhrdata
GROUP BY 1, 2;
```

| Evaluation Tier | Retained (`0`) | Churned (`1`) | Total Employees | Churn Rate | Share of All Churn |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Great (`0.80+`)** | 3,998 | 1,742 | 5,740 | **30.3%** | **48.8%** |
| **Fair (`0.50–0.79`)** | 6,451 | 1,240 | 7,691 | **16.1%** | **34.7%** |
| **Poor (`< 0.50`)** | 979 | 589 | 1,568 | **37.6%** | **16.5%** |

* **Insight:** Nearly half (**48.8%**) of all employees leaving the company hold top evaluation scores (`0.80+`), representing a **30.3% attrition rate** among top talent—a critical loss of institutional knowledge and output quality.

---

## Key Conclusions & Retention Recommendations

### Core Findings
* **The Mid-Tenure Bottleneck:** Both high-performing and regular employees churn due to the same structural pressures—most notably career stagnation and lack of upward mobility after 3+ years without promotion.
* **Retention Window:** Because **95.8% of all high-performer departures (`1,932` of `2,016`)** occur between Years 4 and 6, leadership must intervene proactively during **Year 3** before disengagement sets in.

### Actionable Recommendations
1. **Launch Year-3 Stay Interviews & Transparent Career Pathing:** Proactively engage high-performing staff during their 3rd year to clarify promotion timelines and address role stagnation before the Year 4–5 attrition spike.
2. **Introduce Non-Promotion Rewards:** Where management headcount is capped, retain top contributors through merit bonuses, high-visibility stretch projects, and expanded autonomy.
3. **Structured Mentorship & Leadership Tracks:** Pair mid-tenure high performers (`3–5 years`) with senior leaders (`7+ years`) and build individualized succession plans to create clear internal advancement pathways.

---

## SQL Techniques Demonstrated
* **Table Creation & Segmentation:** `CREATE TABLE ... AS SELECT` to materialize analytical flags (`masterhrdata`)
* **Conditional Logic:** Multi-tier `CASE WHEN` bucketing for performance, tenure, and evaluation tiers
* **Aggregations & Filtering:** `AVG()`, `COUNT()`, `GROUP BY`, column aliases (`AS`), and multi-condition `WHERE` filtering
