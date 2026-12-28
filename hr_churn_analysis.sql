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
-- company, so they understate early churn (see section 6).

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
-- 6. Key Findings & Recommendations
-- ----------------------------------------------------------------------------
-- Churn by tenure for all employees, worked out from the outputs above:
--   All leavers (section 5):              1,742 + 1,240 + 589 = 3,571 of 14,999
--   Leavers in the group (section 4):     84 + 1,932          = 2,016
--   Leavers outside the group:            3,571 - 2,016       = 1,555
--   Everyone outside the group has 3 years or less, so:
--   3 years or less:  84 + 1,555 = 1,639 left of 9,687 (16.9%)
--   4 to 6 years:                  1,932 left of 4,748 (40.7%)
--   7 years or more:                   0 left of   564 (0.0%)
--
-- Key Findings:
-- 1. 45.9% of everyone who left did so within three years. The other 54.1%
--    left in Years 4 to 6, where the churn rate is highest.
-- 2. Top-rated and lowest-rated employees both leave more often than those in
--    the middle.
-- 3. Main driver, in my view: a lack of promotions. Churn jumps in Years 4 and
--    5, when people expect to move up. Top-rated employees leave almost twice as
--    often as those in the middle, and nobody leaves after Year 6.
--    This is an interpretation. The queries do not include promotion records, so
--    that is the first thing to check with HR.
--
-- Recommendations:
-- 1. Improve communication: be open about promotion openings from Year 3.
-- 2. Alternative rewards: more responsibility, special projects, visibility.
-- 3. Career development: training and mentoring.
-- 4. Succession planning: spot future leaders early and develop them.
-- 5. Feedback: check in during the first three years and before Year 4, and use
--    exit interviews to test whether promotions are the reason.
