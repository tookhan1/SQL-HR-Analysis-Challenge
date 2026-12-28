-- ============================================================================
-- HR Churn Analysis: What Drives High-Performing Employees to Quit?
-- ============================================================================
-- The HR department reached out to understand what drives high-performing
-- employees to quit, providing an internal dataset of thousands of past
-- employees.
--
-- This project demonstrates both technical SQL skills and data storytelling
-- to translate analytical findings into practical retention strategies.

-- ----------------------------------------------------------------------------
-- 1. Well-Defined Business Questions
-- ----------------------------------------------------------------------------
-- 1. Report on the main drivers of employee churn.
-- 2. Determine if the reasons behind high-performer churn are the same as
--    for a regular employee.
-- 3. Provide recommendations on how to decrease employee churn.
--
-- Drilling Down:
-- - Question 1 & 3 are direct operational questions.
-- - Question 2 requires defining a clear, data-backed threshold for what
--   constitutes a "High Performer."

-- ----------------------------------------------------------------------------
-- 2. Research Criteria: Defining High Performers
-- ----------------------------------------------------------------------------
-- High performers are defined as employees who exceed baseline averages on
-- at least one of three core KPIs:
--   - Above-average evaluation score (> 0.716)
--   - Tenure of 4 years or more with the company (time_spend_company >= 4)
--   - Engaged in 5 or more projects (number_project >= 5)
--
-- Limit of this definition: it covers 67.8% of employees, and because tenure
-- is one of the rules, everyone with 4 or more years is included whatever
-- their evaluation. Section 5 uses the evaluation score alone.

-- Initial look at the dataset
SELECT *
FROM hrdata;

-- Calculate the baseline average evaluation score
SELECT AVG(last_evaluation) AS avg_evaluation
FROM hrdata;
-- Result: 0.7161017401159969

-- Preview High Performer vs. Low Performer segmentation
SELECT *,
    CASE
        WHEN last_evaluation > 0.716
          OR time_spend_company >= 4
          OR number_project >= 5 THEN 'High Performer'
        ELSE 'Low Performer'
    END AS Performer
FROM hrdata;

-- Materialize the Performer classification into a new master table
CREATE TABLE masterhrdata AS
SELECT *,
    CASE
        WHEN last_evaluation > 0.716
          OR time_spend_company >= 4
          OR number_project >= 5 THEN 'High Performer'
        ELSE 'Low Performer'
    END AS Performer
FROM hrdata;

-- Verify the new master table
SELECT *
FROM masterhrdata;

-- ----------------------------------------------------------------------------
-- 3. Work Accidents vs. High-Performer Churn
-- ----------------------------------------------------------------------------
-- Check whether workplace accidents correlate with high-performer attrition.

SELECT work_accident, churn, COUNT(*) AS employee_count
FROM masterhrdata
WHERE Performer = 'High Performer'
GROUP BY 1, 2;

-- Output:
-- work_accident | churn | count(*)
-- 0             | 0     | 6703
-- 1             | 0     | 1448
-- 0             | 1     | 1920
-- 1             | 1     | 96
--
-- Insight: 6.2% of those who had a work accident left, compared with 22.3% of
-- those who had not. Accidents do not line up with higher churn. The data does
-- not say why the rate is lower.

-- ----------------------------------------------------------------------------
-- 4. Time Spent with Company (Tenure Analysis)
-- ----------------------------------------------------------------------------
-- Analyze high-performer churn year-by-year based on company tenure.

SELECT time_spend_company, churn, COUNT(*) AS employee_count
FROM masterhrdata
WHERE Performer = 'High Performer'
GROUP BY 1, 2;

-- Output:
-- time_spend_company | churn | count(*)
-- 2                  | 0     | 1880
-- 2                  | 1     | 38
-- 3                  | 0     | 2891
-- 3                  | 1     | 46
-- 4                  | 0     | 1667
-- 4                  | 1     | 890
-- 5                  | 0     | 640
-- 5                  | 1     | 833
-- 6                  | 0     | 509
-- 6                  | 1     | 209
-- 7                  | 0     | 188
-- 8                  | 0     | 162
-- 10                 | 0     | 214
--
-- Insight: Churn is 34.8% in Year 4, 56.6% in Year 5 and 29.1% in Year 6, and
-- zero from Year 7. Years 4 and up cover every employee, because tenure of 4+
-- years puts someone in this group. Years 2 and 3 cover only part of the
-- company, so the next query counts everyone.

-- Tenure for all employees
SELECT
    time_spend_company,
    COUNT(*) AS employees,
    SUM(churn) AS employees_left,
    ROUND(100.0 * SUM(churn) / COUNT(*), 1) AS churn_rate_pct
FROM hrdata
GROUP BY time_spend_company
ORDER BY time_spend_company;

