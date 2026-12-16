# Entity-Relationship Diagram: Course Product IU Inactive/Void

**Module:** Course Product IU Inactive/Void
**Primary Program:** SGM677

```mermaid
erDiagram
    COURSE_IU_HEADER {
        int IU_Number PK
        string Course_Unit_Code FK
        string IU_Description
        string SKU_Option
        string Expense_Code FK
        int Expense_Store FK
        date Start_Date
        date End_Date
        string Status
    }
    COURSE_IU_DETAIL {
        int IU_Number FK
        int SKU_Number FK
        string UOM
        int Quantity
    }
    COURSE_UNIT_MASTER {
        string Course_Unit_Code PK
        string Description
    }
    EXPENSE_CODE_TABLE {
        string Expense_Code PK
        string Description
    }
    STORE_TABLE {
        int Store_Number PK
        string Store_Name
    }
    INVENTORY_MASTER {
        int SKU_Number PK
        string Model_Number
        string UOM
        string Description
    }
    STATUS_TABLE {
        string Table_Name PK
        string Code PK
        string Description
    }

    COURSE_IU_HEADER ||--o{ COURSE_IU_DETAIL : "contains"
    COURSE_IU_HEADER }o--|| COURSE_UNIT_MASTER : "associated with"
    COURSE_IU_HEADER }o--|| EXPENSE_CODE_TABLE : "uses"
    COURSE_IU_HEADER }o--|| STORE_TABLE : "charged to"
    COURSE_IU_HEADER }o--|| STATUS_TABLE : "status resolved from"
    COURSE_IU_DETAIL }o--|| INVENTORY_MASTER : "describes SKU"
```
