# RAGFlow Agent: Operations & Configuration Guide

This guide provides comprehensive instructions for pre-deployment setup, configuration, data migration, and a detailed breakdown of the agent's architecture.

## Table of Contents
- [⚙️ Pre-Deployment: Modifying the Executor Timeout](#️-pre-deployment-modifying-the-executor-timeout)
- [🔑 Configuration: API Keys & Credentials](#-configuration-api-keys--credentials)
- [🚀 Running the Project](#-running-the-project)
- [📦 Data Migration: Docker Compose Volumes](#-data-migration-docker-compose-volumes)
- [👤 Test User Accounts](#-test-user-accounts)
- [🗺️ Agent Architecture Overview](#️-agent-architecture-overview)
- [🧩 Node-by-Node Breakdown](#-node-by-node-breakdown)

---

## ⚙️ Pre-Deployment: Modifying the Executor Timeout

To handle longer-running tasks, you may need to increase the default timeout in the executor container. Follow the instructions for your operating system.

### **For Windows**

1.  **Copy the updated file** into the running container:
    ```bash
    docker cp path_to_container_file\container.py ragflow-sandbox-executor-manager:\app\core\container.py
    ```
2.  **Restart the container** to apply the changes:
    ```bash
    docker restart ragflow-sandbox-executor-manager
    ```

### **For Linux / macOS**

1.  **Enter the container's shell:**
    ```bash
    docker exec -it ragflow-sandbox-executor-manager /bin/bash
    ```
2.  **Navigate to the core directory:**
    ```bash
    cd core/
    ```
3.  **Edit the file.** You can use `nano` or `vi`.
    ```bash
    nano container.py
    ```
    > **Note:** If `nano` is not installed, run the following commands inside the container:
    > ```bash
    > # First, update the package list
    > apt-get update
    > # Then, install nano
    > apt-get install -y nano
    > ```
4.  **Update the timeout value.** Navigate to lines **132** and **140** and change the `timeout` from `10` to `120`.

5.  **Exit the container and restart it** from your host machine:
    ```bash
    docker restart ragflow-sandbox-executor-manager
    ```
---

## 🔑 Configuration: API Keys & Credentials

Update your environment variables or configuration files with the following API keys.

> **⚠️ Security Warning**
>
> The keys below are examples and have been invalidated. **Never hardcode API keys directly into your source code.** Always use environment variables or a secure secret management tool in a production environment.

*   **Gemini API Key:** `AIzaSyDi4Lypc0Dc8PVJt1KLH10K5eAYPXeM5gU`
*   **Jina Reranker Key:** `jina_3687f2e0b0e14443b0ff58e1462e94b3LGV0_hzV8eRP-ssQ4oXproZ2aT43`
*   **SerpAPI Key:** `d8a7317707aff5d241bca164f7068c653eda201299d70bc59a7f4112874edf60`

---

## 🚀 Running the Project

The project architecture consists of three distinct service groups that must be started independently. Follow the sequence below from your project's root directory.

### **Step 1: Start the RAGFlow Core Services**
This command starts the main RAGFlow application, including the web UI, API server, and task executors.

1.  Navigate to the RAGFlow docker directory:
    ```bash
    cd ragflow/docker/
    ```
2.  Start the services in detached mode:
    ```bash
    docker compose up -d
    ```

### **Step 2: Start the Primary Data Database**
This command starts the PostgreSQL database that holds the business data your agent will query.

1.  Navigate back to the project's root directory:
    ```bash
    cd ../..
    ```
2.  Start the database service:
    ```bash
    docker compose up -d
    ```

### **Step 3: Start the User Permissions Database**
This command starts the second PostgreSQL database responsible for managing user accounts and their data access permissions.

1.  Navigate to the `users` directory:
    ```bash
    cd users/
    ```
2.  Start the service using its specific compose file:
    ```bash
    docker compose -f docker-compose2.yml up -d
    ```

After completing these three steps, all required services will be running, and the platform will be fully operational. You can verify that all containers are running with the `docker ps` command.

---

## 📦 Data Migration: Docker Compose Volumes

This process allows you to back up your RAGFlow data (MySQL, Minio, Redis, Milvus) from one machine and restore it on another.

**Official Guide:**
For standard migration, first refer to the [official RAGFlow migration documentation](https://ragflow.io/docs/dev/guides/migration/migrate_from_docker_compose).

**Manual Migration (Alternative Method):**
If the official method fails, follow these steps using a `bash` or `git bash` terminal.

1.  **Stop all running containers** in your RAGFlow directory:
    ```bash
    docker compose down
    ```
2.  **Create a dedicated backup folder:**
    ```bash
    mkdir -p ./ragflow_backups
    ```
3.  **Create a `.tar.gz` archive for each volume:**
    ```bash
    # Backup MySQL data
    docker run --rm -v docker_mysql_data:/data -v $(pwd)/ragflow_backups:/backup ubuntu tar -czvf /backup/docker_mysql_data.tar.gz -C /data .

    # Backup Minio data
    docker run --rm -v docker_minio_data:/data -v $(pwd)/ragflow_backups:/backup ubuntu tar -czvf /backup/docker_minio_data.tar.gz -C /data .

    # Backup Redis data
    docker run --rm -v docker_redis_data:/data -v $(pwd)/ragflow_backups:/backup ubuntu tar -czvf /backup/docker_redis_data.tar.gz -C /data .

    # Backup Milvus data
    docker run --rm -v docker_milvus_data:/data -v $(pwd)/ragflow_backups:/backup ubuntu tar -czvf /backup/docker_milvus_data.tar.gz -C /data .
    ```
4.  **Transfer the `ragflow_backups` folder** to your new machine.

5.  **Initialize volumes on the new machine.** You can either bring the services up and down quickly or create them manually.
    *   **Option A (Quick Start/Stop):**
        ```bash
        docker compose up -d && docker compose down
        ```
    *   **Option B (Manual Creation):**
        ```bash
        docker volume create docker_mysql_data
        docker volume create docker_minio_data
        docker volume create docker_redis_data
        docker volume create docker_milvus_data
        ```
6.  **Restore the data from your backup files:**
    ```bash
    # Restore MySQL
    docker run --rm -i -v docker_mysql_data:/target alpine sh -c "tar -xzvf - -C /target" < ragflow_backups/docker_mysql_data.tar.gz

    # Restore Minio
    docker run --rm -i -v docker_minio_data:/target alpine sh -c "tar -xzvf - -C /target" < ragflow_backups/docker_minio_data.tar.gz

    # Restore Redis
    docker run --rm -i -v docker_redis_data:/target alpine sh -c "tar -xzvf - -C /target" < ragflow_backups/docker_redis_data.tar.gz

    # Restore Milvus
    docker run --rm -i -v docker_milvus_data:/target alpine sh -c "tar -xzvf - -C /target" < ragflow_backups/docker_milvus_data.tar.gz
    ```
7.  **(Optional) Verify service logs** to ensure the database is not re-initializing:
    ```bash
    docker logs ragflow-mysql
    ```
8.  **Start all services:**
    ```bash
    docker compose up -d
    ```

---

## 👤 Test User Accounts

*   **Main Test User**
    *   **Username:** `walifo7073@besaies.com`
    *   **Password:** `1a2s3d4fP!`
*   **Yehonatan User**
    *   **Username:** `wepabey622@fanwn.com`
    *   **Password:** `1a2s3d4fP!`
*   **Eran User**
    *   **Username:** `xabopi6246@artvara.com`
    *   **Password:** `1a2s3d4fP!`

---

## 🗺️ Agent Architecture Overview

This diagram illustrates the flow of a user query through the agent, from initial classification to the final synthesized answer.

```mermaid
graph TD
    A[Start] --> B{Task Classifier};
    B --> C{Switch: Task Type};
    C -- DATA_QUERY --> D[Get Permissions];
    C -- Else --> E[Fallback Answer];
    E --> F[End];
    D --> G[Users DB];
    G --> H[Get Column Names];
    H --> I{Switch: Permission Check};
    I -- Permission OK --> J[Get Table Columns];
    I -- Denied --> K[Permission Denied Answer];
    K --> F;
    J --> L{Parameters Agent};
    L --> M[Build Final Query];
    M --> N[Execute Query on Data DB];
    N --> O{Switch: Search Online?};
    O -- Yes --> P{Online Query Builder};
    P --> Q[Google Search];
    Q --> R{Final Answer Agent};
    O -- No --> R;
    R --> S[Final Answer];
    S --> F[End];

    style A fill:#d4edda,stroke:#c3e6cb
    style F fill:#f8d7da,stroke:#f5c6cb
    style E fill:#fff3cd,stroke:#ffeeba
    style K fill:#fff3cd,stroke:#ffeeba
    style S fill:#d1ecf1,stroke:#bee5eb
```

---

## 🧩 Node-by-Node Breakdown

#### **Step 1: Begin** (`Start Node`)
Initiates the conversation session and accepts initial parameters.
*   **Inputs:**
    *   `enrich`: `boolean`
    *   `retailer_id`: `int`
    *   `search_online`: `boolean`

---

#### **Step 2: Task_Classifier** (`Agent Node`)
Classifies the user's query into a predefined category using `gemini-1.5-flash`.
*   **System Prompt:**
    ```prompt
    Your task is to classify the user's query into one of the following categories. Respond with ONLY the category name.

    Categories:
    - DATA_QUERY: The user is asking for specific data, numbers, or a breakdown of information from the retail dataset.
    - KNOWLEDGE_QUERY: The user is asking for a definition or explanation (e.g., "what is a CPG?").
    - VISUALIZATION_CHANGE: The user is asking to change the format of a previous result (e.g., "show as bar chart").
    - SMALL_TALK: The query is a simple greeting, farewell, or pleasantry.
    - OUT_OF_SCOPE: The query is unrelated to retail data, sales, or analytics.
    ```
*   **User Prompt:** `{sys.query}`
*   **Outputs:**
    *   `content`: `string`

---

#### **Step 3: TaskType** (`Switch Node`)
Routes the flow based on the classification result.
*   **Condition:** If `content` (from `Task_Classifier`) == `DATA_QUERY`, continue to Step 4.
*   **Else:** Continue to Step 3.1.

---

#### **Step 3.1: Fallback_Answer** (`Message Node`)
Provides a default response for out-of-scope queries.
*   **Returns:** `Sorry, I can only answer questions about our data.`

---

#### **Step 4: Get_permissions** (`Code Node`)
Generates an SQL query to fetch the retailer's data access permissions.
*   **Inputs:**
    *   `retailer_id`: `{begin:retailer_id}`
*   **Code:**
    ```python
    def main(retailer_id: int):
        try:
            retailer_id = int(retailer_id)
        except ValueError:
            raise ValueError("retailer_id must be an integer.")

        if retailer_id <= 0 or retailer_id > 500:
            raise ValueError("Invalid retailer_id. Must be a positive integer and smaller than 501.")
        
        auth_sql_query = f"SELECT permissions FROM retailers WHERE retailer_id = {retailer_id}"
        return auth_sql_query.strip()
    ```
*   **Outputs:**
    *   `auth_sql_query`: `string`

---

#### **Step 5: Users_DB** (`Execute SQL Node`)
Executes the query against the user permissions database.
*   **Inputs:** `{Get_Permissions:auth_sql_query}`
*   **Configuration:**
    *   **Database Type:** PostgreSQL
    *   **Database:** `ragflow_db_users`
    *   **Username:** `ragflow_users`
    *   **Host:** `postgres_for_ragflow_users`
    *   **Password:** `your_database_password`
*   **Outputs:**
    *   `json`: `Array<Object>`

---

#### **Step 6: Get_Column_Names** (`Code Node`)
Constructs a query to fetch column names for all permitted tables.
*   **Inputs:**
    *   `tables_names`: `{Users_DB:json}`
*   **Code:**
    ```python
    def main(tables_names):
        # Extract the list of tables from the 'permissions' field
        permissions = tables_names[0][0]['permissions']
        if permissions is None:
            return "Permission Denied", []
        
        tables = permissions.split(',')
        
        # Construct the SQL query dynamically
        query = f"""SELECT table_name, array_agg(column_name ORDER BY ordinal_position) AS columns
                    FROM information_schema.columns
                    WHERE table_name IN ({', '.join(f"'{table}'" for table in tables)})
                    GROUP BY table_name"""
        
        return query.strip(), tables
    ```
*   **Outputs:**
    *   `query`: `string`
    *   `tables`: `Array<string>`

---

#### **Step 7: Permission_Check** (`Switch Node`)
Checks if the user has valid permissions.
*   **Condition:** If `query` (from `Get_Column_Names`) == `Permission Denied`, continue to Step 7.1.
*   **Else:** Continue to Step 8.

---

#### **Step 7.1: Permission_Denied** (`Message Node`)
Returns a permission denied error message.
*   **Returns:** `Permission Denied`

---

#### **Step 8: Get_tables_columns** (`Execute SQL Node`)
Executes the query to retrieve the schema (table and column names).
*   **Inputs:** `{Get_Column_Names:query}`
*   **Configuration:**
    *   **Database Type:** PostgreSQL
    *   **Database:** `ragflow_db`
    *   **Username:** `ragflow_user`
    *   **Host:** `postgres_for_ragflow`
    *   **Password:** `your_database_password`
*   **Outputs:**
    *   `json`: `Array<Object>`

---

#### **Step 9: ParametersAgent** (`Agent Node`)
Deconstructs the user's natural language query into a structured JSON object using `gemini-1.5-pro`.
*   **System Prompt:**
    ```prompt
    You are a specialized AI assistant that functions as a "Query Deconstructor". Your sole purpose is to analyze a user's natural language question and break it down into its fundamental, abstract components, without any knowledge of the underlying database structure. You MUST NOT invent or assume any table names, column names, or SQL syntax. Your analysis is purely linguistic.

    OUTPUT FORMAT AND RULES:
    Your response MUST be a single, valid JSON object and nothing else. Do not use any markdown or explanatory text. Populate the following structure based on your linguistic analysis.
    
    {
      "language": "string",
      "analysis": {
        "metrics": ["string"],
        "dimension": "string | null",
        "time_filter": {
          "start_date": "YYYY-MM-DD | predefined @token | null",
          "end_date": "YYYY-MM-DD | predefined @token | null"
        },
        "trend": {
          "isTrending": "boolean",
          "trendingPeriodType": "string | null"
        },
        "filters": [
          {
            "concept": "string",
            "operator": "string",
            "value": "string | number"
          }
        ],
        "isComparisonQuery": 0
      }
    }
    
    --- TIME TOKENIZATION RULES ---
    Use ONLY the following predefined tokens for start_date:
    - @today, @yesterday, @startOfCurrentWeek, @startOfPreviousWeek, @startOfCurrentMonth, @startOfPreviousMonth, @startOfCurrentQuarter, @startOfPreviousQuarter, @startOfCurrentYear, @startOfPreviousYear.
    For self-contained periods (e.g., "last month"), populate start_date with the token and leave end_date as null.
    ```
*   **User Prompt:** `{sys.query}`
*   **Outputs:**
    *   `content`: `string` (JSON)

---

#### **Step 10: Final_Query** (`Code Node`)
Assembles the final SQL query based on the deconstructed parameters and schema data.
*   **Inputs:**
    *   `enrich`: `{begin:enrich}`
    *   `params`: `{ParametersAgent:content}`
    *   `schema_data`: `{Get_tables_columns:json}`
*   **Code:**
    ```python
    import json
    from datetime import datetime, date, timedelta
    from dateutil.relativedelta import relativedelta

    def extract_json_from_string(text: str) -> str | None:
        try:
            start_index = text.find('{')
            end_index = text.rfind('}')
            if start_index != -1 and end_index != -1 and end_index > start_index:
                json_string = text[start_index : end_index + 1]
                json.loads(json_string)
                return json_string
        except (json.JSONDecodeError, ValueError):
            return None
        return None

    def resolve_date_token(token: str) -> date | None:
        today = date.today()
        if token == "@today": return today
        if token == "@yesterday": return today - timedelta(days=1)
        if token == "@startOfCurrentWeek": return today - timedelta(days=today.weekday())
        if token == "@startOfPreviousWeek": return (today - timedelta(days=today.weekday())) - timedelta(weeks=1)
        if token == "@startOfCurrentMonth": return today.replace(day=1)
        if token == "@startOfPreviousMonth": return (today.replace(day=1) - timedelta(days=1)).replace(day=1)
        if token == "@startOfCurrentQuarter":
            current_quarter_start_month = 3 * ((today.month - 1) // 3) + 1
            return today.replace(month=current_quarter_start_month, day=1)
        if token == "@startOfPreviousQuarter":
            current_quarter_start_month = 3 * ((today.month - 1) // 3) + 1
            current_quarter_start_date = today.replace(month=current_quarter_start_month, day=1)
            return current_quarter_start_date - relativedelta(months=3)
        if token == "@startOfCurrentYear": return today.replace(month=1, day=1)
        if token == "@startOfPreviousYear": return (today.replace(month=1, day=1) - timedelta(days=1)).replace(month=1, day=1)
        try:
            return datetime.strptime(token, "%Y-%m-%d").date()
        except (ValueError, TypeError):
            return None

    def parse_schema_data(schema_data):
        if not schema_data: return []
        if isinstance(schema_data, list) and len(schema_data) > 0 and isinstance(schema_data[0], list):
            schema_data = schema_data[0]
        tables = []
        for table_info in schema_data:
            if isinstance(table_info, dict):
                table_name = table_info.get("table_name")
                columns_str = table_info.get("columns", "")
                columns = [col.strip() for col in columns_str.strip("{}").split(",")] if columns_str else []
                tables.append({"table_name": table_name, "columns": columns})
        return tables

    def main(params: str, schema_data, enrich: bool = False) -> str:
        json_string = extract_json_from_string(params)
        if not json_string: raise ValueError("Could not find a valid JSON object in the input string.")
        
        params_dict = json.loads(json_string)
        analysis = params_dict.get("analysis", {})
        tables = parse_schema_data(schema_data)
        if not tables: raise ValueError("No tables found in schema data")

        table = tables[0]
        table_name = table["table_name"]
        columns = table["columns"]
        
        where_clauses = []
        date_column = next((col for col in columns if 'date' in col.lower()), None)
        
        if date_column:
            time_filter = analysis.get("time_filter", {})
            start_date_str = time_filter.get("start_date")
            end_date_str = time_filter.get("end_date")
            start_date = resolve_date_token(start_date_str) if start_date_str else None
            end_date = resolve_date_token(end_date_str) if end_date_str else None
            
            if start_date and not end_date:
                if start_date_str in ["@today", "@yesterday"]: end_date = start_date
                elif start_date_str.endswith("Week"): end_date = start_date + timedelta(days=6)
                elif start_date_str.endswith("Month"): end_date = start_date + relativedelta(months=1) - timedelta(days=1)
                elif start_date_str.endswith("Quarter"): end_date = start_date + relativedelta(months=3) - timedelta(days=1)
                elif start_date_str.endswith("Year"): end_date = start_date + relativedelta(years=1) - timedelta(days=1)

            if start_date and end_date:
                where_clauses.append(f"{date_column} BETWEEN '{start_date}' AND '{end_date}'")
            elif start_date: where_clauses.append(f"{date_column} >= '{start_date}'")
            elif end_date: where_clauses.append(f"{date_column} <= '{end_date}'")

        query = f"SELECT *\nFROM {table_name}"
        if where_clauses: query += "\nWHERE " + " AND ".join(where_clauses)
        
        trend = analysis.get("trend", {})
        if trend.get("isTrending") and date_column:
            query += f"\nORDER BY {date_column} ASC"
        
        return query.strip(), where_clauses
    ```
*   **Outputs:**
    *   `final_query`: `string`
    *   `where_clauses`: `string`

---

#### **Step 11: Get_Relevant_Data** (`Execute SQL Node`)
Executes the final query against the main data warehouse.
*   **Inputs:** `{Final_Query:final_query}`
*   **Configuration:**
    *   **Database Type:** PostgreSQL
    *   **Database:** `ragflow_db`
    *   **Username:** `ragflow_user`
    *   **Host:** `postgres_for_ragflow`
    *   **Password:** `your_database_password`
*   **Outputs:**
    *   `formalized_content`: `string`
    *   `json`: `Array<Object>`

---

#### **Step 12: Search_Online** (`Switch Node`)
Determines whether to perform an external web search.
*   **Condition:** If `search_online` (from `Begin` node) == `True`, continue to Step 12.1.
*   **Else:** Skip to Step 13.

---

#### **Step 12.1: Online_Query_Builder** (`Agent Node`)
Transforms the internal query into a general web search query using `gemini-1.5-flash`.
*   **System Prompt:**
    ```prompt
    You are an expert AI market research assistant. Your primary function is to transform a user's internal data query into a single effective, general-purpose web search query to find external market data.

    **Instructions:**
    1.  Analyze all the information provided.
    2.  Create a single search query that is general and likely to yield public reports or articles.
    3.  Do NOT use internal, proprietary terms. (e.g., transform "our sales of SuperSoda" to "soft drink market trends 2023").
    4.  Broaden specific date ranges to the relevant month or quarter.

    **Output Format:** Respond ONLY with the query.
    ```
*   **User Prompt:**
    ```prompt
    **Key Information from the User's Query:**
    {ParametersAgent:content}

    **User's Original Question (for additional context):**
    {sys.query}
    ```
*   **Outputs:**
    *   `content`: `string`

---

#### **Step 12.2: Google_Search** (`Google Node`)
Performs the web search using the SerpAPI.
*   **Inputs:** `{Online_Query_Builder:content}`
*   **Configuration:**
    *   **API KEY:** `your_serpapi_api_key`
    *   **Num:** `5` (Number of results)
    *   **Country & Region:** United States
*   **Outputs:**
    *   `formalized_content`: `string`
    *   `json`: `Array<Object>`

---

#### **Step 13: Final_Answer_Agent** (`Agent Node`)
Synthesizes internal data and external web search results into a comprehensive final answer using `gemini-1.5-flash`.
*   **System Prompt:**
    ```prompt
    You are an expert AI market analyst. Your primary function is to synthesize internal company data with any available external market context to provide a comprehensive, insightful, and user-friendly answer.

    MANDATORY PROCESS:
    1.  **Primary Task: Analyze Internal Data.** Analyze the `Internal Database Results` for the period specified by the `Date Range Filter` to form a direct answer.
    2.  **Conditional Task: Check for External Data.** IF `External Web Search Results` is provided and relevant, use it to provide comparative market insight.
    3.  **Temporal Grounding:** The `Date Range Filter` is the single source of truth for the time period. Convert it into a user-friendly format (e.g., "For March 2015," not "period_date BETWEEN...").
    
    FINAL ANSWER STRUCTURE:
    - **Scenario A (Internal + External Data):** "For [Period], our sales were [Value]. Based on market reports, [Market Trend], indicating our performance was [Comparison]."
    - **Scenario B (Internal Data Only):** "For [Period], our total sales were [Value]."

    Be direct. Your response must be a direct answer to the user, not a description of your process.
    [Date Range: {Final_Query:where_clauses}]
    ```
*   **User Prompt:**
    ```prompt
    Here is the information for the user's request. Please apply your analysis process to generate the final answer.

    **CONTEXT:**
    **User's Original Question:**
    {sys.query}

    **Internal Database Results:**
    {Get_Relevant_Data:formalized_content}

    **External Web Search Results:**
    {Google_Search:formalized_content}
    ```
*   **Outputs:**
    *   `content`: `string`

---

#### **Step 14: Final_Answer** (`Message Node`)
Delivers the final, synthesized answer to the user.
*   **Returns:** `{Final_Answer_Agent:content}`

*   traces in langfuse: https://cloud.langfuse.com/project/cmf98xlwn00qfad07d7kfs01w/traces