-- Output:
-- time_spend_company | employees | employees_left | churn_rate_pct
-- 2                  | 3244      | 53             | 1.6
-- 3                  | 6443      | 1586           | 24.6
-- 4                  | 2557      | 890            | 34.8
-- 5                  | 1473      | 833            | 56.6
-- 6                  | 718       | 209            | 29.1
-- 7                  | 188       | 0              | 0.0
-- 8                  | 162       | 0              | 0.0
-- 10                 | 214       | 0              | 0.0

-- Grouped Tenure Tiers (Short: <=3 yrs, Medium: 4-6 yrs, Long: 7+ yrs)
SELECT
    CASE
        WHEN time_spend_company >= 7 THEN 'long duration'
        WHEN time_spend_company >= 4 THEN 'medium duration'
        ELSE 'Low duration'
    END AS Duration,
    churn,
    COUNT(*) AS employee_count
FROM masterhrdata
WHERE Performer = 'High Performer'
GROUP BY 1, 2;

-- Output:
-- Duration        | churn | count(*)
-- long duration   | 0     | 564
-- Low duration    | 0     | 4771
-- Low duration    | 1     | 84
-- medium duration | 0     | 2816
-- medium duration | 1     | 1932

-- ----------------------------------------------------------------------------
-- 5. Employee Evaluations vs. Churn (All Employees)
-- ----------------------------------------------------------------------------
-- Segment evaluation scores (0.0 to 1.0 scale) into three tiers:
--   - Great Evaluation: 0.80+
--   - Fair Evaluation:  0.50 to 0.79
--   - Poor Evaluation:  Under 0.50

SELECT
    CASE
        WHEN last_evaluation >= 0.8 THEN 'Great Evaluation'
        WHEN last_evaluation >= 0.5 THEN 'Fair Evaluation'
        ELSE 'Poor Evaluation'
    END AS Evaluation,
    churn,
    COUNT(*) AS employee_count
FROM masterhrdata
GROUP BY 1, 2;

-- Output:
-- Evaluation       | churn | count
-- Great Evaluation | 0     | 3998
-- Great Evaluation | 1     | 1742
-- Fair Evaluation  | 0     | 6451
-- Fair Evaluation  | 1     | 1240
-- Poor Evaluation  | 0     | 979
-- Poor Evaluation  | 1     | 589
--
-- Insight: More employees left with a Great Evaluation (1,742) than with a
-- Fair (1,240) or Poor (589) evaluation. As a rate, churn is highest at both
-- ends: 37.6% Poor, 30.3% Great, 16.1% Fair.

-- ----------------------------------------------------------------------------
-- 6. Promotions vs. Churn (All Employees)
-- ----------------------------------------------------------------------------
-- promotion_last_5years is 1 when the employee was promoted in the last 5 years.

SELECT
    promotion_last_5years,
    COUNT(*) AS employees,
    SUM(churn) AS employees_left,
    ROUND(100.0 * SUM(churn) / COUNT(*), 1) AS churn_rate_pct
FROM hrdata
GROUP BY promotion_last_5years
ORDER BY promotion_last_5years;

-- Output:
-- promotion_last_5years | employees | employees_left | churn_rate_pct
-- 0                     | 14680     | 3552           | 24.2
-- 1                     | 319       | 19             | 6.0
--
-- Insight: Employees without a promotion left four times as often.

-- Is it the same for top-rated employees and everyone else?
SELECT
    CASE WHEN last_evaluation >= 0.8 THEN 'Great Evaluation' ELSE 'Everyone else' END AS rating,
    promotion_last_5years,
    COUNT(*) AS employees,
    SUM(churn) AS employees_left,
    ROUND(100.0 * SUM(churn) / COUNT(*), 1) AS churn_rate_pct
FROM hrdata
GROUP BY 1, 2
ORDER BY 1, 2;

-- Output:
-- rating           | promotion_last_5years | employees | employees_left | churn_rate_pct
-- Everyone else    | 0                     | 9043      | 1811           | 20.0
-- Everyone else    | 1                     | 216       | 18             | 8.3
-- Great Evaluation | 0                     | 5637      | 1741           | 30.9
-- Great Evaluation | 1                     | 103       | 1              | 1.0
--
-- Insight: Promoted employees leave less often in both groups, and the gap is
-- widest for the best performers.

-- Promotions by tenure
SELECT
    CASE
        WHEN time_spend_company >= 7 THEN '7+ years'
        WHEN time_spend_company >= 4 THEN '4-6 years'
        ELSE '2-3 years'
    END AS tenure,
    promotion_last_5years,
    COUNT(*) AS employees,
    SUM(churn) AS employees_left,
    ROUND(100.0 * SUM(churn) / COUNT(*), 1) AS churn_rate_pct
FROM hrdata
GROUP BY 1, 2
ORDER BY 1, 2;

