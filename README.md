# HR Churn Analysis: What Drives High-Performing Employees to Quit?

A SQL analysis of **14,999 employee records** from an HR analytics challenge. The HR department's question was: *what drives high-performing employees to quit?*

## The answer: a lack of promotions

| | Employees | Left | Churn rate |
| :--- | ---: | ---: | ---: |
| **Everyone, not promoted** in the last five years | 14,680 | 3,552 | **24.2%** |
| Everyone, promoted | 319 | 19 | 6.0% |
| **Top-rated, not promoted** | 5,637 | 1,741 | **30.9%** |
| Top-rated, promoted | 103 | 1 | 1.0% |

Only 2.1% of employees were promoted in five years. Among top-rated people with four to six years at the company and no promotion, **62.7% left**.

## Who leaves, and when

- **3,571 employees left, or 23.8%.**
- **The risk peaks in years 4 and 5.** Churn is 34.8% in year 4 and 56.6% in year 5. Nobody with seven or more years left.
- **More people left with a great evaluation than with any other.** They are 48.8% of everyone who left.

| Tenure | Employees | Left | Churn rate |
| :--- | ---: | ---: | ---: |
| 2 years | 3,244 | 53 | 1.6% |
| 3 years | 6,443 | 1,586 | 24.6% |
| 4 years | 2,557 | 890 | 34.8% |
| 5 years | 1,473 | 833 | **56.6%** |
| 6 years | 718 | 209 | 29.1% |
| 7 years or more | 564 | 0 | 0.0% |

| Evaluation | Employees | Left | Churn rate |
| :--- | ---: | ---: | ---: |
| Great (0.80 and up) | 5,740 | 1,742 | 30.3% |
| Fair (0.50 to 0.79) | 7,691 | 1,240 | 16.1% |
| Poor (under 0.50) | 1,568 | 589 | 37.6% |

## What I take from it

1. **Lack of promotions is the main driver.** Many high performers who left had been there for years without moving up.
2. **Year 6 is the finish line.** Up to year 5, the longer someone stays, the more likely they are to quit. After year 6, the company keeps them. Of the people with seven or more years, 11.0% had been promoted, against 1.5% of those in years 4 to 6. If the company can promote people, or find other ways to keep them until then, it will hold on to far more of them.
3. **After three years, people start to think about their future.** By then they have proven they can do the job and like the culture enough to stay. They are also the hardest to replace.
4. **The reason is the same for high performers and everyone else.** Promoted employees left less often in both groups: 1.0% against 30.9% for the top-rated, and 8.3% against 20.0% for the rest.
5. **Losing the best people costs the most.** If mostly fair and poor performers stay, the quality of the work suffers.
6. **Work accidents are not a reason.** 7.8% of people who had an accident left, against 26.5% of those who hadn't. That suggests the company handles accidents well.

## What else is going on

- **Overwork.** Top-rated people who left averaged 257 hours a month on 5.3 projects. Those who stayed averaged 203 hours on 3.8.
- **Pay.** 29.7% of employees on low salaries left, against 6.6% on high salaries.
- **Early leavers are a different story.** Of the 1,639 people who left within three years, 1,535 had only two projects, with an average evaluation of 0.51. They look under-used or a poor fit, not passed over.

## What I would recommend

1. **Improve communication.** Be open about how limited promotions are, and tell people their work is valued, especially in years 4 and 5.
2. **Offer other rewards.** Give more responsibility, special projects, visibility, freedom or merit bonuses when there is no promotion to give.
3. **Invest in careers.** Offer training, mentoring and skill programs. Pair people in years 3 to 5 with leaders who have seven or more.
4. **Plan who comes next.** Identify future leaders early and give each one a development plan, so they are ready when senior staff retire.
5. **Ask for feedback and act on it.** Involve employees in decisions, especially in years 4 and 5.
6. **Watch the workload of the best people.** They are carrying the most projects and the longest hours.

**When to start:** year 3, before morale drops and the peak in years 4 and 5.

## How sure I am

The link between promotions and staying is strong and holds in every group I checked. It is still a pattern, not proof of cause. Only 319 people were promoted, and they may differ in other ways, such as pay. Exit interviews would help confirm it.

## A note on "high performer"

My first definition counted anyone with an above-average evaluation, four or more years of tenure, or five or more projects. That covered 67.8% of the company, and everyone with four or more years whatever their rating. So the findings above use the evaluation score alone, with 0.80 and up as top-rated. The original queries are still in the SQL file.

## SQL used

`CREATE TABLE ... AS SELECT`, multi-step `CASE WHEN` groups, `SUM`, `AVG`, `COUNT`, `ROUND`, `GROUP BY` and filtering with `WHERE`.

## Files

- [`hr_churn_analysis.sql`](hr_churn_analysis.sql): every query, with its output and notes. The employee data isn't included.
