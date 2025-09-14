-- init.sql for generating user data with a permissions column

DROP TABLE IF EXISTS retailers;

CREATE TABLE retailers (
    retailer_id        SERIAL PRIMARY KEY,
    company            VARCHAR(100) NOT NULL,
    contact_name       VARCHAR(100),
    mail               VARCHAR(255) NOT NULL UNIQUE,
    phone_number       VARCHAR(30),
    status             VARCHAR(20) NOT NULL DEFAULT 'active',
    country_code       CHAR(2),
    
    -- ### NEW COLUMN ###
    -- Stores comma-separated list of tables the user can access. '*' means all.
    permissions        VARCHAR(255),
    
    created_at         TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    last_updated_at    TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Use a CTE to generate randomized data, now including permissions.
WITH generated_data AS (
    SELECT
        i,
        (ARRAY['Liam', 'Olivia', 'Noah', 'Emma', 'Oliver', 'Ava', 'Elijah', 'Charlotte', 'William', 'Sophia'])[1 + floor(random() * 10)] AS first_name,
        (ARRAY['Smith', 'Johnson', 'Williams', 'Brown', 'Jones', 'Garcia', 'Miller', 'Davis', 'Rodriguez', 'Martinez'])[1 + floor(random() * 10)] AS last_name,
        (ARRAY['Global', 'Quantum', 'Apex', 'Stellar', 'Synergy'])[1 + floor(random() * 5)] AS company_prefix,
        (ARRAY['Solutions', 'Logistics', 'Innovations', 'Retail', 'Group'])[1 + floor(random() * 5)] AS company_suffix,
        
        -- ### NEW LOGIC: ASSIGN PERMISSIONS ###
        -- We use the modulo operator (%) to distribute permissions programmatically.
        CASE
            WHEN i % 10 = 0 THEN '*'  -- Every 10th user is an admin with access to all tables.
            WHEN i % 5 = 1 THEN 'sales_data' -- Some users get sales_data only.
            WHEN i % 5 = 2 THEN 'kpi_summary' -- Some users get kpi_summary only.
            WHEN i % 5 = 3 THEN 'sales_data,kpi_summary' -- Some users get access to both.
            ELSE NULL -- The rest have no specific permissions.
        END AS user_permissions

    FROM
        generate_series(1, 500) AS s(i)
)
INSERT INTO retailers (company, contact_name, mail, phone_number, permissions)
SELECT
    company_prefix || ' ' || company_suffix || ' ' || i,
    first_name || ' ' || last_name,
    lower(first_name || '.' || last_name || i || '@' || regexp_replace(lower(company_prefix || company_suffix), '[^a-z]', '', 'g') || '.com'),
    '555-01' || lpad(floor(random() * 100)::text, 2, '0') || '-' || lpad(floor(random() * 10000)::text, 4, '0'),
    user_permissions
FROM
    generated_data;

\echo 'Finished populating the retailers table with 500 users and permissions.'