# Inventory Tracker SQL

A PostgreSQL-based Inventory Management System designed to manage products, suppliers, warehouses, purchase orders, and stock movements for an electronics business.

## Internship Details

- **Intern Name:** Janhavi Vasant Geete
- **Intern ID:** CIS1080
- **Internship Duration:** 4 Weeks
- **Project Name:** Inventory Tracker (SQL)

## Technology Stack

- **Database:** PostgreSQL 19
- **Query Language:** SQL
- **Procedural Language:** PL/pgSQL
- **Database Administration:** pgAdmin 4
- **Version Control:** Git and GitHub
- **Automation:** PowerShell

## Key Features

- Product and category management
- Supplier management
- Multiple warehouse inventory tracking
- Purchase order management
- Stock movement tracking
- Inventory valuation and stock analysis
- Low-stock and out-of-stock identification
- Warehouse-wise inventory reporting
- Reusable database views
- Version-controlled database migrations
- Automated database integrity testing
- Stock operation validation and testing
- SQL query performance analysis

### Stock Operations

The project includes three PostgreSQL PL/pgSQL functions for managing inventory stock:

| Function | Description |
|---|---|
| `receive_stock()` | Adds received stock and records an IN movement. |
| `issue_stock()` | Issues stock after checking availability and records an OUT movement. |
| `adjust_stock()` | Increases or decreases existing stock and records an adjustment movement. |

**Validation and transaction safety:**

- Rejects zero or negative quantities.
- Checks inventory availability before issuing or decreasing stock.
- Uses row-level locking (`FOR UPDATE`) to protect concurrent stock operations.
- Automatically records stock movements.
- Raises exceptions for invalid operations.

## Database Architecture

The database consists of eight main relational tables:

1. **categories** – Stores product categories.
2. **products** – Stores product details, pricing, SKU, and reorder levels.
3. **suppliers** – Stores supplier information and contact details.
4. **warehouses** – Stores warehouse details and locations.
5. **inventory** – Tracks product quantities across warehouses.
6. **purchase_orders** – Stores purchase order information and status.
7. **purchase_order_items** – Stores individual products and quantities associated with purchase orders.
8. **stock_movements** – Maintains a record of stock receipts, issues, and adjustments.

The database uses primary keys, foreign keys, unique constraints, CHECK constraints, and indexes to maintain data integrity and improve query performance.

## SQL Implementation

### Database Schema

The database schema includes:

- Eight relational tables.
- Primary and foreign key relationships.
- Composite primary key for inventory.
- Unique constraints for product SKUs and relevant entity names.
- CHECK constraints for prices, quantities, order statuses, and stock movements.
- Indexes on frequently queried columns.

### Sample Data

The database contains sample records representing an electronics inventory business:

- 6 product categories
- 10 products
- 4 suppliers
- 3 warehouses
- 17 inventory records
- 4 purchase orders
- 7 purchase order items
- 6 stock movement records

### Business Reports

The project includes SQL queries for business reporting and inventory analysis, covering:

- Product and category information.
- Supplier details.
- Warehouse inventory.
- Total stock and inventory valuation.
- Low-stock and out-of-stock products.
- Purchase order analysis.
- Stock movement history.
- Product availability across warehouses.

### Database Views

Three reusable SQL views are implemented:

| View | Description |
|---|---|
| `v_current_inventory` | Displays current inventory by product and warehouse. |
| `v_product_stock_summary` | Displays total stock and inventory value per product. |
| `v_warehouse_stock_summary` | Displays total stock and stock value per warehouse. |

### Stored Functions

Three PL/pgSQL functions implement inventory operations:

- `receive_stock()` – Receives stock into a warehouse.
- `issue_stock()` – Issues available stock from a warehouse.
- `adjust_stock()` – Performs stock increases and decreases.

Each function updates the inventory table and records the corresponding stock movement.

## Database Migrations

The project includes version-controlled SQL migrations and a PowerShell migration runner.

### Migration Files

- `V001__create_inventory_schema.sql` – Creates the database tables and indexes.
- `V002__create_inventory_views.sql` – Creates the inventory reporting views.
- `V003__create_stock_operations.sql` – Creates the stock operation functions.

The migration runner (`scripts/run-migrations.ps1`) provides:

- Automatic migration discovery and version ordering.
- Migration history tracking through `schema_migrations`.
- Skipping of previously applied migrations.
- Transaction-based migration execution.
- Error handling to stop failed migrations.

### Running Migrations

Create an empty PostgreSQL database first, then execute:

