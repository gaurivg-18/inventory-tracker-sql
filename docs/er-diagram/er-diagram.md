
# Inventory Tracker — Entity Relationship Diagram

```mermaid
erDiagram
    CATEGORIES ||--o{ PRODUCTS : classifies
    PRODUCTS ||--o{ INVENTORY : tracked_in
    WAREHOUSES ||--o{ INVENTORY : contains
    SUPPLIERS ||--o{ PURCHASE_ORDERS : supplies
    PURCHASE_ORDERS ||--|{ PURCHASE_ORDER_ITEMS : contains
    PRODUCTS ||--o{ PURCHASE_ORDER_ITEMS : ordered
    PRODUCTS ||--o{ STOCK_MOVEMENTS : records
    WAREHOUSES ||--o{ STOCK_MOVEMENTS : records
    PURCHASE_ORDER_ITEMS o|--o{ STOCK_MOVEMENTS : received_through

    CATEGORIES {
        bigint category_id PK
        varchar category_name UK
        text description
    }

    PRODUCTS {
        bigint product_id PK
        bigint category_id FK
        varchar sku UK
        varchar product_name
        varchar brand
        numeric selling_price
        numeric default_cost
        integer reorder_level
    }

    SUPPLIERS {
        bigint supplier_id PK
        varchar supplier_name
        varchar email UK
        varchar phone
    }

    WAREHOUSES {
        bigint warehouse_id PK
        varchar warehouse_name UK
        varchar location
        integer capacity
    }

    INVENTORY {
        bigint product_id PK, FK
        bigint warehouse_id PK, FK
        integer quantity_on_hand
    }

    PURCHASE_ORDERS {
        bigint purchase_order_id PK
        bigint supplier_id FK
        date order_date
        date expected_delivery_date
        varchar status
    }

    PURCHASE_ORDER_ITEMS {
        bigint order_item_id PK
        bigint purchase_order_id FK
        bigint product_id FK
        integer quantity_ordered
        integer quantity_received
        numeric unit_cost
    }

    STOCK_MOVEMENTS {
        bigint movement_id PK
        bigint product_id FK
        bigint warehouse_id FK
        bigint order_item_id FK
        varchar movement_type
        varchar adjustment_direction
        integer quantity
        timestamptz movement_date
    }
```