-- Output:
-- tenure    | promotion_last_5years | employees | employees_left | churn_rate_pct
-- 2-3 years | 0                     | 9499      | 1624           | 17.1
-- 2-3 years | 1                     | 188       | 15             | 8.0
-- 4-6 years | 0                     | 4679      | 1928           | 41.2
-- 4-6 years | 1                     | 69        | 4              | 5.8
-- 7+ years  | 0                     | 502       | 0              | 0.0
-- 7+ years  | 1                     | 62        | 0              | 0.0
--
-- Insight: 11.0% of employees with 7+ years had been promoted (62 of 564),
-- against 1.5% of those in years 4 to 6 (69 of 4,748).

-- Top-rated employees in years 4 to 6
SELECT
    promotion_last_5years,
    COUNT(*) AS employees,
    SUM(churn) AS employees_left,
    ROUND(100.0 * SUM(churn) / COUNT(*), 1) AS churn_rate_pct
FROM hrdata
WHERE last_evaluation >= 0.8
  AND time_spend_company BETWEEN 4 AND 6
GROUP BY promotion_last_5years
ORDER BY promotion_last_5years;

-- Output:
-- promotion_last_5years | employees | employees_left | churn_rate_pct
-- 0                     | 2704      | 1696           | 62.7
-- 1                     | 21        | 1              | 4.8

-- ----------------------------------------------------------------------------
-- 7. What Else Could Matter: Pay, Workload and Early Leavers
-- ----------------------------------------------------------------------------

SELECT
    salary,
    COUNT(*) AS employees,
    SUM(churn) AS employees_left,
    ROUND(100.0 * SUM(churn) / COUNT(*), 1) AS churn_rate_pct
FROM hrdata
GROUP BY salary
ORDER BY churn_rate_pct DESC;

-- Output:
-- salary | employees | employees_left | churn_rate_pct
-- low    | 7316      | 2172           | 29.7
-- medium | 6446      | 1317           | 20.4
-- high   | 1237      | 82             | 6.6

-- Workload of top-rated employees (the source spells the column average_montly_hours)
SELECT
    churn,
    COUNT(*) AS employees,
    ROUND(AVG(average_montly_hours), 0) AS avg_monthly_hours,
    ROUND(AVG(number_project), 1) AS avg_projects
FROM hrdata
WHERE last_evaluation >= 0.8
GROUP BY churn
ORDER BY churn;

-- Output:
-- churn | employees | avg_monthly_hours | avg_projects
-- 0     | 3998      | 203               | 3.8
-- 1     | 1742      | 257               | 5.3

-- Employees who left within three years, by number of projects
SELECT
    CASE WHEN number_project = 2 THEN 'Two projects' ELSE 'Three or more' END AS projects,
    COUNT(*) AS employees_left,
    ROUND(AVG(last_evaluation), 2) AS avg_evaluation
FROM hrdata
WHERE churn = 1
  AND time_spend_company <= 3
GROUP BY 1
ORDER BY 2 DESC;

-- Output:
-- projects      | employees_left | avg_evaluation
-- Two projects  | 1535           | 0.51
-- Three or more | 104            | 0.73

-- Work accidents, all employees
SELECT
    work_accident,
    COUNT(*) AS employees,
    SUM(churn) AS employees_left,
    ROUND(100.0 * SUM(churn) / COUNT(*), 1) AS churn_rate_pct
FROM hrdata
GROUP BY work_accident
ORDER BY work_accident;

-- Output:
-- work_accident | employees | employees_left | churn_rate_pct
-- 0             | 12830     | 3402           | 26.5
-- 1             | 2169      | 169            | 7.8

-- ----------------------------------------------------------------------------
-- 8. Key Findings & Recommendations
-- ----------------------------------------------------------------------------
-- Key Findings:
-- 1. Main driver of churn: a lack of promotions. 24.2% of employees without one
--    left, against 6.0% of those promoted. For top-rated employees it is 30.9%
--    against 1.0%.
-- 2. Churn peaks in Years 4 and 5. After Year 6, the company keeps its people.
-- 3. High performers and regular employees leave for the same reason: promoted
--    employees left less often in both groups.
-- 4. Long hours and low pay add to it. Early leavers are a different group,
--    mostly with only two projects and weak evaluations.
-- These are patterns, not proof of cause. Exit interviews would help confirm.
--
-- Recommendations:
-- 1. Improve communication: be open about limited promotions and recognize
--    people's work, especially in Years 4 and 5.
-- 2. Alternative rewards: more responsibility, special projects, visibility,
--    freedom or merit bonuses.
-- 3. Career development: training, mentoring and skill programs.
-- 4. Succession planning: identify future leaders and give each a development
--    plan, so they are ready when senior staff retire.
-- 5. Feedback and engagement: involve employees in decisions, especially in
--    Years 4 and 5.
-- 6. Workload: check the hours and projects of the best performers.
-- Start in Year 3, before morale drops.
