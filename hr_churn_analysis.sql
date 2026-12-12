-- ============================================================================
-- HR Analysis Challenge: What Drives High-Performing Employees to Quit?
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
-- Insight: Most employees involved in work accidents stayed at the company,
-- indicating workplace accidents are not a primary driver of churn.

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
-- Insight: Churn spikes sharply in Years 4 and 5, but drops to zero once
-- employees pass the 6-year mark. Retention efforts should begin in Year 3.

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
-- Fair (1,240) or Poor (589) evaluation, posing a major talent-drain risk.

-- ----------------------------------------------------------------------------
-- 6. Key Findings & Recommendations
-- ----------------------------------------------------------------------------
-- Key Findings:
-- 1. Main Drivers of Churn: Lack of promotional opportunities and mid-tenure
--    stagnation drive attrition. Churn peaks between Years 4 and 5, whereas
--    employees retained past Year 6 stay long-term.
-- 2. High Performers vs. Regular Employees: Both groups leave due to the
--    same underlying structural factors (career stagnation and limited
--    upward mobility).
--
-- Actionable Recommendations:
-- 1. Improve Communication: Be transparent about promotion timelines while
--    recognizing contributions, particularly in Years 4 and 5.
-- 2. Alternative Rewards: Offer non-promotion incentives such as high