```powershell
powershell -ExecutionPolicy Bypass -File ".\scripts\run-migrations.ps1" -Database "your_database_name"
```

The runner prompts for PostgreSQL authentication when required.

**Note:** The initial schema migration is intended for a fresh database. Do not run it against an existing database that already contains the project tables unless its migration history has been correctly reconciled.

## Automated Testing

The project includes three SQL test suites to validate database integrity, stock operations, and query performance.

### 1. Database Integrity Tests

File: `tests/database_integrity_test.sql`

Validates database constraints and data integrity, including:

- Duplicate category, product SKU, supplier email, and warehouse name rejection.
- Invalid foreign key references.
- Negative and zero quantity rejection.
- Invalid prices and reorder levels.
- Invalid purchase order statuses and dates.
- Invalid stock movement types and adjustment directions.
- NULL value rejection for required fields.

### 2. Stock Operations Tests

File: `tests/stock_operations_test.sql`

Tests the three stock operation functions, including:

- Successful stock receipt.
- Successful stock issue.
- Stock increase and decrease adjustments.
- Rejection of invalid quantities and references.
- Insufficient stock validation.
- Missing inventory handling.
- Stock movement recording.

### 3. Query Performance Tests

File: `tests/query_performance_test.sql`

Uses PostgreSQL `EXPLAIN ANALYZE` to examine query execution plans and execution times for inventory and business reporting queries.

### Running the Tests

Execute the following commands from the project root using PostgreSQL 19:

**Stock operations tests:**

```powershell
& "C:\Program Files\PostgreSQL\19\bin\psql.exe" -U postgres -d inventory_tracker -v ON_ERROR_STOP=1 -P pager=off -f ".\tests\stock_operations_test.sql"
```

**Database integrity tests:**

```powershell
& "C:\Program Files\PostgreSQL\19\bin\psql.exe" -U postgres -d inventory_tracker -v ON_ERROR_STOP=1 -P pager=off -f ".\tests\database_integrity_test.sql"
```

**Query performance tests:**

```powershell
& "C:\Program Files\PostgreSQL\19\bin\psql.exe" -U postgres -d inventory_tracker -v ON_ERROR_STOP=1 -P pager=off -f ".\tests\query_performance_test.sql"
```

The first two test suites use transactions and roll back their temporary test changes.

All three test suites have been executed successfully against the project database.

## Project Structure

```text
inventory-tracker-sql/
├── database/
│   ├── migrations/
│   │   ├── V001__create_inventory_schema.sql
│   │   ├── V002__create_inventory_views.sql
│   │   └── V003__create_stock_operations.sql
│   ├── procedures/
│   │   └── stock_operations.sql
│   ├── schema/
│   │   └── schema.sql
│   ├── seed/
│   │   └── seed_data.sql
│   ├── queries/
│   │   └── business_reports.sql
│   └── views/
│       └── inventory_views.sql
├── docs/
│   └── er-diagram/
│       └── er-diagram.md
├── scripts/
│   └── run-migrations.ps1
├── tests/
│   ├── database_integrity_test.sql
│   ├── query_performance_test.sql
│   └── stock_operations_test.sql
├── .gitignore
└── README.md
```

## Database Concepts Demonstrated

- Relational database design and normalization.
- Primary and foreign key relationships.
- SQL joins and subqueries.
- Aggregate functions and grouping.
- Constraints and indexes.
- Database views.
- PL/pgSQL stored functions.
- Transactions and ACID properties.
- Row-level locking.
- Version-controlled database migrations.
- Data integrity and business reporting.
- Automated database testing.
- Query execution plan analysis.

## Migration Verification

The migration system was tested against PostgreSQL 19.

- Verified the existing database schema, constraints, and indexes.
- Verified all three inventory reporting views.
- Confirmed all three stock operation functions.
- Successfully applied V003 through the PowerShell migration runner in a separate test database.
- Verified that all three migration records were stored in `schema_migrations`.
- Confirmed that previously applied migrations are skipped correctly.
- Verified that the main project database skips all three recorded migrations without recreating existing objects.

## Project Status

**Completed and tested.**

The Inventory Tracker SQL project includes:

- Relational database schema with eight tables.
- Sample inventory data and business reporting queries.
- Three reusable database views.
- Three PL/pgSQL stock operation functions.
- Version-controlled database migrations.
- Automated database integrity and constraint tests.
- Automated stock operation tests.
- Query performance analysis using `EXPLAIN ANALYZE`.
- ER diagram documentation.

All three SQL test suites have been executed successfully against PostgreSQL 19.