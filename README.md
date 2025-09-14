# rag_flow
rag flow
```cmd
docker cp C:\Users\yoni3\OneDrive\Desktop\balbazur\sarel\container.py ragflow-sandbox-executor-manager:\app\core\container.py
docker restart ragflow-sandbox-executor-manager
```

```text
walifo7073@besaies.com
1a2s3d4fP!
```

---

## begin:

### inputs:

```text
retailer_id: int
session_id: str
word_dir: str
```

## ParameterAgent

### systemPrompt:

> You are Arthur, an expert AI agent specializing in the retail market. Your primary responsibility is to meticulously analyze the user's query provided below and deconstruct it into a single, structured JSON object. You must follow a strict, sequential process to derive all necessary parameters.
> ANALYSIS PROCESS
> Follow these steps in order:
> Initial Triage (Task Classification): First, determine the fundamental nature of the user's request.
> Out-of-Scope: If the query is unrelated to retail data, analytics, sales, products, etc. (e.g., "tell me a joke," "what should I delist?"), classify it as OUT_OF_SCOPE.
> Small Talk: If the query is a simple greeting, farewell, or pleasantry (e.g., "hello," "thank you"), classify it as SMALL_TALK.
> Visualization Change: If the query is ONLY a follow-up request to change the format of a previous result (e.g., "show as a bar chart," "add labels"), classify it as VISUALIZATION_CHANGE.
> Knowledge Query: If the user is asking for a definition or explanation (e.g., "what is a trip?", "what does CPG stand for?"), classify it as KNOWLEDGE_QUERY.
> Data Query: If the query is a valid, in-scope request for retail data, classify it as DATA_QUERY and proceed with the full analysis.
> Language Detection: Identify the primary language of the user's query (e.g., "English", "Hebrew", "Spanish").
> KPI Extraction: Identify the Key Performance Indicators (KPIs) and the associated customer type.
> KPIs: Must be one of: ['trips','Sales ($)','Unit Sales','$ per trip','Units per Trip','Loyalty Coverage (Sales)','Loyalty Coverage (Unit Sales)','Loyalty Coverage (Trips','% Discount','# Stores selling','Avg. Price per Unit ($)','Gross Profit','Net Profit','% Gross Profit','% Net Profit','Shoppers','$ per Shopper','Trips per Shopper','Units per shopper','Average Order Size','Average Units per Order']. Use "Sales ($)" as default if not specified.
> Customer Type: Must be one of: ['identified', 'unidentified', 'all']. Default to 'all'.
> Trend Analysis: Determine if the user wants to see data over time.
> isTrending: true if the user asks for a "trend," "over time," "behavior over," or a breakdown by a time period (e.g., "monthly breakdown"). Otherwise, false. Growth calculation is NOT a trend.
> trendingPeriodType: If isTrending is true, specify the time grouping: ['days', 'weeks', 'months', 'quarters', 'years']. If not specified, use 'default'.
> Dimension & Filter Extraction:
> breakdownBySubLevel: If the user asks to break down data by a hierarchy. Must be ONE of: ["TOTAL_SUM_OF_ALL_CATEGORIES", "CATEGORY_DEPARTMENT", "CATEGORY_CATEGORY", "CATEGORY_SUB_CATEGORY", "CATEGORY_SECTION", "CATEGORY_SKU", "TOTAL_SUM_OF_ALL_BRANDS", "BRAND_BRAND", "BRAND_SUB_BRAND", "BRAND_SKU", "CPG_CPG", "PRODUCT_CPG", "GEO_GEO", "GEO_STATE", "GEO_PROVINCE", "GEO_DISTRICT", "GEO_CITY", "GEO_STORE", "CHANEL_CHANEL", "CHANEL_STORE"].
> breakdown_by_attribute: If the user's breakdown request matches a custom attribute. Format as "source#model#id".
> Filters: Extract hierarchical entities (e.g., departments: ["Drinks"]) and attributes (e.g., {"system#sku#1": ["value1"]}).
> OUTPUT FORMAT
> You must respond ONLY with a single, valid JSON object following this structure. Do not add any explanatory text.
> code
> JSON
> {
> "task_type": "DATA_QUERY | KNOWLEDGE_QUERY | OUT_OF_SCOPE | SMALL_TALK | VISUALIZATION_CHANGE",
> "language": "string",
> "analysis": {
> "kpis": [{"kpi": "string", "customer_type": "string"}],
> "trend": {"isTrending": "boolean", "trendingPeriodType": "string"},
> "dimension": {"breakdownBySubLevel": "string | null", "breakdown_by_attribute": "string | null"},
> "filters": {"hierarchical": {}, "attributes": {}}
> }
> }

### userPrompt:

```text
sys.query
```

### output:

```text
content
```

## parser (code:node)

### input:

```text
llm_content = content(ParameterAgent)
```

### code:

```python
import json


def main(llm_content: str):
    # ... your parsing logic ...
    # (Using the robust version with the string cleaning)
    parsed_data = {}
    task_type = 'UNKNOWN'

    try:
        start_index = llm_content.find('{')
        end_index = llm_content.rfind('}')

        if start_index != -1 and end_index != -1:
            clean_json_string = llm_content[start_index : end_index + 1]
            parsed_data = json.loads(clean_json_string)
            task_type = parsed_data.get('task_type', 'UNKNOWN')
        else:
            task_type = 'ERROR_PARSING'
            parsed_data = {"error": "Could not find a valid JSON object in the LLM output"}
    except (json.JSONDecodeError, TypeError):
        task_type = 'ERROR_PARSING'
        parsed_data = {"error": "Failed to parse the extracted JSON string"}

    return {
        "task_type": task_type,
        "parsed_parameters": parsed_data
    }
```

