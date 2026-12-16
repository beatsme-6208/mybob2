# Entity-Relationship Diagram: Course Product IU Enquiry

**Module:** Course Product IU Enquiry
**Primary Program:** SGM674

```mermaid
erDiagram
    COURSE_IU_HEADER {
        int IU_Number PK
        string Course_Unit_Code FK
        string IU_Description
        string Expense_Code FK
        int Expense_Store FK
        date Start_Date
        date End_Date
        string Status
    }
    COURSE_IU_DETAIL {
        int IU_Number FK
        int SKU_Number FK
        int Quantity
    }
    COURSE_UNIT_MASTER {
        string Course_Unit_Code PK
        string Description
    }
    INVENTORY_MASTER {
        int SKU_Number PK
        string Model_Number
        string Description
    }
    STATUS_TABLE {
        string Table_Name PK
        string Code PK
        string Description
    }

    COURSE_IU_HEADER ||--o{ COURSE_IU_DETAIL : "contains"
    COURSE_IU_HEADER }o--|| COURSE_UNIT_MASTER : "associated with"
    COURSE_IU_HEADER }o--|| STATUS_TABLE : "status resolved from"
    COURSE_IU_DETAIL }o--|| INVENTORY_MASTER : "describes SKU"
```
