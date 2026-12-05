# <Retail Sales Analysis in Fabric Lakehouse using Dataflow Gen 2 and pipeline>

> Analyzing total orders and sales by age group and Product category using Dataflow Gen 2 and performing data copy data activity using pipeline.

**Stack:** Microsoft FABRIC, Lakehouse, Dataflow Gen 2, pipeline.
**Data:** Retail sales data from Kaggle, https://www.kaggle.com/datasets/mohammadtalib786/retail-sales-dataset
**Status:** Completed

---

## 1. The problem
To understand the buying pattern of customers belonging to different age groups across different product categories.
<!-- 2-4 lines in plain business language. Who needs what, and why? No jargon here. -->

Questions this project answers:

1. How many different age groups are there?
2. How many unique orders were placed per age_group?
3. What was the total order count and total sales per product category by each age group?

## 2. Architecture / data model

<!-- Add ONE diagram. For SQL projects: the schema (ER diagram). For Fabric projects: the data flow. For Power Platform: components and how they connect. -->

![Architecture](docs/architecture.jpeg)

| Object | Purpose |
|---|---|
| `<table / pipeline / app / flow>` | <what it does> |
| `<...>` | <...> |

## 3. Approach and techniques

<!-- A table helps: what you did and which technique it used. Keep one line per item. -->

| # | Task | Technique / feature used |
|---|---|---|
| 1 | <task> | <e.g. LEFT JOIN anti-join / Copy activity / Power Fx> |
| 2 | <task> | <...> |

## 4. Results

<!-- Show 2-4 screenshots of real outputs, each with a one-line caption. Crop tightly. -->

![<what it shows>](docs/result_1.png)
*<caption: what the reader should notice>*

Key findings (only claims you can support):

- <finding 1, with a number if the data is real>
- <finding 2>

> **Data caveat:** <If the data is synthetic or small, say so plainly. Example: "Generated data, so patterns reflect the generator, not a real business.">

## 5. Repository contents

```
<repo-name>/
├── README.md
├── sql/            # scripts, numbered in run order
├── docs/           # diagrams and screenshots
├── data/           # small samples only (or a note on where to download)
└── demo/           # link to the video, not the video file
```

## 6. How to run it

<!-- Numbered steps someone else could follow without asking you anything. -->

1. <Prerequisite: e.g. "PostgreSQL 16" or "a Fabric workspace with a Warehouse">
2. Run `<file 1>`.
3. Run `<file 2>`.
4. <How to check it worked: expected row counts or output.>

## 7. Design decisions

<!-- This is the section interviewers read. 3-5 bullets: what you chose and WHY. -->

- **<Decision>:** <reason, and what the alternative was.>
- **<Decision>:** <reason.>

## 8. Challenges and fixes

<!-- Optional but strong: one real problem you hit and how you solved it. -->

- **Problem:** <what went wrong>
  **Fix:** <what you did>

## 9. Limitations and next steps

- <honest limitation 1>
- <honest limitation 2>
- Next step: <what you would build or improve next>

## 10. What I learned

<!-- 2-3 sentences in your own words. Be specific. -->

<your text>

## 11. About

Built by <your name> · <LinkedIn URL> · <role line, e.g. "Power BI | Microsoft Fabric | SQL">

<!--
BEFORE YOU PUSH - CHECK:
[ ] No client, employer or personal data anywhere (including screenshots)
[ ] No passwords, tokens, connection strings, tenant/workspace IDs, or work emails
[ ] Dataset licence allows what you did; large data files are not committed
[ ] All image and file paths in this README match real files (case-sensitive)
[ ] Every claim is true and every number comes from your real output
[ ] Rendered README checked on the GitHub page
-->
