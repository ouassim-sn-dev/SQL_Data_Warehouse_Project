# SQL Data Warehouse Project

A complete **Data Warehouse project built with Microsoft SQL Server and T-SQL**, demonstrating the development of an analytical data platform, from raw data ingestion to business-ready reporting.

The project integrates data from two source systems (CRM and ERP), applies data cleaning and transformation processes, and organizes the information into a dimensional model using a **Medallion Architecture (Bronze, Silver, and Gold)**.

---

## Table of Contents

- [Project Overview](#project-overview)
- [Architecture](#architecture)
- [Data Sources](#data-sources)
- [Data Warehouse Layers](#data-warehouse-layers)
- [Data Model](#data-model)
- [ETL Process](#etl-process)
- [Data Quality](#data-quality)
- [Technologies](#technologies)
- [How to Run the Project](#how-to-run-the-project)
- [Key Skills Demonstrated](#key-skills-demonstrated)
- [Future Improvements](#future-improvements)

---

## Project Overview

The main objective of this project is to design and implement a SQL-based Data Warehouse that consolidates information from CRM and ERP systems into a centralized analytical environment.

The solution follows a structured data pipeline:

1. Load raw data from source systems.
2. Store the original data in the Bronze layer.
3. Clean, standardize, and transform the data in the Silver layer.
4. Create analytical views in the Gold layer.
5. Organize the data into dimensions and facts for reporting and analysis.

This project demonstrates the fundamental concepts of Data Engineering and Business Intelligence.

## Architecture

The project follows the **Medallion Architecture**, divided into three layers:

```text
                  Source Systems
                 ┌───────────────┐
                 │     CRM       │
                 │     ERP       │
                 └───────┬───────┘
                         │
                         ▼
                ┌─────────────────┐
                │  BRONZE LAYER   │
                │   Raw Data      │
                │  Source Tables  │
                └────────┬────────┘
                         │
                         ▼
                ┌─────────────────┐
                │  SILVER LAYER   │
                │ Cleaned Data   │
                │ Transformations│
                └────────┬────────┘
                         │
                         ▼
                ┌─────────────────┐
                │   GOLD LAYER    │
                │ Analytical Views│
                │ Star Schema     │
                └────────┬────────┘
                         │
                         ▼
                ┌─────────────────┐
                │ Reporting & BI  │
                │ Future Analysis │
                └─────────────────┘
```

## Data Sources

The Data Warehouse integrates data from two operational systems.

### CRM System

The CRM source contains customer, product, and sales information.

| Source Table    | Description          |
| --------------- | -------------------- |
| `cust_info`     | Customer information |
| `prd_info`      | Product information  |
| `sales_details` | Sales transactions   |

### ERP System

The ERP source provides additional customer and product information.

| Source Table  | Description                   |
| ------------- | ----------------------------- |
| `CUST_AZ12`   | Customer-related information  |
| `LOC_A101`    | Customer location information |
| `PX_CAT_G1V2` | Product category information  |

Combining these sources helps create a more complete view of customers, products, and sales.

## Data Warehouse Layers

### 1. Bronze Layer – Raw Data

The Bronze layer stores data as received from the source systems.

**Main responsibilities:**

- Store raw CRM and ERP data.
- Preserve source information.
- Provide an initial landing area for the ETL pipeline.

### 2. Silver Layer – Data Cleaning and Transformation

The Silver layer contains cleaned and standardized data.

The stored procedure `silver.load_silver` performs the transformation process.

**Main transformations include:**

- Data type standardization.
- Handling missing and invalid values.
- Removing duplicate customer records using `ROW_NUMBER()`.
- Standardizing customer identifiers and country values.
- Normalizing gender and other descriptive fields.
- Deriving product categories and product keys.
- Handling product validity periods using the `LEAD()` window function.
- Converting integer date keys into SQL date values.
- Handling sales and price inconsistencies.

A metadata column, `dwh_create_date`, is also used to record the creation timestamp of Silver records.

### 3. Gold Layer – Business-Ready Data

The Gold layer exposes analytical views designed for reporting and business analysis.

It contains three main views:

| View                 | Description                                                          |
| -------------------- | -------------------------------------------------------------------- |
| `gold.dim_customers` | Customer dimension combining CRM and ERP information                 |
| `gold.dim_products`  | Product dimension enriched with category information                 |
| `gold.fact_sales`    | Sales fact view containing transactional measures and dimension keys |

These views organize the transformed data into a dimensional model.

## Data Model

The Gold layer follows a **Star Schema** approach.

```text
             ┌─────────────────┐
             │  dim_customers  │
             └────────┬────────┘
                      │
                      │
┌─────────────────┐   │   ┌─────────────────┐
│  dim_products   ├───┼───┤                 │
└─────────────────┘   │   │   fact_sales    │
                      │   │                 │
                      └───┤                 │
                          └─────────────────┘
```

### Fact Table

`gold.fact_sales` represents sales transactions and contains information such as:

- Order number.
- Product identifier.
- Customer identifier.
- Order, shipping, and due dates.
- Sales amount.
- Quantity.
- Price.

### Dimension Tables

**Customer Dimension – `gold.dim_customers`**

Provides customer-related attributes by combining CRM and ERP information.

**Product Dimension – `gold.dim_products`**

Provides product information, including product categories and relevant product attributes.

Surrogate keys are generated using `ROW_NUMBER()` in the Gold views.

## ETL Process

The project uses SQL Server stored procedures and views to implement the data pipeline.

### Loading Process

The general pipeline follows these stages:

1. Initialize the Data Warehouse database.
2. Create the Bronze, Silver, and Gold schemas.
3. Load source data into Bronze tables.
4. Execute the Silver transformation procedure.
5. Query the Gold analytical views.

### Silver ETL Procedure

The main transformation procedure is:

```sql
EXEC silver.load_silver;
```

The procedure reloads Silver tables using `TRUNCATE` and `INSERT` operations, then applies the required data transformations.

**Note:** This implementation uses a full-refresh loading strategy rather than incremental loading.

## Data Quality

Data quality is an important part of the pipeline.

The project includes a Silver quality-check script and a Gold quality-check script.

The transformations address several common data quality challenges:

- Duplicate records.
- Missing values.
- Invalid or inconsistent data.
- Different formats between CRM and ERP systems.
- Incorrect or inconsistent sales values.
- Product and customer data standardization.

Additional automated validation checks can be implemented to verify uniqueness, referential integrity, null values, and business rules.



The project includes automated SQL-based quality checks
for the Silver and Gold layers.

The tests validate:
- Duplicate records
- NULL values
- Invalid sales values
- Missing product information

Each test returns a standardized status:
- PASS: No data quality issues detected.
- FAIL: Data quality issues detected.

Results are displayed in SQL Server Management Studio.
## Technologies

| Technology             | Purpose                                |
| ---------------------- | -------------------------------------- |
| Microsoft SQL Server   | Database management                    |
| T-SQL                  | SQL queries and transformations        |
| Stored Procedures      | ETL orchestration                      |
| SQL Views              | Analytical data access                 |
| Window Functions       | Deduplication and data transformations |
| Medallion Architecture | Data organization                      |
| Star Schema            | Dimensional modeling                   |

## How to Run the Project

### Prerequisites

- Microsoft SQL Server.
- SQL Server Management Studio (SSMS).
- Access to the project repository.
- The source CRM and ERP CSV datasets.

### Installation and Execution

**Step 1 – Clone the repository**

```bash
git clone https://github.com/YOUR_USERNAME/SQL_Data_Warehouse_Project.git
```

**Step 2 – Open the project**

Open SQL Server Management Studio and connect to your SQL Server instance.

**Step 3 – Initialize the database**

Execute:

```text
scripts/init_database.sql
```

This script initializes the `DataWarehouse` database.

**Step 4 – Create the Bronze layer**

Execute the Bronze table creation scripts, then load the CRM and ERP source datasets using the Bronze loading process.

**Step 5 – Create the Silver layer**

Execute the Silver table creation scripts.

**Step 6 – Run the Silver ETL process**

```sql
EXEC silver.load_silver;
```

**Step 7 – Create the Gold views**

Execute the Gold view scripts to create the customer dimension, product dimension, and sales fact view.

**Step 8 – Validate the results**

Query the Gold views:

```sql
SELECT * FROM gold.dim_customers;

SELECT * FROM gold.dim_products;

SELECT * FROM gold.fact_sales;
```

Run the available quality-check scripts to validate the resulting data.

> Important: Check the actual script paths and execution order in the repository before running the project. The database initialization script drops and recreates the `DataWarehouse` database, so do not execute it on a database containing data you want to preserve.

## Key Skills Demonstrated

This project demonstrates practical experience with:

- Data Warehouse design.
- SQL Server database development.
- ETL pipeline implementation.
- Medallion Architecture.
- Data cleaning and standardization.
- CRM and ERP data integration.
- Dimensional modeling.
- Star Schema implementation.
- SQL Stored Procedures and Views.
- Window Functions (`ROW_NUMBER`, `LEAD`).
- Data quality fundamentals.

## Future Improvements

Potential improvements to make the project more robust and production-oriented:

- Implement incremental data loading.
- Add a dedicated Date Dimension.
- Improve ETL error handling using `TRY...CATCH`, transactions, and `THROW`.
- Add automated data quality tests.
- Implement stable surrogate keys instead of relying on row numbering across refreshes.
- Add ETL execution logs and monitoring.
- Connect the Gold layer to Power BI for interactive dashboards.
- Document the data model and business rules in greater detail.

---

## Author

**Ouassim Sebbani**

Bachelor Student in Artificial Intelligence | Data Engineering & Analytics

- GitHub: ouassim-sebbani-dev

---

*This project was developed as a practical demonstration of Data Warehousing, SQL Server, ETL development, and analytical data modeling.*
