# Inventory Tracker

A PostgreSQL-based Inventory Management System designed for an electronics business operating across multiple warehouses. The project focuses on relational database design, inventory tracking, purchase order management, stock movement analysis, and business reporting.

## Internship Details

- **Intern Name:** Janhavi Vasant Geete
- **Intern ID:** CIS1080
- **Internship Duration:** 4 weeks
- **Project Title:** Inventory Tracker (SQL)

## Technology Stack

- PostgreSQL 19
- SQL
- PowerShell
- Git and GitHub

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

## Database Architecture

The database consists of eight relational tables:

1. `categories` – Stores product categories.
2. `products` – Stores product details, pricing, and reorder levels.
3. `suppliers` – Maintains supplier information.
4. `warehouses` – Stores warehouse details and capacity.
5. `inventory` – Tracks product quantities across warehouses.
6. `purchase_orders` – Maintains supplier purchase orders.
7. `purchase_order_items` – Stores individual products in purchase orders.
8. `stock_movements` – Records incoming, outgoing, and adjustment transactions.

The database uses primary keys, foreign keys, unique constraints, check constraints, identity columns, and indexes to maintain data integrity and improve query performance.

## SQL Implementation

### Database Schema

- Eight relational tables.
- Primary and foreign key relationships.
- Composite primary key for inventory records.
- Data validation using CHECK constraints.
- Eight indexes for frequently queried columns.

### Sample Data

The project includes sample records for:

- 6 product categories
- 4 suppliers
- 3 warehouses
- 10 products
- 17 inventory records
- 4 purchase orders
- 7 purchase order items
- 6 stock movements

### Business Reports

The `database/queries/business_reports.sql` file contains 10 business-oriented SQL queries covering:

- Products and their categories
- Current stock by warehouse
- Low-stock products
- Inventory valuation
- Warehouse-wise stock valuation
- Supplier purchase order history
- Purchase order totals
- Top five products by inventory value
- Stock movement analysis
- Out-of-stock products

### Database Views

Three reusable views are implemented:

- `v_current_inventory`
- `v_product_stock_summary`
- `v_warehouse_stock_summary`

## Database Migrations

The project includes version-controlled SQL migrations and a PowerShell migration runner.

Migration files:

- `V001__create_inventory_schema.sql` – Creates the database tables and indexes.
- `V002__create_inventory_views.sql` – Creates the inventory reporting views.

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

**Note:** The initial schema migration is intended for a fresh database. Do not run it against an existing database that already contains the project tables.

## Project Structure

```text
inventory-tracker-sql/
├── database/
│   ├── migrations/
│   │   ├── V001__create_inventory_schema.sql
│   │   └── V002__create_inventory_views.sql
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
├── .gitignore
└── README.md
```

## Database Concepts Demonstrated

- Relational database design and normalization
- Primary and foreign key relationships
- SQL joins and subqueries
- Aggregate functions and grouping
- Constraints and indexes
- Database views
- Transactions and ACID properties
- Version-controlled database migrations
- Data integrity and business reporting

## Migration Verification

The migration system was tested against a separate PostgreSQL database.

- V001 successfully created all eight tables and eight indexes.
- V002 successfully created all three views.
- Both migrations were recorded in `schema_migrations`.
- Re-running the migration runner correctly skipped previously applied migrations.

## Project Status

Under development. Database schema, sample data, business reports, views, ER documentation, and automated migration execution have been implemented and verified.

Further development will focus on stored procedures, inventory operations, and SQL testing.