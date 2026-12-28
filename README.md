# HR Churn Analysis: Who Leaves, and When?

A SQL analysis of **14,999 employee records** from an HR analytics challenge. The question from HR was: *what drives high-performing employees to quit?*

## What the data shows

- **3,571 employees left, or 23.8%.**
- **Nearly half of them (45.9%) left within their first three years.** The other 54.1% left in years 4 to 6.
- **The risk is highest in years 4 to 6.** 40.7% of the employees in that band left, compared with 16.9% of those with three years or less. Nobody with seven or more years left.
- **People at both ends of the evaluation scale leave most.** 30.3% of top-rated employees and 37.6% of the lowest-rated left, compared with 16.1% of those in the middle.

These queries show **who** leaves and **when**. They don't show **why**. None of them test pay, promotions, working hours or job satisfaction.

## Churn by tenure, all employees

| Tenure | Employees | Left | Churn rate | Share of everyone who left |
| :--- | ---: | ---: | ---: | ---: |
| 3 years or less | 9,687 | 1,639 | 16.9% | 45.9% |
| 4 to 6 years | 4,748 | 1,932 | **40.7%** | 54.1% |
| 7 years or more | 564 | 0 | 0.0% | 0.0% |

Within the middle band, churn was 34.8% in year 4, **56.6% in year 5** and 29.1% in year 6.

## Churn by evaluation score, all employees

| Evaluation | Employees | Left | Churn rate | Share of everyone who left |
| :--- | ---: | ---: | ---: | ---: |
| Great (0.80 and up) | 5,740 | 1,742 | 30.3% | 48.8% |
| Fair (0.50 to 0.79) | 7,691 | 1,240 | 16.1% | 34.7% |
| Poor (under 0.50) | 1,568 | 589 | **37.6%** | 16.5% |

```sql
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
```

## Why "high performer" needs care

The first definition put an employee in the high performer group if they met **any one** of three rules: an evaluation above the 0.716 average, four or more years of tenure, or five or more projects.

That group is too broad to answer the question:

- It holds 10,167 people, or 67.8% of the company.
- Tenure is one of the rules, so **everyone** with four or more years is in it, whatever their evaluation. Finding that the group leaves in years 4 to 6 partly repeats the definition.
- It hides early leavers. The group shows only 84 people leaving in the first three years, while the company lost 1,639.

So the tables above use all employees, and the evaluation score alone stands in for performance. The original queries are still in the SQL file.

The company-wide tenure figures come from the saved results. Everyone outside the group has three years or less, so the 1,555 leavers outside it are added to the 84 inside it.

## Work accidents

In the broad group, 6.2% of employees who had a work accident left, compared with 22.3% of those who hadn't. Accidents don't line up with higher churn. The data doesn't say why the rate is lower.

## What I would recommend

1. **Look at two moments, not one.** Check in with new hires during their first three years, and again before year 4, when the rate more than doubles.
2. **Treat top-rated leavers as their own problem.** Nearly half of everyone who left had a great evaluation.
3. **Find the cause before choosing a fix.** Test pay, promotion history, hours and satisfaction, and compare them with exit interviews, before spending on raises or career programs.

## SQL used

`CREATE TABLE ... AS SELECT`, multi-step `CASE WHEN` groups, `AVG`, `COUNT`, `GROUP BY` and filtering with `WHERE`.

## Files

- [`hr_churn_analysis.sql`](hr_churn_analysis.sql): every query, with its saved output and notes. The employee data isn't included.