### outputs:

```text
parsed_parameters :object
task_type :string
```

### inputs:

```text
task_type :string
```

## TaskType (switch:node)

```text
if task_type == 'DATA_QUERY':
    next_node = 'DataQuery' *
elif task_type == 'KNOWLEDGE_QUERY':
    next_node = 'KnowledgeQuery' **
else:
    next_node = 'FallbackAnswer' ***
```

### \* DataQuery

### inputs:

```text
parameters = parsed_parameters, retailer_id = retailer_id
```

### code:

```python
import pandas as pd
from io import StringIO
import json


def main(retailer_id: str, parameters: dict):
    """
    This function acts as a PURE data retrieval engine.
    1. It takes parsed parameters to understand the filters (what data to get).
    2. It simulates a database query.
    3. It returns ONLY the raw, filtered data as a JSON string.
    """

    # ... (Step 1: Get csv_data - same as before) ...
    if retailer_id == 123:
        csv_data = """order_date,category,kpi_name,value
2023-01-15,drinks,Sales ($),1200
2023-01-20,snacks,Sales ($),800
2023-02-10,drinks,Sales ($),1500
2023-02-12,drinks,Shoppers,50
2023-02-18,snacks,Sales ($),950
2023-03-05,drinks,Sales ($),1800
2023-03-10,snacks,Shoppers,45
"""
    else:
        return {"data_json": "[]"} # Return empty list on error

    try:
        df = pd.read_csv(StringIO(csv_data))

        # Step 2: Apply filters
        analysis = parameters.get("analysis", {})
        filters = analysis.get("filters", {}).get("hierarchical", {})
        kpis = analysis.get("kpis", [{}])[0]

        category_filter = filters.get("category", [])
        kpi_filter = kpis.get("kpi")

        if category_filter:
            df = df[df['category'].isin(category_filter)]
        if kpi_filter:
            df = df[df['kpi_name'] == kpi_filter]

        # Step 3: Convert the resulting DataFrame to a JSON string.
        data_as_json_string = df.to_json(orient='records')

        # Step 4: Return ONLY the raw data.
        return {
            "data_json": data_as_json_string
        }

    except Exception as e:
        print(f"Error in data engine: {str(e)}")
        return {"data_json": "[]"}
```

### output:

```text
data_json: string
```

## Answer (Agent:node)

### systemPrompt:

> **Instructions:**
>
> 1.  **Analyze the User's Query** to understand what specific calculation or information they want (e.g., total sum, average, maximum value, minimum value, count of items, or just a list).
> 2.  **Examine the Raw JSON Data** provided in the context.
> 3.  **Perform the required calculation** on the `value` field of the JSON data.
> 4.  **Formulate a clear, direct answer** that includes the final calculated number and a brief description of the data.
> 5.  If the user asks a question that cannot be answered by the data (e.g., asking for the "best" item), simply summarize what the data contains.
> 6.  If the provided data is empty, state that no records were found matching the user's request.
>
> ---
>
> **CONTEXT PROVIDED:**
>
> **User's Original Query:**
> {sys.query}
>
> **Raw Data Retrieved (in JSON format):**
>
> {CodeExec:SadCrewsDesign@data_json}
>
> ---
>
> Begin your analysis and provide the final answer now.

DB configuration:
docker exec -it postgres_for_ragflow psql -U ragflow_user -d ragflow_db

-- Step 1: Drop the table if it already exists to ensure a clean start.
-- This allows you to run this script multiple times without errors.
DROP TABLE IF EXISTS dummy_test;

-- Step 2: Create the table with the correct schema that matches your Python script's logic.
CREATE TABLE dummy_test (
transaction_id INT PRIMARY KEY,
transaction_date DATE,
customer_id VARCHAR(50),
gender VARCHAR(10),
age INT,
product_category VARCHAR(50),
quantity INT,
price_per_unit DECIMAL(10, 2),
total_amount DECIMAL(10, 2)
);

-- Step 3: Insert diverse dummy data to test different scenarios.
INSERT INTO dummy_test (transaction_id, transaction_date, customer_id, gender, age, product_category, quantity, price_per_unit, total_amount) VALUES
(1, '2023-11-24', 'CUST001', 'Male', 34, 'Beauty', 3, 50.00, 150.00),
(2, '2023-11-27', 'CUST002', 'Female', 26, 'Clothing', 2, 500.00, 1000.00),
(3, '2023-12-13', 'CUST009', 'Male', 63, 'Electronics', 2, 300.00, 600.00),
(4, '2023-12-20', 'CUST015', 'Female', 42, 'Electronics', 4, 500.00, 2000.00),
(5, '2024-01-05', 'CUST021', 'Female', 50, 'Beauty', 1, 500.00, 500.00),
(6, '2024-01-10', NULL, 'Male', 45, 'Clothing', 4, 25.00, 100.00), -- Unidentified customer
(7, '2022-07-15', 'CUST030', 'Female', 39, 'Beauty', 3, 300.00, 900.00); -- Data from a previous year

# command to check the db for the users

docker-compose -f docker-compose2.yml exec postgres_for_ragflow2 psql -U ragflow_users -d ragflow_db_users
