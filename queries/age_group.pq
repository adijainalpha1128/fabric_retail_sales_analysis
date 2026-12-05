// =====================================================================
// age_group.pq
// Power Query (M) used in Dataflow Gen2 to add the age_group column.
//
// HOW TO FILL THIS IN:
//   1. Open your Dataflow Gen2, select the query, then Home > Advanced editor.
//   2. Copy the full M code and paste it below the line "FULL QUERY".
//   3. REMOVE connection details before uploading: workspace IDs,
//      lakehouse IDs, GUIDs, URLs, tenant names, email addresses.
//      Replace them with placeholders such as <workspace_id>.
// =====================================================================


// ---------- 1. The custom column formula on its own ----------
// (Add Column > Custom Column, name: age_group; edit [Age] to your column name)

if [Age] = null then null
else if [Age] < 18 then "Under 18"
else if [Age] <= 24 then "18-24"
else if [Age] <= 34 then "25-34"
else if [Age] <= 44 then "35-44"
else if [Age] <= 54 then "45-54"
else if [Age] <= 59 then "55-59"
else "60+"


// ---------- 2. Optional sort column ----------
// (Custom Column, name: age_group_sort; use it for Sort by column in the model)

if [Age] = null then null
else if [Age] < 18 then 0
else if [Age] <= 24 then 1
else if [Age] <= 34 then 2
else if [Age] <= 44 then 3
else if [Age] <= 54 then 4
else if [Age] <= 59 then 5
else 6


// ---------- 3. FULL QUERY (paste your sanitised Advanced editor code here) ----------
let
  Source = Lakehouse.Contents(null),
  Navigation = Source{[workspaceId = "995025ca-8367-40d5-b74f-14bfaa34abfe"]}[Data],
  #"Navigation 1" = Navigation{[lakehouseId = "7b986e9b-cea8-4ce4-92ef-09bcbf0b6b5a"]}[Data],
  #"Navigation 2" = #"Navigation 1"{[Id = "bronze_retail_sales", ItemKind = "Table"]}[Data],
  #"Changed column type" = Table.TransformColumnTypes(#"Navigation 2", {{"Date", type date}, {"Age", Int64.Type}, {"Quantity", Int64.Type}, {"Price per Unit", Int64.Type}, {"Total Amount", Currency.Type}}),
  #"Added custom" = Table.TransformColumnTypes(Table.AddColumn(#"Changed column type", "Age_Group", each if [Age] = null then null
else if [Age] < 18 then "Under 18"
else if [Age] <= 24 then "18-24"
else if [Age] <= 34 then "25-34"
else if [Age] <= 44 then "35-44"
else if [Age] <= 54 then "45-54"
else if [Age] <= 59 then "55-59"
else "60+"), {{"Age_Group", type text}})
in
  #"Added custom"
