# Retail Sales Analysis on Microsoft Fabric: Pipeline, Dataflow Gen2 and Power BI

> Loading raw CSV sales files into a Fabric Lakehouse with a data pipeline, cleaning them with Dataflow Gen2, and reporting unique orders and total sales by customer age group and product category in Power BI.

**Stack:** Microsoft Fabric (Lakehouse, Data Factory pipeline, Dataflow Gen2, semantic model in Direct Lake mode) · Power Query (M) · DAX · Power BI
**Data:** <retail_sales> from Kaggle (https://www.kaggle.com/datasets/mohammadtalib786/retail-sales-dataset), 1128 rows across <2> CSV files. Licence: <CCO: Public Domain>. The data is not included in this repository.
**Status:** <Complete>

---

## 1. The problem

A retailer receives its sales data as CSV files. The files need to be loaded in a repeatable way, cleaned, and turned into a report that answers questions about who buys what.

Questions this project answers:

1. How many unique orders were placed, and what were total sales?
2. How do unique orders and total sales differ by **age group**?
3. How do they differ by **product category**, and by age group within each category?
4. Which age group is the largest, and what share does it represent?

## 2. Architecture

![Architecture](docs/architecture.png)

| Layer | Item | Purpose |
|---|---|---|
| Source | CSV files in `Files/raw` of the `retail_sales` Lakehouse | Raw input, never edited |
| Orchestration | Data pipeline `p_load` | Runs the Copy activity, then the Dataflow (on success) |
| Bronze | Table `bronze_retail_sales` | Raw copy of all CSV rows (Overwrite on every run) |
| Silver | Table `silver_retail_sales` | Cleaned data with the `Age_Group` column (Replace on every run) |
| Model | Semantic model `sales_model` (Direct Lake) | Relationships and DAX measures |
| Report | Power BI report `Retail_Sales_Analysis` | Analysis pages |

## 3. Approach

| # | Step | Feature used |
|---|---|---|
| 1 | Upload the Kaggle CSV files to the Lakehouse `Files/raw` folder | Lakehouse Files |
| 2 | Copy all CSV files to a raw table | Pipeline Copy activity: source `DelimitedText`, wildcard file path `*.csv`, first row as header, destination table action **Overwrite** |
| 3 | Clean and enrich the raw table | Dataflow Gen2 (Power Query): data types, renamed columns, null handling, `Age_Group` column |
| 4 | Write the cleaned table | Dataflow data destination: Lakehouse, new table, update method **Replace** |
| 5 | Run both steps in order | Pipeline: Copy activity, then Dataflow activity on success |
| 6 | Model and report | Direct Lake semantic model, DAX measures, matrix and card visuals |

### Age group logic (Power Query)

Age is grouped into bands using a custom column:

```
if [Age] = null then null
else if [Age] < 18 then "Under 18"
else if [Age] <= 24 then "18-24"
else if [Age] <= 34 then "25-34"
else if [Age] <= 44 then "35-44"
else if [Age] <= 54 then "45-54"
else if [Age] <= 59 then "55-59"
else "60+"
```

### DAX measures

```
Total Sales = SUM ( <silver_retail_sales>[Total Amount] )

Unique Orders = DISTINCTCOUNT ( <silver_retail_sales>[Transaction ID] )

Largest Age Group =
VAR t = ADDCOLUMNS ( VALUES ( <silver_retail_sales>[Age_Group] ), "Val", [Total_Sales] )
VAR topRow = TOPN ( 1, t, [Val], DESC )
RETURN MAXX ( topRow, <silver_retail_sales>[Age_Group] )

Largest Age Group Share =
VAR t = ADDCOLUMNS ( VALUES ( <silver_retail_sales>[Age_Group] ), "Val", [Total_Sales] )
VAR topRow = TOPN ( 1, t, [Val], DESC )
RETURN DIVIDE ( MAXX ( topRow, [Val] ), [Total_Sales] )

Largest Group Label =
[Largest Age Group] & " (" & FORMAT ( [Largest Age Group Share], "0%" ) & ")"

  Highest Group Color = 
  VAR MaxCustomers =
      MAXX ( ALLSELECTED ( 'silver_retail_sales'[Age_Group] ), [Total Customers] )
  RETURN
      IF ( [Total Customers] = MaxCustomers, "#257DE0", "#B4B2A9" )
```

The "largest" group here is measured by total sales. Swap `[Total_Sales]` for `[Unique Orders]` if you prefer to rank by order count.

## 4. Results

![Pipeline run](docs/pipeline_run.png)

*Both pipeline activities succeeded.*

![Lakehouse tables](docs/lakehouse_tables.png)
*Bronze (raw) and silver (cleaned) tables in the Lakehouse.*
![Report page](docs/report_overview.png)
*Unique orders and total sales by age group and product category.*

Key findings (fill in from your real report, and delete any you can't support):

- Total unique orders: 1000. Total sales: $545.61k.
- Largest age group: 45-54 (22% of sales).

> **Note on unique orders:** an order with products in more than one category is counted once in each category, so category-level unique orders add up to more than the overall unique order count. The grand total uses `DISTINCTCOUNT` and shows the correct overall figure.

## 5. Repository contents

```
<repo-name>/
├── README.md
├── docs/
│   ├── architecture.png
│   ├── pipeline_canvas.png
│   ├── pipeline_run_success.png
│   ├── lakehouse_tables.png
│   ├── dataflow_destination.png
│   └── report_overview.png
├── queries/
│   ├── Age_Group.pq          # Power Query custom column
│   └──
└── report/
    └── Retail_Sales_Analysis.pdf     # exported report pages
```

The dataset itself is not included. Download it from the Kaggle link above.

## 6. How to run it

1. Create a Microsoft Fabric workspace and a Lakehouse (this project uses one named `retail_sales`).
2. Download the Kaggle CSV files and upload them to the Lakehouse folder `Files/raw`.
3. Create the pipeline with a Copy data activity: source `DelimitedText`, wildcard path `raw/*.csv`, first row as header; destination: Lakehouse table `<bronze_table>`, table action **Overwrite**.
4. Create a Dataflow Gen2 that reads the bronze table, applies the transformations in section 3, and loads to table `<silver_retail_sales>` with update method **Replace**. Publish it.
5. Add the Dataflow as the second pipeline activity, linked with **On success**.
6. Run the pipeline and check the Monitor view. Both activities should succeed.
7. Create a semantic model on the silver table, add the measures above, and build the report.
8. **Check it worked:** the bronze row count should equal the total rows in the CSV files, and running the pipeline a second time should not change any row count.

## 7. Design decisions

- **Separate raw and cleaned tables (bronze and silver):** the raw data stays untouched, so the cleaning step can be changed and rerun at any time.
- **Overwrite and Replace:** every run rebuilds both tables from the source files, so reruns don't create duplicate rows.
- **Wildcard path instead of a list of files:** new CSV files dropped in the folder are picked up automatically.
- **Aggregation in the model, not in the Dataflow:** the silver table keeps one row per order line, and DAX measures calculate totals. This allows any slice in the report and avoids creating a new table for each question.
- **Dataflow Gen2 for cleaning:** the transformations are done in Power Query, and the pipeline handles orchestration.

## 8. Challenges and fixes

- **Problem:** the Copy activity failed with the message "destination should be binary when source is binary".
  **Fix:** the source file format was Binary, which copies files unchanged. I changed it to `DelimitedText` with the header row on, so the data loaded as table rows.
- **Problem:** the Copy activity found no files when I used "List of files" with `*.csv`.
  **Fix:** "List of files" expects a text file naming the files. I switched to **Wildcard file path**.
- **Problem:** only one table appeared in the Lakehouse after the pipeline ran.
  **Fix:** the Copy activity and the Dataflow were writing to the same table name. I gave them different destination names (bronze and silver).
- **Problem:** the semantic model contained only the aggregated table that I had created for analysis.
  **Fix:** removed the additional query in Dataflow Gen 2 and added the Age_Group column in the silver_retail_sales followed by save, run and close action. Afterwards I edited the table in the sales_model semantic model to reflect the added column.

## 9. Limitations and next steps

- The pipeline runs on demand (or on a short test schedule). A production setup would use a proper schedule and failure alerts.
- Parameters, incremental loading and data-quality checks are not included.
- Age bands are fixed in the Dataflow. A reference table would make them easier to change.
- Next step: To make it refresh every 15 mins we can set up a schedule interval and turn it off when not needed to avoid capacity consumption while we're away. We can add parameters to make the value assignment easier.

## 10. What I learned

So, as part of my learning I learnt about how the copy data activity and dataflow gen 2 functions and that how we can minimize the risk of errors by adjusting and profiling the data beforehand as we begin linking it in source for copy data activity action. Once we're done with copying we make sure as to what transformations we need to apply in order to present the data in a meaningful manner and that which destination we need to assign it to. The other thing that I learned is types of operation that we can perform using copy data activity and get the desired result. The linking of semantic model and then report creation was another interesting thing to have all the things handy in one place.
So, as part of my learning I learnt about how the copy data activity and dataflow gen 2 functions and that how we can minimize the risk of errors by adjusting and profiling the data beforehand as we begin linking it in source for copy data activity action. Once we're done with copying we make sure as to what transformations we need to apply in order to present the data in a meaningful manner and that which destination we need to assign it to. The other thing that I learned is types of operation that we can perform using copy data activity and get the desired result. The linking of semantic model and then report creation was another interesting thing to have all the things handy in one place.

## 11. About

Built by Aditya Jain · [<LinkedIn URL>](https://www.linkedin.com/in/aditya-jain-50512b173/) · Power BI | Microsoft Fabric | SQL
